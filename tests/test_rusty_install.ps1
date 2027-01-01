$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
$Temp = Join-Path $env:RUNNER_TEMP ("rusty-installer-test-" + [guid]::NewGuid().ToString("N"))
$Fixture = Join-Path $Temp "fixture"
$Install = Join-Path $Temp "install"
New-Item -ItemType Directory -Force -Path $Fixture, $Install | Out-Null
try {
  $Payload = Join-Path $Fixture "rusty-windows-x86_64.exe"
  Copy-Item -LiteralPath (Join-Path $Root "target/release/rusty.exe") -Destination $Payload
  $Archive = Join-Path $Fixture "rusty-windows-x86_64.zip"
  $Manifest = Join-Path $Fixture "SHA256SUMS-windows-x86_64"
  Compress-Archive -LiteralPath $Payload -DestinationPath $Archive
  $Hash = (Get-FileHash -Algorithm SHA256 $Archive).Hash.ToLowerInvariant()
  "$Hash  rusty-windows-x86_64.zip" | Set-Content -Encoding ascii $Manifest
  $env:RUSTY_FIXTURE_ARCHIVE = $Archive
  $env:RUSTY_FIXTURE_SUMS = $Manifest

  function Invoke-WebRequest {
    param([string]$Uri, [string]$OutFile)
    if ($Uri.EndsWith("rusty-windows-x86_64.zip")) {
      Copy-Item -LiteralPath $env:RUSTY_FIXTURE_ARCHIVE -Destination $OutFile
    }
    elseif ($Uri.EndsWith("SHA256SUMS-windows-x86_64")) {
      Copy-Item -LiteralPath $env:RUSTY_FIXTURE_SUMS -Destination $OutFile
    }
    else {
      throw "Unexpected fixture URL: $Uri"
    }
  }

  $Installer = Join-Path $Root "rusty-install.ps1"
  & $Installer -InstallDir $Install
  if ($LASTEXITCODE -ne 0) { throw "First install failed with exit code $LASTEXITCODE" }
  & (Join-Path $Install "rusty.exe") version
  if ($LASTEXITCODE -ne 0) { throw "Installed Rusty version check failed" }

  & $Installer -InstallDir $Install
  if ($LASTEXITCODE -ne 0) { throw "Upgrade install failed with exit code $LASTEXITCODE" }
  if (-not (Test-Path -LiteralPath (Join-Path $Install "rusty.previous.exe") -PathType Leaf)) {
    throw "Upgrade did not preserve the previous binary"
  }

  & $Installer -InstallDir $Install -Rollback
  if ($LASTEXITCODE -ne 0) { throw "Rollback failed with exit code $LASTEXITCODE" }
  & (Join-Path $Install "rusty.exe") version
  if ($LASTEXITCODE -ne 0) { throw "Rolled-back Rusty version check failed" }

  & $Installer -InstallDir $Install
  if ($LASTEXITCODE -ne 0) { throw "Post-rollback install failed with exit code $LASTEXITCODE" }
  & $Installer -InstallDir $Install -Uninstall
  if (Test-Path -LiteralPath (Join-Path $Install "rusty.exe")) { throw "Uninstall left the current binary behind" }
  if (-not (Test-Path -LiteralPath (Join-Path $Install "rusty.previous.exe"))) {
    throw "Uninstall removed the preserved previous binary"
  }
  Write-Host "Rusty Windows install/upgrade/rollback/uninstall tests passed"
}
finally {
  Remove-Item Env:RUSTY_FIXTURE_ARCHIVE, Env:RUSTY_FIXTURE_SUMS -ErrorAction SilentlyContinue
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Temp
}
