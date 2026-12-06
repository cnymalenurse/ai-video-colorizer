@echo off
setlocal

set "UNINSTALLER=%~dp0uninstall.py"
set "PYTHONW=%~dp0.venv\Scripts\pythonw.exe"

if not exist "%UNINSTALLER%" (
    echo Uninstaller support file was not found:
    echo "%UNINSTALLER%"
    pause
    exit /b 1
)

if exist "%PYTHONW%" (
    start "" "%PYTHONW%" "%UNINSTALLER%"
    exit /b 0
)

where pyw >nul 2>&1
if not errorlevel 1 (
    start "" pyw -3 "%UNINSTALLER%"
    exit /b 0
)

where pythonw >nul 2>&1
if not errorlevel 1 (
    start "" pythonw "%UNINSTALLER%"
    exit /b 0
)

echo Python with Tkinter was not found. Run setup.bat first, or install Python.
pause
exit /b 1
