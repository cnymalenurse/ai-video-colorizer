; Inno Setup installer
[Setup]
AppName=AI Video Colorizer
AppVersion=1.0
AppPublisher=Michael Curkendall
DefaultDirName={autopf}\AI Video Colorizer
DefaultGroupName=AI Video Colorizer
OutputBaseFilename=AI Video Colorizer Setup
Compression=lzma
SolidCompression=yes
SetupIconFile=AI Video Colorizer.ico

[Files]
Source: "app.py"; DestDir: "{app}"
Source: "engine.py"; DestDir: "{app}"
Source: "temporal_consensus.py"; DestDir: "{app}"
Source: "colorizer_diagnostics.py"; DestDir: "{app}"
Source: "hardware.py"; DestDir: "{app}"
Source: "model_runtime.py"; DestDir: "{app}"
Source: "color_utils.py"; DestDir: "{app}"
Source: "color_auto.py"; DestDir: "{app}"
Source: "color_learning.py"; DestDir: "{app}"
Source: "learning_backup.py"; DestDir: "{app}"
Source: "video_work.py"; DestDir: "{app}"
Source: "object_recognition.py"; DestDir: "{app}"
Source: "README.md"; DestDir: "{app}"
Source: "HELP.md"; DestDir: "{app}"
Source: "LICENSE.md"; DestDir: "{app}"
Source: "help_guide.py"; DestDir: "{app}"
Source: "help_images\*.png"; DestDir: "{app}\help_images"
Source: "requirements.txt"; DestDir: "{app}"
Source: "AI Video Colorizer.bat"; DestDir: "{app}"
Source: "AI Video Colorizer.ico"; DestDir: "{app}"
Source: "Uninstall AI Video Colorizer.bat"; DestDir: "{app}"
Source: "setup.bat"; DestDir: "{app}"
Source: "setup_runtime.ps1"; DestDir: "{app}"
Source: "setup_shortcuts.ps1"; DestDir: "{app}"
Source: "model_bundle.py"; DestDir: "{app}"
Source: "uninstall_files.ps1"; DestDir: "{app}"
Source: "verify_package.py"; DestDir: "{app}"
Source: "uninstall.py"; DestDir: "{app}"
Source: "third_party\ddcolor\*"; DestDir: "{app}\third_party\ddcolor"; Flags: recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\AI Video Colorizer"; Filename: "{app}\AI Video Colorizer.bat"; WorkingDir: "{app}"; IconFilename: "{app}\AI Video Colorizer.ico"
Name: "{autodesktop}\AI Video Colorizer"; Filename: "{app}\AI Video Colorizer.bat"; WorkingDir: "{app}"; IconFilename: "{app}\AI Video Colorizer.ico"
Name: "{autoprograms}\Uninstall AI Video Colorizer"; Filename: "{app}\Uninstall AI Video Colorizer.bat"; WorkingDir: "{app}"
