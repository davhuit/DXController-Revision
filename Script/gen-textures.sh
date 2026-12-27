#!/bin/sh
# Regenerates Script/DXController/Textures/*.pcx (imported by DXControllerTextures.uc)
# with DXController's asset generators. Needs python3 + pillow + numpy.
set -e
cd "$(dirname "$0")"
T=DXController/Textures; A=assets
W=$(mktemp -d); M=$(mktemp -d); V=$(mktemp -d); R=$(mktemp -d); O=$(mktemp -d)
rm -rf $T; mkdir -p $T
python3 $A/gen-wheel.py $W; python3 $A/gen-menu-bg.py $M; python3 $A/gen-veil.py $V; python3 $A/gen-radar.py $R; python3 $A/gen-objectives.py $O
python3 $A/png-to-pcx.py $A/XboxSeries $T --size 64 --mode masked
python3 $A/png-to-pcx.py $W $T --size 1024 --mode masked --key black
python3 $A/png-to-pcx.py $W/wedges $T --size 1024 --mode grey
python3 $A/png-to-pcx.py $W/veil $T --size 1024 --mode grey
python3 $A/png-to-pcx.py $M $T --size native --mode grey
python3 $A/png-to-pcx.py $V $T --size native --mode grey
python3 $A/png-to-pcx.py $R $T --size native --mode grey
python3 $A/png-to-pcx.py $O $T --size native --mode grey
rm -rf $W $M $V $R $O
