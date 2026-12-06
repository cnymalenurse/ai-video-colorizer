param(
    [Parameter(Mandatory = $true)]
    [string]$InstallDir,
    [string]$ShortcutRoot
)

$ErrorActionPreference = "Stop"
$scriptInstall = [IO.Path]::GetFullPath($PSScriptRoot)
$requestedInstall = [IO.Path]::GetFullPath($InstallDir)
if (-not [string]::Equals(
    $scriptInstall, $requestedInstall, [StringComparison]::OrdinalIgnoreCase
)) {
    throw "Refusing to remove files outside the folder containing this uninstaller."
}
$install = (Resolve-Path -LiteralPath $scriptInstall).Path
$launcher = Join-Path $install "AI Video Colorizer.bat"
$commandProcessor = $env:ComSpec
if (-not $commandProcessor) {
    $commandProcessor = Join-Path $env:SystemRoot "System32\cmd.exe"
}
Start-Sleep -Seconds 2

$venv = Join-Path $install ".venv"
if (Test-Path -LiteralPath $venv) {
    $resolvedVenv = (Resolve-Path -LiteralPath $venv).Path
    $expectedVenv = [IO.Path]::GetFullPath($venv)
    if (-not [string]::Equals($resolvedVenv, $expectedVenv, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to remove a .venv path that resolves outside the install folder."
    }

    $running = @(Get-CimInstance Win32_Process -ErrorAction Stop | Where-Object {
        $_.Name -match '^python(w)?(\.exe)?$' -and (
            ($_.ExecutablePath -and $_.ExecutablePath.StartsWith($venv + '\', [StringComparison]::OrdinalIgnoreCase)) -or
            ($_.CommandLine -and $_.CommandLine.IndexOf($install, [StringComparison]::OrdinalIgnoreCase) -ge 0)
        )
    })
    if ($running.Count -gt 0) {
        throw "AI Video Colorizer or its Python environment is still running. Close it and retry uninstall. Program files were not removed."
    }
    $opencv = Join-Path $venv "Lib\site-packages\cv2\cv2.pyd"
    if (Test-Path -LiteralPath $opencv -PathType Leaf) {
        try {
            $probe = [IO.File]::Open($opencv, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::None)
            $probe.Close()
        } catch {
            throw "OpenCV is still in use or inaccessible. Close the colorizer and retry uninstall. Program files were not removed. Details: $($_.Exception.Message)"
        }
    }
    try {
        Remove-Item -LiteralPath $venv -Recurse -Force -ErrorAction Stop
    } catch {
        throw "Could not completely remove the Python environment. It may be partially removed; the uninstaller and program files were kept. Close programs using it and retry. Details: $($_.Exception.Message)"
    }
}

$programFiles = @(
    ".aivc-install-id",
    "app.py",
    "engine.py",
    "hardware.py",
    "model_runtime.py",
    "model_bundle.py",
    "color_utils.py",
    "color_auto.py",
    "color_learning.py",
    "learning_backup.py",
    "video_work.py",
    "colorizer_diagnostics.py",
    "scene_memory.py",
    "color_review.py",
    "install_models.py",
    "object_recognition.py",
    "README.md",
    "HELP.md",
    "LICENSE.md",
    "help_guide.py",
    "requirements.txt",
    "AI Video Colorizer.bat",
    "AI Video Colorizer.ico",
    "setup.bat",
    "setup_runtime.ps1",
    "setup_shortcuts.ps1",
    "verify_package.py",
    "installer.iss"
)

foreach ($name in @("color_main.png", "color_controls.png")) {
    $path = Join-Path $install ("help_images\" + $name)
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Remove-Item -LiteralPath $path -Force
    }
}

foreach ($name in $programFiles) {
    $path = Join-Path $install $name
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Remove-Item -LiteralPath $path -Force
    }
}

foreach ($vendor in @("third_party\ddcolor", "third_party\yunet")) {
    $vendoredModel = Join-Path $install $vendor
    if (Test-Path -LiteralPath $vendoredModel) {
        $resolvedModel = (Resolve-Path -LiteralPath $vendoredModel).Path
        $expectedModel = [IO.Path]::GetFullPath($vendoredModel)
        if (-not [string]::Equals($resolvedModel, $expectedModel, [StringComparison]::OrdinalIgnoreCase)) {
            throw "Refusing to remove a vendored model path that resolves outside the install folder."
        }
        Remove-Item -LiteralPath $vendoredModel -Recurse -Force
    }
}

if ($ShortcutRoot) {
    $desktop = Join-Path $ShortcutRoot "Desktop"
    $programs = Join-Path $ShortcutRoot "Start Menu\Programs"
} else {
    $desktop = [Environment]::GetFolderPath(
        [Environment+SpecialFolder]::DesktopDirectory
    )
    $startMenu = [Environment]::GetFolderPath(
        [Environment+SpecialFolder]::StartMenu
    )
    $programs = Join-Path $startMenu "Programs"
}

$shell = New-Object -ComObject WScript.Shell
$shortcuts = @(
    (Join-Path $programs "AI Video Colorizer.lnk"),
    (Join-Path $desktop "AI Video Colorizer.lnk")
)
foreach ($path in $shortcuts) {
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        $shortcut = $shell.CreateShortcut($path)
        $isLegacyTarget = [string]::Equals(
            $shortcut.TargetPath, $launcher, [StringComparison]::OrdinalIgnoreCase
        )
        $isCurrentTarget = [string]::Equals(
            $shortcut.TargetPath, $commandProcessor, [StringComparison]::OrdinalIgnoreCase
        ) -and $shortcut.Arguments.Contains($launcher)
        if (
            [string]::Equals(
                $shortcut.WorkingDirectory, $install,
                [StringComparison]::OrdinalIgnoreCase
            ) -and ($isLegacyTarget -or $isCurrentTarget)
        ) {
            Remove-Item -LiteralPath $path -Force
            Write-Output "Removed this installation's shortcut: $path"
        } else {
            Write-Output "Kept unrelated shortcut: $path"
        }
    }
}

foreach ($name in @("Uninstall AI Video Colorizer.bat", "uninstall.py", "uninstall_files.ps1")) {
    $path = Join-Path $install $name
    if (Test-Path -LiteralPath $path -PathType Leaf) {
        Remove-Item -LiteralPath $path -Force
    }
}
Write-Output "Uninstall complete. App-owned program files were removed from: $install"
Write-Output "AppData model weights and user files were not changed."
