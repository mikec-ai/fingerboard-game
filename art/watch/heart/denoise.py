"""Optional fallback for Linux builds of Blender without OpenImageDenoise.

python -m pip install --target /tmp/oidn oidn==0.2.1
OIDN_PATH=/tmp/oidn node scripts/watch-cycles.mjs /tmp/heart.png
"""
import sys

import numpy as np
import oidn
from PIL import Image


image = Image.open(sys.argv[1]).convert('RGB')
pixels = np.array(image, dtype=np.float32) / 255
clean = np.empty_like(pixels)

device = oidn.NewDevice()
oidn.CommitDevice(device)
filt = oidn.NewFilter(device, 'RT')
for key, buffer in [('color', pixels), ('output', clean)]:
    oidn.SetSharedFilterImage(filt, key, buffer, oidn.FORMAT_FLOAT3, *image.size)
oidn.CommitFilter(filt)
oidn.ExecuteFilter(filt)
error = oidn.GetDeviceError(device)
oidn.ReleaseFilter(filt)
oidn.ReleaseDevice(device)
if error:
    raise RuntimeError(f'OpenImageDenoise failed with code {error}')

# Retain fine surface detail on hammered and threaded parts.
result = np.clip(.93 * clean + .07 * pixels, 0, 1)
Image.fromarray(np.rint(255 * result).astype(np.uint8)).save(sys.argv[1])
