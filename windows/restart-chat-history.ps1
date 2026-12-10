param([string]$LaunchUri)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$config = Join-Path $project 'data\.launcher\.env'
if ($args.Count -ne 0 -or !(Test-Path -LiteralPath $config)) { exit 1 }
$entry = (Get-Content -LiteralPath $config -Raw).Trim()
if ($entry -cnotmatch '^CHAT_HISTORY_LAUNCH_TOKEN=([a-f0-9]{64})$' -or
    $LaunchUri -cne ('chat-history-local://restart/' + $Matches[1])) {
    exit 1
}

docker compose --project-directory $project restart chat-history
if ($LASTEXITCODE -ne 0) { return }
docker compose --project-directory $project up --no-build --no-recreate --wait --wait-timeout 120 chat-history
if ($LASTEXITCODE -eq 0) {
    Write-Host "$([char]0x2713) Chat History is ready" -ForegroundColor Green
}
