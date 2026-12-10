$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$config = Join-Path $project 'data\.launcher\.env'
$handler = Join-Path $PSScriptRoot 'restart-chat-history.ps1'
$scheme = 'HKCU:\Software\Classes\chat-history-local'
$openCommand = "$scheme\shell\open\command"
$powershell = Join-Path $PSHOME 'powershell.exe'
if (!(Test-Path -LiteralPath $powershell)) {
    $powershell = (Get-Command powershell.exe -CommandType Application).Source
}
$registration = '"{0}" -NoProfile -NoExit -ExecutionPolicy RemoteSigned -File "{1}" "%1"' -f $powershell, $handler

if (Test-Path -LiteralPath $scheme) {
    if (!(Test-Path -LiteralPath $openCommand) -or
        (Get-Item -LiteralPath $openCommand).GetValue('') -cne $registration) {
        throw 'Another application already owns the chat-history-local URL protocol.'
    }
}

if (!(Test-Path -LiteralPath $config)) {
    $null = New-Item -ItemType Directory -Path (Split-Path -Parent $config) -Force
    $bytes = New-Object byte[] 32
    $random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $random.GetBytes($bytes) } finally { $random.Dispose() }
    $token = [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
    Set-Content -LiteralPath $config -Value "CHAT_HISTORY_LAUNCH_TOKEN=$token" -Encoding Ascii
}

$null = New-Item -Path $scheme -Value 'URL: Chat History Restart' -Force
$null = New-ItemProperty -LiteralPath $scheme -Name 'URL Protocol' -Value '' -PropertyType String -Force
$null = New-Item -Path $openCommand -Value $registration -Force
Write-Host 'Chat History launcher registered for this Windows user.'
