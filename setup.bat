@echo off
setlocal EnableExtensions

title AI Video Colorizer Installer

set "APP_NAME=AI Video Colorizer"
set "INSTALL_DIR=%~dp0"
set "LAUNCHER=%~dp0AI Video Colorizer.bat"
set "VENV_PYTHON=%~dp0.venv\Scripts\python.exe"

echo.
echo Setting up %APP_NAME% in the extracted folder:
echo %INSTALL_DIR%
echo.

if not exist "%~dp0app.py" (
    echo Application files were not found beside setup.bat.
    echo Extract the complete installer ZIP, then run setup.bat again.
    pause
    exit /b 1
)

echo Creating Desktop and Start Menu shortcuts before installing dependencies...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_shortcuts.ps1"
if errorlevel 1 (
    echo.
    echo Shortcut creation failed. Check the error above and run setup again.
    echo You can also run "%LAUNCHER%" directly after dependencies are installed.
    pause
    exit /b 1
)
echo Shortcuts created. The app will be ready after dependency installation succeeds.
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_runtime.ps1" -AppDir "%~dp0."
if errorlevel 1 (
    echo Runtime setup failed. Review the error above, then retry setup.
    pause
    exit /b 1
)
set "PATH=%~dp0runtime\ffmpeg\bin;%PATH%"
if exist "%~dp0runtime\python\python.exe" (
    "%~dp0runtime\python\python.exe" -m venv "%~dp0.venv"
    if errorlevel 1 goto venv_failed
    goto dependencies
)

where py >nul 2>&1
if not errorlevel 1 (
    py -3 -c "import sys; sys.exit(sys.version_info < (3, 11))" >nul 2>&1
    if not errorlevel 1 goto create_venv_with_py
)

where python >nul 2>&1
if errorlevel 1 (
    echo.
    echo Python 3.11 or newer is not installed or is not on PATH.
    echo Install Python 3.11 or newer from https://www.python.org/downloads/
    pause
    exit /b 1
)
python -c "import sys; sys.exit(sys.version_info < (3, 11))" >nul 2>&1
if errorlevel 1 (
    echo Python 3.11 or newer is required.
    pause
    exit /b 1
)
python -m venv "%~dp0.venv"
if errorlevel 1 goto venv_failed
goto dependencies

:create_venv_with_py
py -3 -m venv "%~dp0.venv"
if errorlevel 1 goto venv_failed

:dependencies
echo Installing dependencies into the extracted folder's .venv...
"%VENV_PYTHON%" -m pip install --disable-pip-version-check -r "%~dp0requirements.txt"
if errorlevel 1 (
    echo.
    echo Dependency installation failed. The program files remain in this folder.
    pause
    exit /b 1
)

where nvidia-smi >nul 2>&1
if not errorlevel 1 (
    echo NVIDIA GPU detected. Installing the CUDA build of PyTorch for much faster colorization...
    "%VENV_PYTHON%" -m pip install --disable-pip-version-check --upgrade --force-reinstall --no-deps torch --index-url https://download.pytorch.org/whl/cu126
    if errorlevel 1 echo CUDA PyTorch install failed; the CPU version will be used.
)

echo.
echo Downloading and verifying three DDColor checkpoints (about 2 GB).
echo Github AI Colorize uses Tiny with custom temporal processing, so it needs no fourth checkpoint.
echo Automatic majority-color stabilization requires no extra model download.
echo This is a one-time download; finished files are skipped if you run setup again.
"%VENV_PYTHON%" "%~dp0install_models.py"
if errorlevel 1 (
    echo.
    echo One or more models did not download. Run setup.bat again to retry,
    echo or use the engine installer button in the program.
)

echo.
echo Setup complete. The program remains in:
echo %INSTALL_DIR%
echo Creating the first-run hardware profile marker...
powershell -NoProfile -Command "[guid]::NewGuid().ToString() | Set-Content -LiteralPath (Join-Path $env:INSTALL_DIR '.aivc-install-id') -Encoding ASCII"
if errorlevel 1 (
    echo Could not create the hardware profile marker. Check folder permissions and run setup again.
    pause
    exit /b 1
)
echo.
echo An Ultralytics settings-schema notice, if shown during local object detection,
echo is informational and does not indicate an install failure. Real dependency
echo and application errors remain visible.
choice /C YN /N /M "Launch AI Video Colorizer now? [Y,N]"
if errorlevel 2 goto finished
start "" "%LAUNCHER%"

:finished
exit /b 0

:venv_failed
echo.
echo Could not create the local Python environment in:
echo %~dp0.venv
echo The extracted folder must allow file writes.
pause
exit /b 1
