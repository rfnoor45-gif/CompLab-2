#!/bin/sh
# Makes the bundled Arabic title font from the upstream Kufam.
#
#   sh tool/build_title_font.sh path/to/Kufam[wght].ttf
#
# Needs fontTools. Upstream: https://github.com/google/fonts/tree/main/ofl/kufam
# Two changes, both allowed by its licence, which reserves no font name:
# - Arabic only. Schibsted Grotesk sets all Latin and numerals.
# - Without `calt`, which joins lam to hah, khah and jeem so tightly that the
#   word for "map" loses a letter.
set -e
python3 -m fontTools.subset "$1" \
  --unicodes="U+0020,U+00A0,U+0600-06FF,U+0750-077F,U+200C-200F,U+2066-2069,U+FB50-FDFF,U+FE70-FEFF" \
  --layout-features="ccmp,locl,init,medi,fina,rlig,liga,mark,mkmk,kern,curs" \
  --output-file=assets/fonts/kufam/Kufam-Arabic-Variable.ttf
