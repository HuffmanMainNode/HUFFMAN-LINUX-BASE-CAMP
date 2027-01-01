param(
  [string]$InstallDir = (Join-Path $HOME ".local/bin"),
  [switch]$Rollback,
  [switch]$Uninstall
)
$ErrorActionPreference = "Stop"
$Repo = "HuffmanMainNode/HUFFMAN-LINUX-BASE-CAMP"
$Binary = Join-Path $InstallDir "rusty.exe"
$Previous = Join-Path $InstallDir "rusty.previous.exe"
if ($Rollback) {
  if (-not (Test-Path -LiteralPath $Previous -PathType Leaf)) { throw "No previous Rusty binary exists at $Previous" }
  if (Test-Path -LiteralPath $Binary) { Move-Item -Force $Binary "$Binary.failed" }
  Move-Item -Force $Previous $Binary
  Write-Host "Rollback complete: $Binary"
  exit 0
}
if ($Uninstall) {
  Remove-Item -Force -ErrorAction SilentlyContinue $Binary
  Write-Host "Removed $Binary (previous version, if any, was preserved)."
  exit 0
}
if (-not [Environment]::Is64BitOperatingSystem) { throw "Only 64-bit Windows builds are currently published." }
$Platform = "windows-x86_64"
$Archive = "rusty-windows-x86_64.zip"
$BaseUrl = "https://github.com/$Repo/releases/latest/download"
$Temp = Join-Path ([IO.Path]::GetTempPath()) ("rusty-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $Temp | Out-Null
try {
  Write-Host "[1/6] Detecting platform: $Platform"
  Write-Host "[2/6] Downloading release archive and checksum manifest"
  Invoke-WebRequest -Uri "$BaseUrl/$Archive" -OutFile (Join-Path $Temp $Archive)
  Invoke-WebRequest -Uri "$BaseUrl/SHA256SUMS-$Platform" -OutFile (Join-Path $Temp "SHA256SUMS")
  $ExpectedLine = Get-Content (Join-Path $Temp "SHA256SUMS") | Where-Object { $_ -match ("\s+\*?" + [regex]::Escape($Archive) + "$") } | Select-Object -First 1
  if (-not $ExpectedLine) { throw "Checksum manifest does not contain $Archive." }
  $Expected = ($ExpectedLine -split "\s+")[0].ToLowerInvariant()
  $Actual = (Get-FileHash -Algorithm SHA256 (Join-Path $Temp $Archive)).Hash.ToLowerInvariant()
  if ($Expected -ne $Actual) { throw "Checksum mismatch. Refusing to install." }
  Write-Host "[3/6] SHA-256 verified"
  $Unpacked = Join-Path $Temp "unpacked"
  Expand-Archive -LiteralPath (Join-Path $Temp $Archive) -DestinationPath $Unpacked
  $Payload = Join-Path $Unpacked "rusty-windows-x86_64.exe"
  if (-not (Test-Path -LiteralPath $Payload -PathType Leaf)) { throw "Expected executable missing after extraction." }
  Write-Host "[4/6] Unpacking verified binary"
  New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
  if (Test-Path -LiteralPath $Binary) { Copy-Item -Force $Binary $Previous }
  $Staged = "$Binary.new"
  Copy-Item -Force $Payload $Staged
  Move-Item -Force $Staged $Binary
  Write-Host "[5/6] Installed to $Binary"
  & $Binary version
  if ($LASTEXITCODE -ne 0) { throw "Installed binary did not pass its version check." }
  Write-Host "[6/6] Complete. Roll back with: .\rusty-install.ps1 -Rollback"
  if (($env:PATH -split ";") -notcontains $InstallDir) { Write-Host "Add $InstallDir to your user PATH to invoke 'rusty' from any terminal." }
}
finally { Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Temp }
