#!/usr/bin/env pwsh
[CmdletBinding()]
param(
    [switch]$SkipBuild
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location $projectRoot
try {
    if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
        throw "blood command not found. Check the WSL wrapper at C:\Users\utkudemir\.local\bin\blood.cmd and PATH."
    }

    $steps = [System.Collections.Generic.List[object]]::new()
    $steps.Add(@{ Name = 'Test'; Arguments = @('test') })
    $steps.Add(@{ Name = 'Check'; Arguments = @('check') })
    $steps.Add(@{ Name = 'Lint'; Arguments = @('lint') })
    if (-not $SkipBuild) {
        $steps.Add(@{ Name = 'Build'; Arguments = @('build', 'broker.main', '-o', 'broker.exe') })
    }

    foreach ($step in $steps) {
        $commandLine = "blood " + ($step.Arguments -join ' ')
        Write-Host "==> $($step.Name): $commandLine"
        $bloodArguments = $step.Arguments
        & blood @bloodArguments
        if ($LASTEXITCODE -ne 0) {
            throw "Verification failed at $($step.Name) (exit code $LASTEXITCODE)."
        }
    }

    Write-Host "OK: all verification steps passed."
}
catch {
    Write-Host "FAIL: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
finally {
    Pop-Location
}
