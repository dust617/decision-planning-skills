#!/usr/bin/env bash
# Converge 验证：实现完成后对照 task_plan.md 做机械复核
# 检查项：阶段完成数、未勾选任务、未回答关键问题、Spec 验收标准勾选情况
# 始终以退出码 0 结束 — 用标准输出报告状态
# 用法：./converge-check.sh [task_plan.md]

set -e

PLAN_FILE="${1:-task_plan.md}"

if [ ! -f "$PLAN_FILE" ]; then
    echo "[converge] 未找到 $PLAN_FILE — 无可验证的计划。"
    exit 0
fi

echo "[converge] 正在复核 $PLAN_FILE ..."
echo "----------------------------------------"

# 1. 阶段完成情况
TOTAL=$(grep -c "### 阶段" "$PLAN_FILE" || true)
COMPLETE=$(grep -cF "**状态：** complete" "$PLAN_FILE" || true)
IN_PROGRESS=$(grep -cF "**状态：** in_progress" "$PLAN_FILE" || true)
PENDING=$(grep -cF "**状态：** pending" "$PLAN_FILE" || true)

# 备用：行内 [complete] 格式
if [ "$COMPLETE" -eq 0 ] && [ "$IN_PROGRESS" -eq 0 ] && [ "$PENDING" -eq 0 ]; then
    COMPLETE=$(grep -c "\[complete\]" "$PLAN_FILE" || true)
    IN_PROGRESS=$(grep -c "\[in_progress\]" "$PLAN_FILE" || true)
    PENDING=$(grep -c "\[pending\]" "$PLAN_FILE" || true)
fi

: "${TOTAL:=0}"; : "${COMPLETE:=0}"; : "${IN_PROGRESS:=0}"; : "${PENDING:=0}"

echo "阶段：$COMPLETE/$TOTAL 完成，$IN_PROGRESS 进行中，$PENDING 待处理"

if [ "$TOTAL" -eq 0 ]; then
    echo "未识别阶段，请人工核对。"
elif [ "$COMPLETE" -lt "$TOTAL" ]; then
    echo "  ⚠ 尚有未完成的阶段 — Converge 前应先完成或显式说明为何跳过。"
fi

# 2. 包含嵌套任务；验收点另列
UNCHECKED=$(grep -E "^[[:space:]]*[-*] \[ \]" -- "$PLAN_FILE" | grep -vE "^[[:space:]]*[-*] \[ \] 验收点" || true)
if [ -n "$UNCHECKED" ]; then
    echo ""
    echo "未勾选的任务项："
    echo "$UNCHECKED" | head -20
    COUNT=$(echo "$UNCHECKED" | grep -c . || true)
    if [ "$COUNT" -gt 20 ]; then
        echo "  ...（共 $COUNT 项，仅显示前 20）"
    fi
else
    echo "任务项：未发现未勾选项"
fi

# 3. Spec 验收标准勾选情况
echo ""
ACCEPT_UNCHECKED=$(grep -E "^[[:space:]]*[-*] \[ \] 验收点" -- "$PLAN_FILE" || true)
if [ -n "$ACCEPT_UNCHECKED" ]; then
    echo "Spec 验收标准未勾选："
    echo "$ACCEPT_UNCHECKED"
else
    echo "Spec 验收标准：未发现未勾选的验收点，需对照证据核实。"
fi

# 4. 关键问题是否还有待回答
echo ""
QUESTIONS=$(awk '/## 关键问题/{flag=1;next}/##/{flag=0}flag' "$PLAN_FILE" | grep -E "^[0-9]+\." || true)
if [ -n "$QUESTIONS" ]; then
    # 粗略判断：问题行后紧跟的空行无答案视为未回答（无法精确，仅提示）
    echo "关键问题区存在未回答的问题（请人工确认）："
    echo "$QUESTIONS" | head -5
fi

# 5. Converge 追加任务是否为空占位
echo ""
ADDITIONAL=$(awk '/## Converge 追加任务/{flag=1;next}/##/{flag=0}flag' "$PLAN_FILE" | grep -E "^- \[ \]|^- \[x\]" || true)
if [ -z "$ADDITIONAL" ]; then
    echo "Converge 追加任务：无（如验证后发现遗漏，请在此追加）"
else
    echo "Converge 追加任务："
    echo "$ADDITIONAL"
fi

echo "----------------------------------------"
echo "[converge] 机械复核完成。请人工对照 Spec→Acceptance 做语义验证。"
exit 0
