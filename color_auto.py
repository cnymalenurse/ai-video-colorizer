"""Local, optional video-wide color finishing recommendations."""
import cv2
import numpy as np


def _noise_sigma(clip):
    samples = np.stack([frame[::2, ::2].mean(2) for frame in clip]).astype(np.float32)
    median = np.median(samples, axis=0)
    residual = np.abs(samples[len(samples) // 2] - median)
    still = np.abs(samples[-1] - samples[0]) < 6
    if still.mean() < 0.05:
        return None
    return float(np.median(residual[still]) * 1.4826 * 1.25)


def recommend(path, cancelled=lambda: False):
    """Return finishing overrides and a reason, or no overrides when motion prevents measurement."""
    cap = cv2.VideoCapture(path)
    try:
        if not cap.isOpened():
            raise RuntimeError("Could not open the video for automatic color analysis.")
        total = int(cap.get(cv2.CAP_PROP_FRAME_COUNT) or 0)
        if total <= 0:
            raise RuntimeError("The video has no frame count for automatic color analysis.")
        estimates = []
        readable = 0
        for i in range(6):
            if cancelled():
                raise InterruptedError("Automatic color analysis stopped.")
            start = int(total * (0.1 + 0.8 * i / 5))
            if not cap.set(cv2.CAP_PROP_POS_FRAMES, start):
                raise RuntimeError("Could not seek to a sample for automatic color analysis.")
            clip = []
            for _ in range(5):
                if cancelled():
                    raise InterruptedError("Automatic color analysis stopped.")
                ok, frame = cap.read()
                if not ok:
                    break
                clip.append(frame)
            if len(clip) >= 3:
                readable += 1
                sigma = _noise_sigma(clip)
                if sigma is not None:
                    estimates.append(sigma)
        if not readable:
            raise RuntimeError("Could not read enough frames for automatic color analysis.")
        if not estimates:
            return None, "Motion prevented a reliable grain estimate; using your manual finishing."
        noisy = float(np.median(estimates)) > 3
        return ({"chroma_gain": 0.9 if noisy else 1.0, "warm_cast_reduction": 0.4},
                "Calmer chroma for grainy footage." if noisy else "Natural chroma for clean footage.")
    finally:
        cap.release()
