#
# Install tuelo-agent from GitHub Releases.
#
# Usage:
#   irm https://tuelo.app/install.ps1 | iex
#   .\install.ps1 -Version 0.9.0
#

param(
    [Parameter(Position=0)]
    [string]$Version
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$ProgressPreference = 'SilentlyContinue'

# EACH FETCH IS ASKED FOR UP TO FOUR TIMES, 1, 2 AND 4 SECONDS APART, as install.sh asks: $Command, PowerShell's own,
# with $Asked. Asked again: no answer, no connection, and a server in passing trouble; every other end is told at once,
# a file not published and a certificate not trusted among them. The 20 seconds are for the answer to begin, not for the
# download; the last try has 300, for a network that looks a file through before it hands it on. Windows PowerShell and
# PowerShell 7 say no answer in errors of their own (install_asks_again_check.py)
function Invoke-TueloFetch {
    param([string]$Command, [hashtable]$Asked)

    foreach ($Pause in 1, 2, 4, 0) {
        try {
            return & $Command @Asked -TimeoutSec $(if ($Pause) { 20 } else { 300 })
        } catch {
            $Fault = $_.Exception
            $Answer = if ($Fault.PSObject.Properties['Response']) { $Fault.Response }
            $Passing = if ($Answer) {
                [int]$Answer.StatusCode -in 500, 502, 503, 504
            } elseif ($Fault -is [System.Net.WebException]) {
                "$($Fault.Status)" -in 'Timeout', 'ConnectFailure', 'NameResolutionFailure'
            } else {
                $Fault -is [OperationCanceledException] -or ($Fault.GetType().Name -eq 'HttpRequestException' -and
                    $Fault.InnerException -is [System.Net.Sockets.SocketException])
            }
            if (-not $Pause -or -not $Passing) { throw }
        }
        Start-Sleep -Seconds $Pause
    }
}

function Invoke-TueloInstall {
    param([string]$Version)

    # --- Detect architecture ---

    $Repo = "oviano/tuelo"
    $Arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm_64" } else { "x86_64" }

    # A PC THAT HAS TUELO FOR WINDOWS, which has the agent in it, is told so and left as it is, before anything is asked
    # of the network: by the word its install folder's release.txt says as its system or, with no release in place, the
    # one beside its uninstaller, as install-windows.ps1 reads it (Stop-OverTuelo)

    $Marker = "$env:ProgramW6432\Tuelo\release.txt"
    if (-not (Test-Path -LiteralPath $Marker) -and (Test-Path -LiteralPath "$env:ProgramW6432\Tuelo Releases")) {
        $Marker = "$env:ProgramW6432\Tuelo Uninstall\release.txt"
    }
    if (Test-Path -LiteralPath $Marker) {
        $System = @(Get-Content -LiteralPath $Marker -ErrorAction Stop) -cmatch '^system ' -creplace '^system ', ''
        if ("$System" -ceq "windows-app-x86_64") {
            Write-Host ("This PC has Tuelo, which has the Tuelo Agent in it. To update it, choose Update in Tuelo. " +
                        "To have the Tuelo Agent alone, remove Tuelo first.")
            return 1
        }
    }

    # --- Get latest version if not specified ---

    if (-not $Version) {
        Write-Host "Fetching latest release..."
        try {
            $release = Invoke-TueloFetch Invoke-RestMethod @{ Uri = "https://api.github.com/repos/$Repo/releases/latest" }
            $Version = $release.tag_name -replace '^v', ''
        } catch {
            Write-Host "ERROR: Could not fetch latest release"
            return 1
        }
    }

    # A LOWER RELEASE THAN THE PC HAS IS SAID, AND INSTALLED: a PC may be on a higher release than "latest".
    # What the PC has is its install folder's release.txt, as install-windows.ps1 reads it
    # (install_lower_release_check.py runs this script on folders of its own)

    $Has = @(Get-Content $Marker -ErrorAction SilentlyContinue) -match '^version\s' -replace '^version\s+', ''
    if ("$Has" -as [version] -gt ($Version -as [version])) {
        Write-Host "This PC has $Has; installing $Version."
    }

    Write-Host "Installing the Tuelo Agent v$Version..."

    # --- Download tarball ---

    $Archive = "tuelo-agent-$Version-windows-$Arch.tar.gz"
    $Url = "https://github.com/$Repo/releases/download/v$Version/$Archive"
    $TmpDir = Join-Path $env:TEMP "tuelo-install"

    if (Test-Path $TmpDir) { Remove-Item $TmpDir -Recurse -Force }
    New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null

    Write-Host "Downloading $Url..."
    try {
        Invoke-TueloFetch Invoke-WebRequest @{ Uri = $Url; OutFile = Join-Path $TmpDir $Archive }
    } catch {
        Write-Host "ERROR: Download failed. Check the version and platform."
        Write-Host "Available releases: https://github.com/$Repo/releases"
        Remove-Item $TmpDir -Recurse -Force
        return 1
    }

    # --- Extract ---

    tar xzf (Join-Path $TmpDir $Archive) -C $TmpDir
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Extraction failed"
        Remove-Item $TmpDir -Recurse -Force
        return 1
    }

    # --- Run local installer ---

    $LocalInstaller = Join-Path $TmpDir "install-windows.ps1"
    if (-not (Test-Path $LocalInstaller)) {
        Write-Host "ERROR: install-windows.ps1 not found in tarball"
        Remove-Item $TmpDir -Recurse -Force
        return 1
    }

    & $LocalInstaller
    $InstallResult = $LASTEXITCODE

    # --- Clean up ---

    Remove-Item $TmpDir -Recurse -Force

    return $InstallResult
}

$code = Invoke-TueloInstall -Version $Version

# Only `exit` when run as a script file (.\install.ps1 / -File), where it merely
# ends the script. Under `irm ... | iex` the body runs in the caller's own
# interactive session, so a top-level `exit` would close their PowerShell window
# before they can read the token/output. $PSCommandPath is empty in that case.
if ($PSCommandPath) {
    exit $code
}
