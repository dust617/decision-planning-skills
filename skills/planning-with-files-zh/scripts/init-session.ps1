# 在当前任务目录补齐完整模板，保留现有文件。PowerShell 7+
param([string]$ProjectName = 'project')

$ErrorActionPreference = 'Stop'
$templates = Join-Path $PSScriptRoot '../templates'
Write-Host "初始化规划：$ProjectName"
foreach ($name in 'task_plan.md', 'findings.md', 'progress.md') {
    $target = Join-Path (Get-Location).Path $name
    if (Test-Path -LiteralPath $target) {
        Write-Host "保留 $name"
        continue
    }
    [IO.File]::Copy((Join-Path $templates $name), $target, $false)
    Write-Host "已创建 $name"
}
