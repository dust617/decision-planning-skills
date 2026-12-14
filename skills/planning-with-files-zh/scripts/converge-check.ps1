# Converge 验证：实现完成后对照 task_plan.md 做机械复核
# 检查项：阶段完成数、未勾选任务、未回答关键问题、Spec 验收标准勾选情况
# 始终以退出码 0 结束 — 用标准输出报告状态
# 用法：.\converge-check.ps1 [task_plan.md]

param(
    [string]$PlanFile = "task_plan.md"
)

# 让中文输出在控制台正确显示
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

if (-not (Test-Path -LiteralPath $PlanFile -PathType Leaf)) {
    Write-Host "[converge] 未找到 $PlanFile — 无可验证的计划。"
    exit 0
}

Write-Host "[converge] 正在复核 $PlanFile ..."
Write-Host "----------------------------------------"

# 用 UTF8 读取，否则中文匹配会失败
$raw = [string](Get-Content -LiteralPath $PlanFile -Raw -Encoding UTF8 -ErrorAction Stop)
$lines = $raw -split '\r?\n'

# 1. 阶段完成情况
$TOTAL = ([regex]::Matches($raw, "### 阶段")).Count
$COMPLETE = ([regex]::Matches($raw, "\*\*状态：\*\* complete")).Count
$IN_PROGRESS = ([regex]::Matches($raw, "\*\*状态：\*\* in_progress")).Count
$PENDING = ([regex]::Matches($raw, "\*\*状态：\*\* pending")).Count

if ($COMPLETE -eq 0 -and $IN_PROGRESS -eq 0 -and $PENDING -eq 0) {
    $COMPLETE = ([regex]::Matches($raw, "\[complete\]")).Count
    $IN_PROGRESS = ([regex]::Matches($raw, "\[in_progress\]")).Count
    $PENDING = ([regex]::Matches($raw, "\[pending\]")).Count
}

Write-Host ("阶段：$COMPLETE/$TOTAL 完成，$IN_PROGRESS 进行中，$PENDING 待处理")

if ($TOTAL -eq 0) {
    Write-Host '未识别阶段，请人工核对。'
} elseif ($COMPLETE -lt $TOTAL) {
    Write-Host "  ⚠ 尚有未完成的阶段 — Converge 前应先完成或显式说明为何跳过。"
}

# 2. 包含嵌套任务；验收点另列
$unchecked = @($lines | Where-Object { $_ -match '^\s*[-*] \[ \]' -and $_ -notmatch '^\s*[-*] \[ \] 验收点' })
if ($unchecked -and $unchecked.Count -gt 0) {
    Write-Host ""
    Write-Host "未勾选的任务项："
    $unchecked | Select-Object -First 20 | ForEach-Object { Write-Host $_ }
    if ($unchecked.Count -gt 20) {
        Write-Host "  ...（共 $($unchecked.Count) 项，仅显示前 20）"
    }
} else {
    Write-Host "任务项：未发现未勾选项"
}

# 3. Spec 验收标准勾选情况
Write-Host ""
$acceptUnchecked = $lines | Where-Object { $_ -match "^\s*[-*] \[ \] 验收点" }
if ($acceptUnchecked -and $acceptUnchecked.Count -gt 0) {
    Write-Host "Spec 验收标准未勾选："
    $acceptUnchecked | ForEach-Object { Write-Host $_ }
} else {
    Write-Host "Spec 验收标准：未发现未勾选的验收点，需对照证据核实。"
}

# 4. 关键问题区是否还有待回答
Write-Host ""
$inQuestions = $false
$qLines = @()
foreach ($line in $lines) {
    if ($line -match "^## 关键问题") { $inQuestions = $true; continue }
    if ($line -match "^## " -and $inQuestions) { $inQuestions = $false }
    if ($inQuestions -and $line -match "^\d+\.") { $qLines += $line }
}
if ($qLines.Count -gt 0) {
    Write-Host "关键问题区存在未回答的问题（请人工确认）："
    $qLines | Select-Object -First 5 | ForEach-Object { Write-Host $_ }
}

# 5. Converge 追加任务是否为空占位
Write-Host ""
$inAdditional = $false
$addLines = @()
foreach ($line in $lines) {
    if ($line -match "^## Converge 追加任务") { $inAdditional = $true; continue }
    if ($line -match "^## " -and $inAdditional) { $inAdditional = $false }
    if ($inAdditional -and $line -match "^- \[([ x])\]") { $addLines += $line }
}
if ($addLines.Count -eq 0) {
    Write-Host "Converge 追加任务：无（如验证后发现遗漏，请在此追加）"
} else {
    Write-Host "Converge 追加任务："
    $addLines | ForEach-Object { Write-Host $_ }
}

Write-Host "----------------------------------------"
Write-Host "[converge] 机械复核完成。请人工对照 Spec→Acceptance 做语义验证。"
exit 0
