<!-- Edit this file before tagging: the workflow publishes it as the text of the GitHub Release. -->

## Slim, CI-built LaTeX runtime

The package no longer ships a full TinyTeX install copied into the repository for each
platform. Each release is now built in CI from TinyTeX-0 plus only the packages Osdag's
reports use.

### Highlights

- **Much smaller.** The Windows TeX bundle is about 22 MB compressed (62 MB unpacked),
  down from roughly 360 MB of files for Windows in the old repository. The other
  platforms are built the same way.
- **Five platforms.** `linux-64`, `linux-aarch64`, `osx-64`, `osx-arm64` and `win-64`.
- **Tested before publishing.** Every platform compiles a sample Osdag-style report with
  the installed package before anything is released.
- **Version from the tag.** The package version is taken from the git tag; there is no
  version number to edit by hand.

### What is included

- Engine: `pdflatex` only.
- Fonts: Latin Modern and Computer Modern (Type 1).
- Packages: `amsmath`, `graphicx`, `geometry`, `tabularx`, `longtable`, `multirow`,
  `xcolor`, `colortbl`, `fancyhdr`, `lastpage`, `needspace`, `caption`/`subcaption`,
  `tikz`, `pgfplots`, `tabu`, `ltablex`, and their dependencies. The full list is in
  `packages.txt`.

### Breaking changes

- **XeLaTeX, LuaLaTeX, BibTeX/Biber and `latexindent` are no longer bundled.** Reports
  must compile with `pdflatex`.
- **Packages and fonts outside the list above are gone** (for example `beamer`,
  `biblatex`, `koma-script`, `memoir`, `fontspec`, OpenType fonts). A document that needs
  one will fail with "File ... not found".
- **`longtabu` does not work** with the current LaTeX kernel. Use `longtable`, which is
  what Osdag's reports already use.
- **The executables folder is named per platform** (`bin/windows`, `bin/x86_64-linux`,
  `bin/universal-darwin`, ...). Use `OsdagLatexEnv().pdflatex` rather than a hard-coded
  path.

### Installing

The `.conda` files attached to this release are prefixed with their platform, for example
`win-64_osdag_latex_env-<version>-py312_0.conda`. Download the one for your platform and
Python version, remove the `win-64_` style prefix from the file name, and run
`conda install ./osdag_latex_env-<version>-py312_0.conda`.

### For maintainers

- Need another LaTeX package? Add its TeX Live name to `packages.txt` and a matching
  `\usepackage` line to `test.tex`, then push a new tag.
- `TINYTEX_VERSION` in `build.sh` pins the TinyTeX base; `TEXLIVE_REPO` selects the
  package mirror.
