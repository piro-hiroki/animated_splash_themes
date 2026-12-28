#!/usr/bin/env python3
"""Split one simulator recording of example/lib/record_previews.dart into doc/<style>.gif.

The recorder shows a solid magenta screen between styles; this script finds those
runs and cuts the footage in between. GIFs are encoded with a per-clip palette and
no lossy pass, which is what keeps them free of streaks and ghosting.

Usage: tool/split_previews.py <recording.mp4> [out_dir]
"""
import subprocess
import sys
from pathlib import Path

STYLES = ["particles", "neon", "grid", "bounce", "expand", "aurora"]
PROBE_FPS = 30
GIF_FPS = 15
GIF_WIDTH = 300
# Leave a few frames after the marker so the first GIF frame is the splash itself.
HEAD_TRIM = 0.10
TAIL_TRIM = 0.10


def marker_runs(video: str) -> list[tuple[float, float]]:
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", video, "-vf",
         f"fps={PROBE_FPS},crop=iw/2:ih/2,scale=1:1", "-f", "rawvideo",
         "-pix_fmt", "rgb24", "-"],
        check=True, capture_output=True).stdout
    runs, start = [], None
    for i in range(len(raw) // 3):
        r, g, b = raw[i * 3:i * 3 + 3]
        is_marker = r > 200 and b > 200 and g < 70
        if is_marker and start is None:
            start = i
        elif not is_marker and start is not None:
            runs.append((start / PROBE_FPS, i / PROBE_FPS))
            start = None
    runs = [r for r in runs if r[1] - r[0] > 0.3]
    # simctl only writes frames when the screen changes, so the closing marker
    # (a still screen) can be a single frame long. Keep it whatever its length.
    if start is not None:
        runs.append((start / PROBE_FPS, len(raw) // 3 / PROBE_FPS))
    return runs


def main() -> None:
    video = sys.argv[1]
    out_dir = Path(sys.argv[2] if len(sys.argv) > 2 else "doc")
    runs = marker_runs(video)
    if len(runs) != len(STYLES) + 1:
        sys.exit(f"expected {len(STYLES) + 1} marker runs, found {len(runs)}: {runs}")
    for style, (_, begin), (end, _) in zip(STYLES, runs, runs[1:]):
        begin += HEAD_TRIM
        end -= TAIL_TRIM
        out = out_dir / f"{style}.gif"
        filters = (
            f"fps={GIF_FPS},scale={GIF_WIDTH}:-2:flags=lanczos,split[a][b];"
            "[a]palettegen=max_colors=256:stats_mode=diff[p];"
            "[b][p]paletteuse=dither=sierra2_4a:diff_mode=rectangle"
        )
        subprocess.run(
            ["ffmpeg", "-v", "error", "-y", "-ss", f"{begin:.3f}", "-t",
             f"{end - begin:.3f}", "-i", video, "-filter_complex", filters,
             "-loop", "0", str(out)], check=True)
        print(f"{out}  {end - begin:.2f}s  {out.stat().st_size / 1024:.0f} KB")


if __name__ == "__main__":
    main()
