"""Yerel ve deterministik RGB görsel fixture'ı oluştur."""
from pathlib import Path
import struct
import zlib

WIDTH = 2048
HEIGHT = 1536


def chunk(kind, data):
    return (
        struct.pack(">I", len(data))
        + kind
        + data
        + struct.pack(">I", zlib.crc32(kind + data))
    )


def row(y):
    bands = [
        (40, 85 + y // 16, 180),
        (225, 110 + y // 16, 55),
        (45, 150, 70 + y // 16),
        (150, 70 + y // 16, 160),
    ]
    return b"\0" + b"".join(bytes(rgb) * (WIDTH // 4) for rgb in bands)


header = struct.pack(">2I5B", WIDTH, HEIGHT, 8, 2, 0, 0, 0)
pixels = b"".join(row(y) for y in range(HEIGHT))
png = (
    b"\x89PNG\r\n\x1a\n"
    + chunk(b"IHDR", header)
    + chunk(b"IDAT", zlib.compress(pixels, level=9))
    + chunk(b"IEND", b"")
)
root = Path(__file__).resolve().parents[2]
for directory in ("code/F16_M06/image_lab", "exercises/F16_M06", "cozumler/F16_M06"):
    (root / directory / "assets/sample.png").write_bytes(png)

