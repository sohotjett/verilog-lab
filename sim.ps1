<#
.SYNOPSIS
    一条命令完成"编译 + 跑仿真"。省得每次手敲 iverilog / vvp。

.EXAMPLE
    .\sim.ps1 -Files .\day01\01_counter.v, .\day01\tb_counter.v

.EXAMPLE
    .\sim.ps1 -Files .\day01\02_traffic_fsm.v, .\day01\tb_traffic_fsm.v -Out build\fsm.vvp
#>
param(
    [Parameter(Mandatory = $true)][string[]]$Files,
    [string]$Out = ''
)

$ErrorActionPreference = 'Stop'
$bin = 'C:\Users\cook\eda\iverilog\bin'
$iverilog = Join-Path $bin 'iverilog.exe'
$vvp      = Join-Path $bin 'vvp.exe'

if (-not (Test-Path $iverilog)) { throw "找不到 iverilog：$iverilog（环境是不是换了？）" }

if (-not $Out) {
    $lastName = [IO.Path]::GetFileNameWithoutExtension($Files[-1])
    $Out = Join-Path $PSScriptRoot "build\$lastName.vvp"
}

$outDir = Split-Path -Parent $Out
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }

$allArgs = @('-g2012', '-Wall', '-o', $Out) + $Files

Write-Host ">> iverilog $($Files -join ' ')" -ForegroundColor DarkGray
& $iverilog @allArgs
if ($LASTEXITCODE -ne 0) { throw "编译失败（退出码 $LASTEXITCODE），看上面报错的行号" }

Write-Host ">> vvp $Out" -ForegroundColor DarkGray
& $vvp $Out

Write-Host ">> 退出码 $LASTEXITCODE" -ForegroundColor DarkGray
