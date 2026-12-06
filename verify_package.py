import os
import zipfile


required = {
    "app.py", "engine.py", "hardware.py", "README.md",
    "requirements.txt", "AI Video Colorizer.bat",
    "Uninstall AI Video Colorizer.bat", "uninstall.py", "setup.bat",
    "model_runtime.py", "model_bundle.py", "color_utils.py", "color_auto.py", "color_learning.py",
    "object_recognition.py", "learning_backup.py", "video_work.py", "color_review.py", "install_models.py", "scene_memory.py", "garment_masks.py", "scene_classifier.py", "scene_plan.py",
    "colorizer_diagnostics.py", "temporal_consensus.py",
    "setup_shortcuts.ps1", "uninstall_files.ps1",
    "AI Video Colorizer.ico",
    "installer.iss", "verify_package.py", "HELP.md", "help_guide.py", "setup_runtime.ps1", "LICENSE.md",
}
vendor_required = {
    os.path.join("third_party", "yunet", "face_detection_yunet_2023mar.onnx"),
    os.path.join("third_party", "yunet", "LICENSE"),
    os.path.join("third_party", "ddcolor", "LICENSE"),
    os.path.join("third_party", "ddcolor", "ddcolor", "model.py"),
    os.path.join("third_party", "ddcolor", "basicsr", "archs",
                 "ddcolor_arch_utils", "unet.py"),
}


def verify(source_dir):
    all_required = required | vendor_required
    missing = sorted(
        name for name in all_required
        if not os.path.isfile(os.path.join(source_dir, name))
    )
    if missing:
        raise RuntimeError("Missing package files: " + ", ".join(missing))
    return all_required


def package_files(source_dir):
    files = set(verify(source_dir))
    image_dir = os.path.join(source_dir, "help_images")
    for name in ("color_main.png", "color_controls.png"):
        path = os.path.join(image_dir, name)
        if not os.path.isfile(path):
            raise RuntimeError("Missing help illustration: " + path)
        files.add(os.path.relpath(path, source_dir))
    vendor_dir = os.path.join(source_dir, "third_party", "ddcolor")
    for current, dirs, names in os.walk(vendor_dir):
        dirs[:] = sorted(name for name in dirs if name != "__pycache__")
        for name in names:
            path = os.path.join(current, name)
            files.add(os.path.relpath(path, source_dir))
    return sorted(files)


def build_installer_zip(source_dir, archive_path):
    files = package_files(source_dir)
    temp_path = archive_path + ".tmp"
    try:
        with zipfile.ZipFile(temp_path, "w", zipfile.ZIP_DEFLATED) as archive:
            for relative_path in files:
                archive.write(
                    os.path.join(source_dir, relative_path),
                    arcname=relative_path.replace(os.sep, "/"),
                )
        os.replace(temp_path, archive_path)
    finally:
        if os.path.exists(temp_path):
            os.remove(temp_path)
    with zipfile.ZipFile(archive_path, "r") as archive:
        packaged = set(archive.namelist())
    expected = {name.replace(os.sep, "/") for name in files}
    if packaged != expected:
        raise RuntimeError("Installer ZIP contents did not match the verified package files.")
    return len(files)


if __name__ == "__main__":
    source_dir = os.path.dirname(os.path.abspath(__file__))
    archive_path = os.path.join(source_dir, "AI-Video-Colorizer-Installer.zip")
    count = build_installer_zip(source_dir, archive_path)
    print("Verified {} files and rebuilt {}".format(count, archive_path))

