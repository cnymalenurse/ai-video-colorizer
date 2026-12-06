param(
    [switch]$ValidateOnly,
    [string]$ShortcutRoot,
    [string]$ShortcutName = "AI Video Colorizer.lnk"
)

$ErrorActionPreference = "Stop"
$install = [System.IO.Path]::GetFullPath($PSScriptRoot)
$launcher = Join-Path $install "AI Video Colorizer.bat"
$icon = Join-Path $install "AI Video Colorizer.ico"
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) {
    throw "Launcher was not found in the extracted folder: $launcher"
}
if (-not (Test-Path -LiteralPath $icon -PathType Leaf)) {
    throw "Shortcut artwork was not found. Extract the complete installer ZIP again: $icon"
}

$commandProcessor = $env:ComSpec
if (-not $commandProcessor) {
    $commandProcessor = Join-Path $env:SystemRoot "System32\cmd.exe"
}
if (-not (Test-Path -LiteralPath $commandProcessor -PathType Leaf)) {
    throw "Windows command processor was not found: $commandProcessor"
}

if ($ValidateOnly) {
    Write-Output $install
    exit 0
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
    if (-not $desktop -or -not $startMenu) {
        throw "Windows did not provide a Desktop or Start Menu folder."
    }
    $programs = Join-Path $startMenu "Programs"
}

foreach ($directory in @($desktop, $programs)) {
    if (-not $directory) {
        throw "A shortcut destination folder could not be resolved."
    }
    if (-not (Test-Path -LiteralPath $directory -PathType Container)) {
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
    }
}

$shell = New-Object -ComObject WScript.Shell
$shortcuts = @(
    (Join-Path $desktop $ShortcutName),
    (Join-Path $programs $ShortcutName)
)

foreach ($shortcutPath in $shortcuts) {
    try {
        $shortcut = $shell.CreateShortcut($shortcutPath)
        $shortcut.TargetPath = $commandProcessor
        $shortcut.Arguments = '/d /c ""{0}""' -f $launcher
        $shortcut.WorkingDirectory = $install
        $shortcut.IconLocation = "$icon,0"
        $shortcut.Description = "AI Video Colorizer"
        $shortcut.Save()

        if (-not (Test-Path -LiteralPath $shortcutPath -PathType Leaf)) {
            throw "Windows did not create the shortcut file."
        }
        $saved = $shell.CreateShortcut($shortcutPath)
        if (
            $saved.TargetPath -ne $commandProcessor -or
            $saved.WorkingDirectory -ne $install -or
            -not $saved.Arguments.Contains($launcher) -or
            $saved.IconLocation -ne "$icon,0"
        ) {
            throw "The saved shortcut did not retain its launcher target, working folder and icon."
        }
        Write-Output "Created and verified shortcut: $shortcutPath"
    } catch {
        throw "Could not create or verify shortcut '$shortcutPath': $($_.Exception.Message)"
    }
}
