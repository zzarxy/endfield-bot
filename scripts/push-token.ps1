# Copies the working Discord bot token (saved locally with DPAPI by scripts/bot-token.ps1) into the
# Cloudflare Worker secret DISCORD_TOKEN. Run this every time the token is reset in the Developer Portal.
# The token is validated against Discord first and is never printed.
$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)
. "$PSScriptRoot\bot-token.ps1"
Use-BotToken   # asks for the new token if the saved one no longer works
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("efb-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory $tmp | Out-Null
$file = Join-Path $tmp "secrets.json"
try {
  $json = @{ DISCORD_TOKEN = $env:DISCORD_TOKEN } | ConvertTo-Json -Compress
  [IO.File]::WriteAllText($file, $json, (New-Object Text.UTF8Encoding($false)))
  $env:WRANGLER_SEND_METRICS = "false"
  npx wrangler secret bulk $file
  if ($LASTEXITCODE -ne 0) { throw "wrangler secret bulk failed" }
  Write-Host "Cloudflare secret DISCORD_TOKEN updated. Notifications resume on the next cron run (within 15 min)."
  Write-Host "Check: https://endfield-bot.endfield-bot.workers.dev/health"
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
  Remove-Item Env:DISCORD_TOKEN -ErrorAction SilentlyContinue
}
