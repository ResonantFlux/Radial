# Radial development

Radial v2 is the product version. Preserve AutoHotkey v1.1 Unicode syntax, standalone and GoldenRatio include modes, SC029 + R, and existing INI keys unless a change is requested.
Edit Radial/Radial.ahk directly. Preserve target window focus and clipboard restoration. Keep gesture and click selection consistent. Avoid unrelated redesigns.

Flight.zip contains the runtime asset. Keep raw .dat files out of Git. Two 768 x 684 premultiplied BGRA surfaces precede 12 blocks of two little-endian int32 coordinates and 24 frames of 320 x 320 pixels. Keep renderer, reader and verify.py aligned.

Follow README.md for checks. Test affected paths only. On Windows check changed interactions in a disposable document, including cancellation and app-specific shortcuts where relevant. Report untested Windows behavior separately from static checks.
