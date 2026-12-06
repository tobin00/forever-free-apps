# Set the GitHub Actions secrets the store-release workflow needs
# (.github/workflows/store-release.yml, docs/store-runbook.md), for both apps.
#
# Run it yourself, in PowerShell, from the repository root:
#   .\scripts\set-store-secrets.ps1
#
# To add only the Interval Timer upload key (the others are already set):
#   .\scripts\set-store-secrets.ps1 -TimerOnly
#
# Key files are read straight from where they live in Dropbox; the three
# passwords and the issuer id are typed at a prompt. Nothing is printed, and
# no value is put on a command line: each one goes to `gh secret set` through
# a temporary file that is deleted immediately, because Windows PowerShell
# mangles quotes in native-command arguments and appends a newline to
# anything piped to one -- either would corrupt a key or a password silently.
#
# Needs the GitHub CLI signed in (`gh auth status`). Safe to re-run: each
# secret is simply replaced.

param(
    [string]$Repo = "tobin00/forever-free-apps",
    [string]$KeysDir = "$env:USERPROFILE\Dropbox\private",
    [string]$P12Path,
    [switch]$TimerOnly
)

$ErrorActionPreference = "Stop"

function Set-StoreSecret([string]$Name, [string]$Value) {
    if ([string]::IsNullOrEmpty($Value)) { throw "$Name is empty; nothing was set for it." }
    $tmp = [IO.Path]::GetTempFileName()
    try {
        # .NET writes UTF-8 without a BOM and adds nothing to the end.
        [IO.File]::WriteAllText($tmp, $Value)
        cmd /c "gh secret set $Name --repo $Repo < `"$tmp`""
        if ($LASTEXITCODE -ne 0) { throw "gh could not set $Name." }
    } finally {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    }
    Write-Host "  set $Name"
}

function Read-Secret([string]$Prompt) {
    $secure = Read-Host -AsSecureString $Prompt
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr) }
}

function Read-FileBase64([string]$Path) {
    [Convert]::ToBase64String([IO.File]::ReadAllBytes($Path))
}

function Read-FileText([string]$Path) {
    [IO.File]::ReadAllText($Path).Trim()
}

gh auth status *> $null
if ($LASTEXITCODE -ne 0) { throw "Sign in to the GitHub CLI first: gh auth login" }

if ($TimerOnly) {
    $timerJks = Join-Path $KeysDir "androidkeys\intervaltimer-upload.jks"
    if (-not (Test-Path -LiteralPath $timerJks)) { throw "Not found: $timerJks" }
    $timerPassword = Read-Secret "Interval Timer upload keystore password (intervaltimer-upload.jks)"
    Write-Host "Setting the Interval Timer secrets on $Repo ..."
    Set-StoreSecret "TIMER_KEYSTORE_BASE64" (Read-FileBase64 $timerJks)
    Set-StoreSecret "TIMER_KEYSTORE_PASSWORD" $timerPassword
    Set-StoreSecret "TIMER_KEY_ALIAS" "intervaltimer-upload"
    $timerPassword = $null
    Write-Host "Done. The three Interval Timer secrets are set."
    return
}

$natoJks = Join-Path $KeysDir "androidkeys\nato-upload.jks"
$flagsJks = Join-Path $KeysDir "androidkeys\countryflags-upload.jks"
$play = Join-Path $KeysDir "androidkeys\google-codemagic-publisher-servicepwd.json"
$p8 = Join-Path $KeysDir "ioskeys\AuthKey_N8A9WX3X67.p8"
foreach ($file in @($natoJks, $flagsJks, $play, $p8)) {
    if (-not (Test-Path -LiteralPath $file)) { throw "Not found: $file" }
}
if (-not $P12Path) { $P12Path = Read-Host "Path to the Apple Distribution certificate (.p12)" }
$P12Path = $P12Path.Trim().Trim('"')
if (-not (Test-Path -LiteralPath $P12Path)) { throw "Not found: $P12Path" }

$natoPassword = Read-Secret "NATO upload keystore password (nato-upload.jks)"
$flagsPassword = Read-Secret "Country Flags upload keystore password (countryflags-upload.jks)"
$p12Password = Read-Secret "Certificate password (.p12)"
$issuerId = (Read-Host "App Store Connect issuer ID (App Store Connect > Users and Access > Integrations)").Trim()

Write-Host "Setting secrets on $Repo ..."
Set-StoreSecret "NATO_KEYSTORE_BASE64" (Read-FileBase64 $natoJks)
Set-StoreSecret "NATO_KEYSTORE_PASSWORD" $natoPassword
Set-StoreSecret "NATO_KEY_ALIAS" "nato-upload"
Set-StoreSecret "FLAGS_KEYSTORE_BASE64" (Read-FileBase64 $flagsJks)
Set-StoreSecret "FLAGS_KEYSTORE_PASSWORD" $flagsPassword
Set-StoreSecret "FLAGS_KEY_ALIAS" "countryflags-upload"
Set-StoreSecret "PLAY_SERVICE_ACCOUNT_JSON" (Read-FileText $play)
Set-StoreSecret "APP_STORE_CONNECT_KEY_IDENTIFIER" "N8A9WX3X67"
Set-StoreSecret "APP_STORE_CONNECT_ISSUER_ID" $issuerId
Set-StoreSecret "APP_STORE_CONNECT_PRIVATE_KEY" (Read-FileText $p8)
Set-StoreSecret "IOS_DIST_P12_BASE64" (Read-FileBase64 $P12Path)
Set-StoreSecret "IOS_DIST_P12_PASSWORD" $p12Password

$natoPassword = $null
$flagsPassword = $null
$p12Password = $null
Write-Host "Done. All twelve store-release secrets are set."
