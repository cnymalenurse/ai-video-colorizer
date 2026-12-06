@echo off
setlocal
set "PATH=%~dp0runtime\ffmpeg\bin;%PATH%"
cd /d "%~dp0"
echo Starting AI Video Colorizer. The first launch may take a moment while local libraries initialize.
echo Ultralytics is loaded only when an optional local object-detector checkpoint is present.
if exist "%~dp0.venv\Scripts\python.exe" goto use_venv
py -3 app.py
if errorlevel 1 python app.py
goto finished

:use_venv
"%~dp0.venv\Scripts\python.exe" app.py

:finished
