"""Builds every content/chapters/ecNN.json from the authored chapter modules.

Run: python3 tools/content/build.py
CI runs it too and fails if the committed JSON is out of date.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import ec01_05  # noqa: E402  (order matters: words are glossed in the chapter that first uses them)
import ec06_09  # noqa: E402
import ec10_14  # noqa: E402
from fleka import write  # noqa: E402

write(ec01_05.CHAPTERS + ec06_09.CHAPTERS + ec10_14.CHAPTERS)
