# x2y installer for Windows (PowerShell 5+ / 7+).
# Env:
#   X2Y_REPO           GitHub repo owner/name (default placeholder, change before release)
#   X2Y_VERSION        Pin a version (default: latest from latest.json)
#   X2Y_DOWNLOAD_BASE  Mirror/download base directory URL (optional)
#   X2Y_INSTALL_DIR    Install directory (default: $env:LOCALAPPDATA\Programs\x2y)
$ErrorActionPreference = 'Stop'

$repo = if ($env:X2Y_REPO) { $env:X2Y_REPO } else { 'flashtype193/x2y' }
$target = 'x86_64-pc-windows-gnu'
$installDir = if ($env:X2Y_INSTALL_DIR) { $env:X2Y_INSTALL_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\x2y' }

if (-not [Environment]::Is64BitOperatingSystem) {
  throw 'x2y install: only 64-bit Windows is supported'
}

$baseOverride = $env:X2Y_DOWNLOAD_BASE
$version = $env:X2Y_VERSION
$manifest = $null
if (-not $version) {
  $manifestUrl = if ($baseOverride) { "$($baseOverride.TrimEnd('/'))/latest.json" } else { "https://github.com/$repo/releases/latest/download/latest.json" }
  $manifest = Invoke-RestMethod -Uri $manifestUrl
  $version = [string]$manifest.version
  if (-not $version) { throw "x2y install: cannot read version from $manifestUrl" }
}
$tag = if ($env:X2Y_TAG) { $env:X2Y_TAG } else { "v$version" }
$base = if ($baseOverride) { $baseOverride.TrimEnd('/') } else { "https://github.com/$repo/releases/download/$tag" }
$file = "x2y-$version-$target.zip"
$url = "$base/$file"

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("x2y-" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  $archive = Join-Path $tmp $file
  Write-Host "x2y install: downloading $url"
  Invoke-WebRequest -Uri $url -OutFile $archive

  $expected = $null
  try {
    if (-not $manifest) {
      $manifestUrl = if ($baseOverride) { "$base/latest.json" } else { "https://github.com/$repo/releases/latest/download/latest.json" }
      $manifest = Invoke-RestMethod -Uri $manifestUrl
    }
    $prop = $manifest.assets.PSObject.Properties[$target]
    if ($prop -and $prop.Value.sha256) { $expected = [string]$prop.Value.sha256 }
  } catch {
    $expected = $null
  }
  if ($expected) {
    $actual = (Get-FileHash -Algorithm SHA256 -Path $archive).Hash.ToLowerInvariant()
    if ($actual -ne $expected.ToLowerInvariant()) {
      throw "x2y install: checksum mismatch for $file (expected $expected, got $actual)"
    }
    Write-Host 'x2y install: checksum ok'
  } else {
    Write-Warning 'x2y install: checksum not found in latest.json; skipping verification'
  }

  $extract = Join-Path $tmp 'extract'
  Expand-Archive -Path $archive -DestinationPath $extract -Force
  $bin = Join-Path $extract 'x2y.exe'
  if (-not (Test-Path $bin)) { throw 'x2y install: archive does not contain x2y.exe' }
  New-Item -ItemType Directory -Path $installDir -Force | Out-Null
  Copy-Item -Path $bin -Destination (Join-Path $installDir 'x2y.exe') -Force
  Write-Host "x2y install: installed $(Join-Path $installDir 'x2y.exe')"
  & (Join-Path $installDir 'x2y.exe') --version
  $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
  if (($userPath -split ';') -notcontains $installDir) {
    Write-Host "x2y install: add $installDir to your user PATH, e.g.:"
    Write-Host "  [Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path','User') + ';$installDir', 'User')"
  }
} finally {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
