"""Unpack the TeX tree built by build.sh into <env>/share/osdag_latex_env."""
import glob
import os
import tarfile

prefix = os.environ["LIBRARY_PREFIX" if os.name == "nt" else "PREFIX"]
(archive,) = glob.glob("dist/osdag-latex-*.tar.xz")  # exactly one, or fail loudly
with tarfile.open(archive) as tar:
    tar.extractall(os.path.join(prefix, "share", "osdag_latex_env"))
