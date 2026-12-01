# Copies a ready promo text (docs/promo/discord/<name>.txt) or the promo picture to the clipboard,
# so a Discord post is: run with -Name, paste text; run with -Image, paste picture; send.
param([string]$Name, [switch]$Image)
$root = Split-Path $PSScriptRoot -Parent
if ($Image) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  $img = [System.Drawing.Image]::FromFile((Join-Path $root "public\img\promo.png"))
  [System.Windows.Forms.Clipboard]::SetImage($img)
  Write-Host "Picture copied. Paste it into Discord with Ctrl+V."
} else {
  $file = Join-Path $root "docs\promo\discord\$Name.txt"
  if (-not (Test-Path $file)) { throw "No text named '$Name'. Available: " + ((Get-ChildItem (Split-Path $file) *.txt).BaseName -join ", ") }
  Get-Content $file -Raw -Encoding UTF8 | Set-Clipboard
  Write-Host "Text '$Name' copied. Paste it into Discord with Ctrl+V."
}
