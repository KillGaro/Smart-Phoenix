#!/usr/bin/env python3
"""Writes the winget manifests for a release:  python packaging/winget/make-manifests.py 0.6.3 <sha256 of the win-x64 zip>

The publisher and repository are required environment variables (`SMARTPHOENIX_WINGET_PUBLISHER` and
`SMARTPHOENIX_REPOSITORY`) so this fork does not assume an account or publisher identity. Check generated manifests
with `winget validate --manifest <folder>` before submitting them to microsoft/winget-pkgs.
"""
import os
import sys
from pathlib import Path

if len(sys.argv) != 3:
    sys.exit(__doc__)
version, sha = sys.argv[1], sys.argv[2].upper()
publisher = os.environ.get('SMARTPHOENIX_WINGET_PUBLISHER', '').strip()
repo = os.environ.get('SMARTPHOENIX_REPOSITORY', '').strip()
if not publisher or not repo:
    sys.exit('Set SMARTPHOENIX_WINGET_PUBLISHER and SMARTPHOENIX_REPOSITORY before generating fork manifests; no publisher/repository is assumed.')
pkg = f'{publisher}.Smart-Phoenix'
out = Path(__file__).resolve().parent / 'manifests' / publisher[0].lower() / publisher / 'Smart-Phoenix' / version
out.mkdir(parents=True, exist_ok=True)
schema = '1.6.0'
header = '# yaml-language-server: $schema=https://aka.ms/winget-manifest.{kind}.' + schema + '.schema.json\n'

(out / f'{pkg}.yaml').write_text(header.format(kind='version') + f"""
PackageIdentifier: {pkg}
PackageVersion: {version}
DefaultLocale: en-US
ManifestType: version
ManifestVersion: {schema}
""".lstrip('\n'), encoding='utf-8')

(out / f'{pkg}.installer.yaml').write_text(header.format(kind='installer') + f"""
PackageIdentifier: {pkg}
PackageVersion: {version}
InstallerType: zip
NestedInstallerType: portable
NestedInstallerFiles:
- RelativeFilePath: SmartPhoenixAgent.exe
  PortableCommandAlias: smart-phoenix
Dependencies:
  PackageDependencies:
  - PackageIdentifier: Google.PlatformTools
Installers:
- Architecture: x64
  InstallerUrl: https://github.com/{repo}/releases/download/v{version}/SmartPhoenixAgent-{version}-win-x64.zip
  InstallerSha256: {sha}
ManifestType: installer
ManifestVersion: {schema}
""".lstrip('\n'), encoding='utf-8')

(out / f'{pkg}.locale.en-US.yaml').write_text(header.format(kind='defaultLocale') + f"""
PackageIdentifier: {pkg}
PackageVersion: {version}
PackageLocale: en-US
Publisher: {publisher}
PublisherUrl: https://github.com/{publisher}
PackageName: Smart-Phoenix
PackageUrl: https://github.com/{repo}
License: MIT
LicenseUrl: https://github.com/{repo}/blob/main/LICENSE
ReleaseNotesUrl: https://github.com/{repo}/releases/tag/v{version}
ShortDescription: Turn an old Android phone into a desk panel for your PC.
Description: |-
  Smart-Phoenix has two parts: an Android app that runs full screen on an old phone, and this agent, which lives in the
  tray and feeds it over USB or Wi-Fi: widgets for the PC, AI coding sessions and quotas, music, calendars,
  Home Assistant, OBS, Docker, webhooks and more. After installing, start Smart-Phoenix, plug the phone in and use
  Settings › General › Install the phone app.
Tags:
- android
- dashboard
- desk-panel
- stream-deck
- widgets
- claude-code
ManifestType: defaultLocale
ManifestVersion: {schema}
""".lstrip('\n'), encoding='utf-8')
print(f'winget manifests written to {out}')
