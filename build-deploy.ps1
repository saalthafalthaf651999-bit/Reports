# Build SKY MOBILES deploy packages
$root = $PSScriptRoot
$out = Join-Path $root "dist"
$deploy = Join-Path $out "deploy"
$full = Join-Path $out "full"

if (Test-Path $out) { Remove-Item $out -Recurse -Force }
New-Item -ItemType Directory -Path $deploy -Force | Out-Null
New-Item -ItemType Directory -Path $full -Force | Out-Null

# Static deploy (root paths — Netlify, cPanel, Vercel)
@("index.html", "styles.css", "app.js", "DEPLOY.txt") | ForEach-Object {
  Copy-Item (Join-Path $root $_) $deploy -Force
}
Copy-Item (Join-Path $root "deploy\netlify.toml") $deploy -Force
Copy-Item (Join-Path $root "deploy\vercel.json") $deploy -Force

# Full package (local server + dev files)
Get-ChildItem $root -File | Where-Object { $_.Name -notmatch '\.ps1$' } | ForEach-Object {
  Copy-Item $_.FullName $full -Force
}

$stamp = Get-Date -Format "yyyy-MM-dd"
$zipDeploy = Join-Path $root "SKY-MOBILES-DEPLOY.zip"
$zipFull = Join-Path $root "SKY-MOBILES-FULL.zip"

if (Test-Path $zipDeploy) { Remove-Item $zipDeploy -Force }
if (Test-Path $zipFull) { Remove-Item $zipFull -Force }

Compress-Archive -Path "$deploy\*" -DestinationPath $zipDeploy -Force
Compress-Archive -Path "$full\*" -DestinationPath $zipFull -Force

Write-Host "Created:"
Write-Host "  $zipDeploy"
Write-Host "  $zipFull"
