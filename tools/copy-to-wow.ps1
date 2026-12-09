[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [ValidateNotNullOrEmpty()]
    [string]$Destination
)

if ([string]::IsNullOrWhiteSpace($env:LOCALAPPDATA)) {
    throw 'LOCALAPPDATA is not set; the last destination cannot be saved.'
}

$settingsDirectory = Join-Path $env:LOCALAPPDATA 'RandomDialogRP'
$destinationFile = Join-Path $settingsDirectory 'copy-to-wow-destination.txt'
if (-not $PSBoundParameters.ContainsKey('Destination')) {
    if (Test-Path -LiteralPath $destinationFile -PathType Leaf) {
        $Destination = Get-Content -LiteralPath $destinationFile -Raw -ErrorAction Stop
        if ($null -ne $Destination) { $Destination = $Destination.Trim() }
    } else {
        $Destination = Read-Host 'Enter the destination addon folder'
    }
}
if ([string]::IsNullOrWhiteSpace($Destination)) {
    throw 'The destination addon folder cannot be empty.'
}

$source = Join-Path (Split-Path -Parent $PSScriptRoot) 'RandomDialogRP'
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination).TrimEnd('\')

if (-not (Test-Path -LiteralPath $source -PathType Container)) {
    throw "Addon source folder does not exist: $source"
}

$source = (Resolve-Path -LiteralPath $source).ProviderPath.TrimEnd('\')
if ($destination -ieq $source -or $destination.StartsWith($source + '\', [System.StringComparison]::OrdinalIgnoreCase) -or
    $source.StartsWith($destination + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw 'The destination must not overlap the addon source folder.'
}

$destinationParent = Split-Path -Parent $destination
if (-not (Test-Path -LiteralPath $destinationParent -PathType Container)) {
    throw "WoW AddOns folder does not exist: $destinationParent"
}

if (-not (Get-Command robocopy.exe -ErrorAction SilentlyContinue)) {
    throw 'robocopy.exe is required but was not found.'
}

if ($PSCmdlet.ShouldProcess($destination, "Copy addon files from $source")) {
    if (-not (Test-Path -LiteralPath $destination -PathType Container)) {
        New-Item -ItemType Directory -Path $destination -Force -ErrorAction Stop | Out-Null
    }

    & robocopy.exe $source $destination /E /COPY:DAT /DCOPY:DAT /R:2 /W:1
    $robocopyExitCode = $LASTEXITCODE
    if ($robocopyExitCode -ge 8) {
        throw "robocopy failed with exit code $robocopyExitCode."
    }

    if (-not (Test-Path -LiteralPath $settingsDirectory -PathType Container)) {
        New-Item -ItemType Directory -Path $settingsDirectory -Force -ErrorAction Stop | Out-Null
    }
    Set-Content -LiteralPath $destinationFile -Value $destination -Encoding UTF8 -ErrorAction Stop
    Write-Host "Addon files copied to $destination (robocopy exit code $robocopyExitCode)."
}
