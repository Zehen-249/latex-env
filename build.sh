#!/usr/bin/env bash
# Builds a pdflatex-only TeX tree for Osdag's PyLaTeX reports.
# Output: dist/osdag-latex-<os>-<arch>.tar.xz, e.g. linux-x86_64, linux-aarch64, mac-arm64,
# mac-x86_64, win-x86_64 (bin/, texmf-dist/, ... at the archive root).
# Runs on Linux, macOS and Windows (Git Bash).
set -euo pipefail

# Pin the TinyTeX base here (a tag from github.com/rstudio/tinytex-releases without the "v",
# e.g. 2026.12.04), or leave empty for the latest daily build. This fixes the installer and
# the TeX Live year; the packages themselves still come from TEXLIVE_REPO at today's versions.
TINYTEX_VERSION=${TINYTEX_VERSION:-}
# Where packages are installed from. "ctan" picks a mirror near you; if that one is slow,
# name a mirror: TEXLIVE_REPO=https://mirror.niser.ac.in/ctan/systems/texlive/tlnet bash build.sh
TEXLIVE_REPO=${TEXLIVE_REPO:-ctan}

# The package list lives in packages.txt (one name per line, # for comments).
PKGS=$(sed 's/#.*//' packages.txt | tr -d '\r')

case "$(uname -s)" in
  Linux)  os=linux; asset=TinyTeX-0-linux-x86_64.tar.xz; tlmgr=tlmgr
          if [ "$(uname -m)" = aarch64 ]; then asset=TinyTeX-0-linux-arm64.tar.xz; fi ;;
  Darwin) os=mac;   asset=TinyTeX-0-darwin.tar.xz;       tlmgr=tlmgr ;;
  *)      os=win;   asset=TinyTeX-0-windows.exe;         tlmgr=tlmgr.bat ;;
esac

root=$PWD
rm -rf build dist && mkdir -p build dist && cd build

tag=daily
if [ -n "$TINYTEX_VERSION" ]; then
  tag=v$TINYTEX_VERSION
  ext=${asset#TinyTeX-0-*.}              # tar.xz or exe
  url_name=${asset%.$ext}-$tag.$ext      # e.g. TinyTeX-0-windows-v2026.12.04.exe
else
  url_name=$asset
fi
curl -fsSL --retry 5 -o "$asset" \
  "https://github.com/rstudio/tinytex-releases/releases/download/$tag/$url_name"
if [ "$os" = win ]; then "./$asset" -y; else tar -xJf "$asset"; fi
rm "$asset"
[ -d .TinyTeX ] && mv .TinyTeX TinyTeX   # the Linux archive unpacks to a dot-folder
cd TinyTeX
bin=$(echo bin/*)                        # bin/x86_64-linux, bin/universal-darwin or bin/windows
export PATH="$PWD/$bin:$PATH"

$tlmgr option repository "$TEXLIVE_REPO"
$tlmgr install $PKGS
ls "$bin"/pdflatex* > /dev/null           # tlmgr.bat can exit 0 after a failed install

# Strip everything pdflatex does not read: docs, sources, the LuaTeX engine that
# latex-bin drags in, OpenType/AFM fonts (pdflatex uses the Type 1 files), and tlmgr itself.
rm -rf texmf-dist/doc texmf-dist/source \
       texmf-dist/fonts/opentype texmf-dist/fonts/afm texmf-dist/fonts/source \
       texmf-dist/tex/luatex texmf-dist/tex/lualatex \
       texmf-var/web2c/lua* texmf-var/luatex-cache
mktexlsr                                 # refresh ls-R after the deletions
rm -rf tlpkg texmf-dist/scripts          # after mktexlsr: on Linux/macOS it is one of those scripts
find "$bin" -maxdepth 1 \( -iname '*lua*' -o -iname 'tlmgr*' \) -exec rm -rf {} +

archive="$root/dist/osdag-latex-$os-$(uname -m).tar.xz"
tar -cJf "$archive" .

# Check: unpack the archive somewhere else and compile test.tex, a document shaped like
# an Osdag report. This proves the stripped tree works and still works after being moved.
cd "$root/build" && rm -rf TinyTeX && mkdir check && tar -xJf "$archive" -C check
cp "$root/test.tex" .
"check/$bin/pdflatex" -interaction=nonstopmode -halt-on-error test.tex
"check/$bin/pdflatex" -interaction=nonstopmode -halt-on-error test.tex   # second pass resolves LastPage
[ -s test.pdf ]

echo "OK: $(du -h "$archive" | cut -f1) $archive ($(du -sh check | cut -f1) unpacked)"
