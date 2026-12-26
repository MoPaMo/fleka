"""Builds every content/chapters/ecNN.json from the authored chapter modules, and the grammar book.

Run: python3 tools/content/build.py
CI runs it too and fails if the committed JSON is out of date.
"""
import glob
import importlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from fleka import write  # noqa: E402
from grammar import write_grammar  # noqa: E402
from meanings import MEANINGS, USED  # noqa: E402

# In order: a word is glossed in the chapter that first uses it.
MODULES = sorted(os.path.basename(f)[:-3] for f in glob.glob(os.path.join(HERE, "ch[0-9][0-9].py")))
if __name__ == "__main__":
    write_grammar()
    write([importlib.import_module(name).CH for name in MODULES])
    assert not set(MEANINGS) - USED, f"meanings.py: no such sentence: {sorted(set(MEANINGS) - USED)}"
