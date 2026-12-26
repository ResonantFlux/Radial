# GoldenRatio Radial 2.0

A Windows shortcut wheel with animated selection and a four-way Paste fan.

## Run

Extract Flight.zip into Radial so Flight.dat sits beside Radial.ahk and Radial.ini.
Run Radial.ahk with AutoHotkey v1.1.33+ Unicode, or include it once at the bottom of GoldenRatio with the Radial folder beside the parent script.

Press the key left of 1 (SC029) with R. Click a command or move outward to trigger a gesture. Esc and right-click cancel. Set Gesture=0 in Radial.ini for click selection. Override shortcuts in sections named for the target executable. Bind F23 and F24 in the editor for InPlace and AsLink.

## Development

From the repository root, install the optional art and verification dependencies with
`python -m pip install -r requirements.txt`. Restore the asset using
`python -m zipfile -e Flight.zip Radial` in a fresh checkout. Run `python verify.py` for static checks.

Edit render.py and run `python render.py` to produce candidate.dat using the bundled Montserrat font (see font/OFL.txt). To adopt a new render, back up the old asset, copy candidate.dat to Radial/Flight.dat, run verification and check the visuals on Windows. Repack with `python -m zipfile -c Flight.zip Radial/Flight.dat`. Commit the ZIP only for asset changes.
