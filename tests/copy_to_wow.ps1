$ErrorActionPreference = 'Stop'
$script = Join-Path (Split-Path -Parent $PSScriptRoot) 'tools\copy-to-wow.ps1'
$testRoot = Join-Path ([System.IO.Path]::GetTempPath()) ('RandomDialogRP-copy-test-' + [guid]::NewGuid())
$oldLocalAppData = $env:LOCALAPPDATA

New-Item -ItemType Directory -Path $testRoot -ErrorAction Stop | Out-Null
try {
    $env:LOCALAPPDATA = Join-Path $testRoot 'local'
    $prompted = Join-Path $testRoot 'prompted'
    $first = Join-Path $testRoot 'first'
    $second = Join-Path $testRoot 'second'
    $preview = Join-Path $testRoot 'preview'
    $saved = Join-Path $env:LOCALAPPDATA 'RandomDialogRP\copy-to-wow-destination.txt'

    & $script -Destination $preview -WhatIf
    if ((Test-Path -LiteralPath $saved) -or (Test-Path -LiteralPath $preview)) {
        throw 'A preview created files or saved a destination.'
    }

    $prompted | & powershell.exe -NoProfile -File $script | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath (Join-Path $prompted 'RandomDialogRP.toc'))) {
        throw 'The first-run destination prompt did not copy the addon.'
    }
    if ((Get-Content -LiteralPath $saved -Raw).Trim() -ne $prompted) {
        throw 'The prompted destination was not saved.'
    }

    & $script -Destination $first -Confirm:$false
    if ((Get-Content -LiteralPath $saved -Raw).Trim() -ne $first) {
        throw 'The first destination was not saved.'
    }
    $toc = Join-Path $first 'RandomDialogRP.toc'
    if (-not (Test-Path -LiteralPath $toc -PathType Leaf)) {
        throw 'The addon was not copied to the first destination.'
    }

    Remove-Item -LiteralPath $toc -Force
    & $script -Confirm:$false
    if (-not (Test-Path -LiteralPath $toc -PathType Leaf)) {
        throw 'The saved destination was not reused.'
    }

    & $script -Destination $second -Confirm:$false
    if ((Get-Content -LiteralPath $saved -Raw).Trim() -ne $second) {
        throw 'The replacement destination was not saved.'
    }
    & $script -Destination $preview -WhatIf
    if ((Get-Content -LiteralPath $saved -Raw).Trim() -ne $second) {
        throw 'A preview changed the saved destination.'
    }

    $failed = $false
    try {
        & $script -Destination (Join-Path $testRoot 'missing\addon') -Confirm:$false
    } catch {
        $failed = $true
    }
    if (-not $failed -or (Get-Content -LiteralPath $saved -Raw).Trim() -ne $second) {
        throw 'A failed copy changed the saved destination.'
    }
    Write-Output 'Copy destination tests passed.'
} finally {
    $env:LOCALAPPDATA = $oldLocalAppData
    Remove-Item -LiteralPath $testRoot -Recurse -Force -ErrorAction Stop
}
