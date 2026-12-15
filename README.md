# osdag-latex-env

A small, self-contained LaTeX runtime for [Osdag](https://osdag.fossee.in)'s PDF design
reports, shipped as a conda package. It contains `pdflatex` and only the LaTeX packages
the reports use, so Osdag users do not need to install TeX themselves.

Supported platforms: `linux-64`, `linux-aarch64`, `osx-64`, `osx-arm64`, `win-64`.

## Using it

Install the `.conda` file for your platform from the
[Releases](../../releases) page, then locate `pdflatex` from Python:

```python
from osdag_latex_env import OsdagLatexEnv

env = OsdagLatexEnv()
if env.available:
    print(env.pdflatex)   # full path to the bundled pdflatex
```

With PyLaTeX:

```python
doc.generate_pdf("report", compiler=str(env.pdflatex), clean_tex=False)
```

| Attribute | What it is |
|---|---|
| `env.available` | `True` if a working `pdflatex` was found |
| `env.pdflatex` | Path to `pdflatex`; falls back to one on `PATH` if the bundle is missing |
| `env.bin_dir` | Folder with the bundled executables, or `None` if the bundle is missing |
| `env.tex_root` | Root of the bundled TeX tree (`<env>/share/osdag_latex_env`, under `Library/` on Windows) |

## What is in the bundle

- Engine: `pdflatex` only. No XeLaTeX, LuaLaTeX or Biber.
- Fonts: Latin Modern and Computer Modern.
- Packages: those listed in [`packages.txt`](packages.txt).

A document that needs anything else fails with `File '...' not found`.

## Adding a LaTeX package

1. Add its TeX Live name on a new line in [`packages.txt`](packages.txt).
2. Add a `\usepackage{...}` line for it to [`test.tex`](test.tex), so the build proves it loads.
3. Release a new version (below).

The TeX Live name is not always the `.sty` name (`tabularx.sty` is in `tools`). Look one up
with `tlmgr search --global --file "/tabularx.sty"` or on [ctan.org](https://ctan.org).

## Building locally

Needs `bash`, `curl`, `tar` with xz support, and (on Linux/macOS) `perl`. On Windows, run
it from Git Bash.

```sh
bash build.sh
```

This downloads TinyTeX-0, installs the packages, strips what `pdflatex` does not read,
writes `dist/osdag-latex-<os>-<arch>.tar.xz`, then unpacks that archive elsewhere and
compiles `test.tex` with it.

| Variable | Default | Purpose |
|---|---|---|
| `TINYTEX_VERSION` | empty (latest daily) | Pin the TinyTeX base, e.g. `2026.12.04` |
| `TEXLIVE_REPO` | `ctan` | Package mirror. If the automatic one is slow or stalls, name one, e.g. `https://mirror.niser.ac.in/ctan/systems/texlive/tlnet` |

To build the conda package afterwards (needs `conda-build` and `setuptools-scm`):

```sh
export SETUPTOOLS_SCM_PRETEND_VERSION=$(python -m setuptools_scm)
conda build conda-recipe
```

## Releasing

1. Update [`RELEASE_NOTES.md`](RELEASE_NOTES.md); it becomes the text of the GitHub Release.
2. Tag and push:

   ```sh
   git tag v1.2.0
   git push origin v1.2.0
   ```

The [workflow](.github/workflows/build.yml) then, on all five platforms, builds the bundle,
builds the conda package, and compiles `test.tex` with the installed package. If every
platform passes, it publishes a GitHub Release with the `.conda` files and, when the
`ANACONDA_TOKEN` repository secret is set, uploads them to the `test-osdag` channel on
anaconda.org.

The version comes from the tag (`v1.2.0` gives `1.2.0`); there is no version number to edit.
"Run workflow" in the Actions tab does a dry run without publishing.

## Licence

The Python module is LGPL-3.0-only. The bundled TeX Live components keep their own
licences; see `LICENSE.TL` and `LICENSE.CTAN` inside the bundle.
