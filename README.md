# AI Video Colorizer

**Work in progress. Free to use. Not to be sold.** Created by Michael Curkendall.

Colorize black-and-white videos locally on Windows, compare multiple looks, adjust color strength and brightness, and guide object colors. Colors are plausible estimates, not recovered historical originals.

## Download and install - no GitHub experience needed

### [Download the full installer ZIP](https://github.com/cnymalenurse/ai-video-colorizer/releases/latest/download/AI-Video-Colorizer-Installer.zip)

1. Click the download link above. No GitHub account or Git installation is needed.
2. In Downloads, right-click **AI-Video-Colorizer-Installer.zip** and choose **Extract All**.
3. Keep the extracted folder somewhere permanent and writable, such as your Documents folder. **Do not run setup from inside the ZIP.**
4. Open the extracted folder and double-click **setup.bat**.
5. Setup prepares Python and FFmpeg if missing, installs the Python dependencies, downloads/verifies three DDColor checkpoints (about 2 GB), and creates shortcuts. Keep the setup window open until it finishes. The installation can take a while.
6. Launch **AI Video Colorizer** using its shortcut or **AI Video Colorizer.bat**.
7. Select a video and output location, compare looks, try a short preview, then process the full video.

**This is an internet-assisted installer, not an offline bundle.** The ZIP contains the program and setup scripts; runtime libraries and large models are downloaded separately. Windows 10/11, 64-bit, a writable installation folder, internet for first setup and several GB of spare disk space are needed. A supported GPU helps; CPU processing is slower. Additional optional models have separate downloads/licenses.

Windows may warn about an unsigned downloaded script. Check that it came from this repository and review it before choosing to run it; do not disable Windows security globally. If setup fails, read its error, correct the stated problem and run **setup.bat** again.

The green **Code -> Download ZIP** button downloads the source checkout. Beginners should use the **installer ZIP link above**, not GitHub's automatically generated “Source code” release files.

## Recommended hardware and compatibility warning

**Resource-intensive software:** long videos and large neural models can use substantial CPU, RAM, GPU memory, storage and electricity. **The program may not run on some computers or graphics cards.** A compatible graphics driver does not guarantee that every model fits or works.

These are practical recommendations, not measured universal minimums:

| Component | Recommended starting point |
| --- | --- |
| Operating system | 64-bit Windows 10 or 11, with current supported drivers |
| CPU | Recent 6-core or better Intel Core i5/i7 or AMD Ryzen 5/7 |
| System RAM | 16 GB or more; 32 GB preferred for long videos or multitasking |
| GPU | NVIDIA CUDA-capable RTX card with at least 8 GB VRAM; 12 GB provides more room for larger models |
| Example desktop GPUs | RTX 3060 **12 GB**, RTX 4060 **8 GB**, or RTX 4070 **12 GB**, subject to model/driver support |
| Storage | SSD; plan for at least 20 GB free for setup/models and substantially more for source, previews and output |
| Laptop use | AC power and good cooling; laptop GPU VRAM can differ from the desktop card of the same name |

The current DDColor runtime accelerates on supported **NVIDIA CUDA** GPUs. AMD/Intel graphics do not imply equivalent acceleration; the colorizer may run on CPU instead, much more slowly. Older/integrated GPUs, limited VRAM, unsupported architectures/drivers or low RAM may prevent processing. Use Tiny, smaller output and a short test first. CPU use is capped at at most 12 threads; more installed cores do not remove GPU/memory limits.

On CUDA, the colorizer uses a bounded OpenCV thread pool and reuses per-frame edge masks during stabilization and color-gap repair. The existing motion and boundary checks remain in place. Speed gains vary with the video, hardware, model and settings.

## What is included

**DDColor Tiny, Large and Artistic:** three separately installed checkpoints with different estimated colors.
**Github AI Colorize:** Tiny plus custom motion-checked color consistency, not a fourth trained checkpoint.
**Color controls:** saturation, variation strength, brightness, warm-cast reduction, dark-scene assist and guided category palettes.
**Scene treatments:** manual review and optional local semantic scene detection.
**Help me:** searchable, illustrated local help covering workflows, switches, manual changes, privacy, troubleshooting and credits.

Open **Help me** or press **F1**, or read [the complete user guide](HELP.md).

## Privacy and learning

Processing is local. Your videos and learned information are not uploaded to a GitHub page. Optional Commons learning is a separate opt-in that downloads licensed example thumbnails and keeps compact local statistics/attribution. Internet permissions, model downloads and local learning backups are explained in the guide.

## Comments, suggestions and problems

**This program is a work in progress. Suggestions will be considered for possible implementation in later versions; submission does not guarantee implementation or a timetable.**

Use [Discussions for comments, questions and suggestions](https://github.com/cnymalenurse/ai-video-colorizer/discussions). For reproducible faults, [open an issue](https://github.com/cnymalenurse/ai-video-colorizer/issues).

Include the release version, task, expected result and error message. Remove private paths, personal information and credentials. Share only media you have permission to share. Commenting requires a GitHub account; downloading the public installer does not.

## Terms and credits

Free to use and **not to be sold**. Preserve authorship/copyright notices. Third-party software and models keep their own licenses and restrictions; see [LICENSE.md](LICENSE.md), [credits and model guidance](HELP.md#credits-assets-and-terms), and the bundled `third_party` notices. Input-media rights remain your responsibility.

Python/Tkinter, FFmpeg, PyTorch, DDColor/ReOldify, OpenCV/YuNet, NumPy, Pillow and optional model/runtime projects are credited in the guide. Development assistance: GitHub Copilot and Claude AI. Neither is an online colorization engine in this application.
