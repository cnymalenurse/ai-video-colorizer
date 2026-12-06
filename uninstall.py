import os
import subprocess
import tkinter as tk
from tkinter import messagebox


root = tk.Tk()
root.withdraw()
program_dir = os.path.dirname(os.path.abspath(__file__))
script = os.path.join(program_dir, "uninstall_files.ps1")
if not os.path.isfile(script):
    messagebox.showerror("AI Video Colorizer Uninstaller", "Uninstall support file is missing.")
    raise SystemExit(1)

if not messagebox.askyesno(
    "AI Video Colorizer Uninstaller",
    "Remove AI Video Colorizer's program files, local .venv, and its own "
    "Desktop/Start Menu shortcuts from this extracted folder?\n\n"
    "The extracted folder and unrelated files inside it will be kept. This "
    "does not remove your Documents learned information backup, downloaded "
    "model weights or settings in AppData, user videos, or other shortcuts/files.",
):
    raise SystemExit(0)

powershell = os.path.join(
    os.environ.get("SystemRoot", r"C:\Windows"), "System32", "WindowsPowerShell",
    "v1.0", "powershell.exe",
)
if not os.path.isfile(powershell):
    messagebox.showerror("AI Video Colorizer Uninstaller", "Windows PowerShell was not found.")
    raise SystemExit(1)

try:
    subprocess.Popen(
        [
            powershell, "-NoProfile", "-ExecutionPolicy", "Bypass", "-NoExit",
            "-File", script, "-InstallDir", program_dir,
        ],
        creationflags=getattr(subprocess, "CREATE_NEW_CONSOLE", 0),
    )
except OSError as exc:
    messagebox.showerror(
        "AI Video Colorizer Uninstaller",
        "Could not start the uninstall process:\n" + str(exc),
    )
    raise SystemExit(1)
