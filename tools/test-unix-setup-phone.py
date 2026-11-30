#!/usr/bin/env python3
"""Verify root setup.sh is a local wrapper and never downloads upstream releases."""
from pathlib import Path
import subprocess
ROOT = Path(__file__).resolve().parents[1]
script = (ROOT / 'setup.sh').read_text(encoding='utf-8')
assert 'scripts/install.sh' in script, 'setup.sh must dispatch to the local installer'
assert 'raw.githubusercontent.com' not in script and 'curl ' not in script, 'setup.sh must not fetch upstream bootstrap code'
subprocess.run(['bash', '-n', str(ROOT / 'setup.sh')], check=True)
print('PASS: setup.sh safely invokes the local Smart-Phoenix installer')
