#!/usr/bin/env bash
# 在当前任务目录补齐完整模板，保留现有文件。
set -euC
templates="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../templates" && pwd)"
printf '初始化规划：%s\n' "${1:-project}"
for name in task_plan.md findings.md progress.md; do
    if [[ -e "$name" || -L "$name" ]]; then
        printf '保留 %s\n' "$name"
        continue
    fi
    cat -- "$templates/$name" > "$name"
    printf '已创建 %s\n' "$name"
done
