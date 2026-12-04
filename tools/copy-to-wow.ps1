[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'Medium')]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$Destination
)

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
        New-Item -ItemType Directory -Path $destination -Force | Out-Null
    }

    & robocopy.exe $source $destination /E /COPY:DAT /DCOPY:DAT /R:2 /W:1
    $robocopyExitCode = $LASTEXITCODE
    if ($robocopyExitCode -ge 8) {
        throw "robocopy failed with exit code $robocopyExitCode."
    }

    Write-Host "Addon files copied to $destination (robocopy exit code $robocopyExitCode)."
}
