#!/usr/bin/env python3
"""Conservative heuristic security scan for review leads; not a vulnerability scanner."""
from pathlib import Path
import re
ROOT=Path(__file__).resolve().parent.parent
SKIP={'.git','build','bin','obj','.gradle','node_modules','dist'}
TEXT={'.cs','.kt','.kts','.js','.html','.json','.xml','.ps1','.sh','.bat','.py','.yaml','.yml','.properties','.m','.swift'}
patterns=[
 (re.compile(r'(?i)(?:api[_-]?key|client[_-]?secret|password|passwd|token)\s*[:=]\s*["\'](?!\$|%|<|your|example|dummy|test|changeme|secret)[A-Za-z0-9_./+=-]{16,}["\']'), 'Possible hard-coded credential'),
 (re.compile(r'-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----'), 'Private-key text in source'),
 (re.compile(r'(?i)DangerousAcceptAnyServerCertificateValidator|RemoteCertificateValidationCallback\s*=\s*\([^)]*\)\s*=>\s*true'), 'TLS validation bypass candidate'),
 (re.compile(r'(?i)ProcessStartInfo\s*\([^)]*(?:cmd\.exe|powershell\.exe|/bin/sh|bash)'), 'Shell invocation candidate (inspect arguments/escaping)'),
]
findings=[]
for p in ROOT.rglob('*'):
 if not p.is_file() or any(part in SKIP for part in p.parts) or p.suffix.lower() not in TEXT: continue
 if '.Tests' in str(p) or '/tools/test-' in str(p) or p.name in {'demo.js','smart-phoenix-security-scan.py'}: continue
 try: lines=p.read_text('utf-8',errors='ignore').splitlines()
 except OSError: continue
 rel=p.relative_to(ROOT)
 for n,line in enumerate(lines,1):
  if any(x in line.lower() for x in ['placeholder','example secret','sample token','dummy password']): continue
  for pat,label in patterns:
   if pat.search(line): findings.append((rel,n,label,line.strip()[:160]))
print(f'Heuristic scan of source files in {ROOT}')
if not findings: print('No high-confidence pattern matches. This is not proof of security.')
else:
 for f in findings: print(f'{f[0]}:{f[1]} [{f[2]}] {f[3]}')
 print(f'\nReview candidates: {len(findings)}')
print('Manual review still required for API authorization, command execution, file handling, TLS, dependencies, and secrets.')
if findings: raise SystemExit(1)
