# osdag-latex-env

A small LaTeX runtime for [Osdag](https://osdag.fossee.in), packaged for conda. It gives
an application a working `pdflatex` for generating PDF reports, so its users do not have
to install TeX themselves.

Available for Linux (x86_64, ARM64), macOS (Intel, Apple Silicon) and Windows, on
Python 3.11 and 3.12.

## Install

```sh
conda install -c osdag osdag-latex-env
```

## Quick start

```python
from osdag_latex_env import OsdagLatexEnv

latex = OsdagLatexEnv()
if latex.available:
    print(latex.pdflatex)   # path to the bundled pdflatex
```

## Using it in your software

### 1. Declare the dependency

In an `environment.yml`:

```yaml
channels:
  - osdag
  - conda-forge
dependencies:
  - osdag-latex-env
```

In a conda recipe, add `osdag-latex-env` under `requirements: run:`.

### 2. Find pdflatex at runtime

Create `OsdagLatexEnv()` in the same conda environment the package is installed in; it
looks inside that environment. Check `available` before generating a report, so you can
show a clear message instead of a failed compile:

```python
from osdag_latex_env import OsdagLatexEnv

latex = OsdagLatexEnv()
if not latex.available:
    raise RuntimeError("LaTeX runtime not found. Install osdag_latex_env.")
```

| Attribute | Meaning |
|---|---|
| `available` | `True` if a working `pdflatex` was found |
| `pdflatex` | Path to `pdflatex`. Falls back to one on `PATH` if the bundle is missing |
| `bin_dir` | Folder of the bundled executables, or `None` if the bundle is missing |
| `tex_root` | Root folder of the bundled TeX files, or `None` |

You do not need to change `PATH` or set any `TEX*` environment variables; the bundled
`pdflatex` finds its own files.

### 3. Compile

With [PyLaTeX](https://jeltef.github.io/PyLaTeX/), pass the path as the compiler:

```python
doc.generate_pdf("report", compiler=str(latex.pdflatex), clean_tex=False)
```

For a `.tex` file you wrote yourself, call it directly. Run it twice if the document uses
cross-references or "page X of Y":

```python
import subprocess

cmd = [str(latex.pdflatex), "-interaction=nonstopmode", "-halt-on-error", "report.tex"]
for _ in range(2):
    subprocess.run(cmd, cwd="output_folder", check=True)
```

### What your documents can use

The runtime is deliberately minimal:

- **Engine:** `pdflatex` only. No XeLaTeX, LuaLaTeX, BibTeX or Biber.
- **Fonts:** Latin Modern (the PyLaTeX default) and Computer Modern.
- **Packages:** those listed in [`packages.txt`](packages.txt), which cover `amsmath`,
  `graphicx`, `geometry`, `tabularx`, `longtable`, `multirow`, `xcolor`, `colortbl`,
  `fancyhdr`, `lastpage`, `parskip` and `needspace`. TikZ and pgfplots are not included.

A document that loads anything else stops with `File '...' not found`. If your software
needs another package, open an issue or a pull request adding it to `packages.txt`.

## Licence

LGPL-3.0-only. The bundled TeX Live components keep their own licences.
