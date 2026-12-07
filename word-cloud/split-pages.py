# Split a two-page stacked screenshot into one PNG per page (no PIL: sips converts via BMP).
# Usage: python3 split-pages.py in.png out-p1.png out-p2.png
import os
import struct
import subprocess
import sys
import tempfile

src, *outs = sys.argv[1:]
tmp = tempfile.mkdtemp()
bmp = os.path.join(tmp, "all.bmp")
subprocess.run(["sips", "-s", "format", "bmp", src, "--out", bmp], check=True, capture_output=True)
b = open(bmp, "rb").read()
off = struct.unpack("<I", b[10:14])[0]
w, h = struct.unpack("<ii", b[18:26])
bpp = struct.unpack("<H", b[28:30])[0]
stride = ((bpp * w + 31) // 32) * 4
n = len(outs)
ph = abs(h) // n
for i, out in enumerate(outs):
    # BMP rows run bottom-up when the height is positive
    k = (n - 1 - i) if h > 0 else i
    rows = b[off + stride * ph * k : off + stride * ph * (k + 1)]
    hdr = bytearray(b[:off])
    struct.pack_into("<i", hdr, 22, ph if h > 0 else -ph)
    struct.pack_into("<I", hdr, 2, off + len(rows))
    struct.pack_into("<I", hdr, 34, len(rows))
    part = os.path.join(tmp, f"p{i}.bmp")
    open(part, "wb").write(bytes(hdr) + rows)
    subprocess.run(["sips", "-s", "format", "png", part, "--out", out], check=True, capture_output=True)
