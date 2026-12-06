param([string]$AppDir = $PSScriptRoot)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$AppDir = (Resolve-Path -LiteralPath $AppDir).Path
$runtime = Join-Path $AppDir "runtime"
$python = Join-Path $runtime "python\python.exe"

function Test-Python {
    foreach ($name in @("py", "python")) {
        if (Get-Command $name -ErrorAction SilentlyContinue) {
            if ($name -eq "py") { & $name -3 -c "import sys; sys.exit(sys.version_info < (3, 11))" 2>$null }
            else { & $name -c "import sys; sys.exit(sys.version_info < (3, 11))" 2>$null }
            if ($LASTEXITCODE -eq 0) { return $true }
        }
    }
    if (Test-Path -LiteralPath $python) {
        & $python -c "import sys; sys.exit(sys.version_info < (3, 11))"
        return ($LASTEXITCODE -eq 0)
    }
    return $false
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ("aivc-runtime-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $temp | Out-Null
try {
    if (-not (Test-Python)) {
        Write-Host "Installing Python 3.12 locally for this program (internet required)..."
        $installer = Join-Path $temp "python-installer.exe"
        Invoke-WebRequest -UseBasicParsing -Uri "https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe" -OutFile $installer
        $signature = Get-AuthenticodeSignature -FilePath $installer
        if ($signature.Status -ne "Valid" -or $signature.SignerCertificate.Subject -notmatch "Python Software Foundation") {
            throw "Python installer signature could not be verified. No installer was run."
        }
        $target = Join-Path $runtime "python"
        $process = Start-Process -FilePath $installer -ArgumentList @(
            "/quiet", "InstallAllUsers=0", ('TargetDir="' + $target + '"'),
            "Include_launcher=0", "Include_pip=1", "Include_tcltk=1", "Include_test=0", "PrependPath=0"
        ) -Wait -PassThru
        if ($process.ExitCode -ne 0 -or -not (Test-Python)) {
            throw "Python installation failed (exit $($process.ExitCode)). Run setup again after resolving the error."
        }
    }
    $ffmpegDir = Join-Path $runtime "ffmpeg"
    $env:PATH = (Join-Path $ffmpegDir "bin") + ";" + $env:PATH
    if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue) -or -not (Get-Command ffprobe -ErrorAction SilentlyContinue)) {
        Write-Host "Downloading a Windows FFmpeg GPL build and verifying its published SHA-256..."
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/BtbN/FFmpeg-Builds/releases/latest"
        $asset = @($release.assets | Where-Object { $_.name -match '^ffmpeg-.*-win64-gpl\.zip$' })
        if ($asset.Count -ne 1 -or $asset[0].digest -notmatch '^sha256:[a-fA-F0-9]{64}$') {
            throw "No unambiguous FFmpeg archive with a published SHA-256 was found."
        }
        $archive = Join-Path $temp "ffmpeg.zip"
        Invoke-WebRequest -UseBasicParsing -Uri $asset[0].browser_download_url -OutFile $archive
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $asset[0].digest.Substring(7)) {
            throw "FFmpeg download failed its integrity check. No downloaded executable was run."
        }
        $extract = Join-Path $temp "ffmpeg"
        Expand-Archive -LiteralPath $archive -DestinationPath $extract
        $folders = @(Get-ChildItem -LiteralPath $extract -Directory | Where-Object {
            (Test-Path -LiteralPath (Join-Path $_.FullName "bin\ffmpeg.exe")) -and
            (Test-Path -LiteralPath (Join-Path $_.FullName "bin\ffprobe.exe"))
        })
        if ($folders.Count -ne 1) { throw "FFmpeg archive does not contain the expected program layout." }
        New-Item -ItemType Directory -Path $ffmpegDir -Force | Out-Null
        Get-ChildItem -LiteralPath $folders[0].FullName | Copy-Item -Destination $ffmpegDir -Recurse -Force
    }
    $version = & ffmpeg -hide_banner -version
    if ($LASTEXITCODE -ne 0) { throw "FFmpeg could not start." }
    $version | Select-Object -First 1
    $version = & ffprobe -hide_banner -version
    if ($LASTEXITCODE -ne 0) { throw "ffprobe could not start." }
    $version | Select-Object -First 1
    Write-Host "Python and FFmpeg are ready."
}
finally {
    Remove-Item -LiteralPath $temp -Recurse -Force
}
