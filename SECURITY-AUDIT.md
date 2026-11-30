# Smart-Phoenix security review (source review, 2026-11-30)

## Scope and limitations

This is a source-level review of the supplied fork. The heuristic scanner checks for selected credential/TLS bypass patterns and shell-invocation candidates. It is not a substitute for dependency analysis, dynamic testing, a threat model, or a professional penetration test. .NET tests and Android Gradle/lint could not be executed in this environment because .NET SDK was unavailable and Gradle could not download its distribution (network DNS unavailable).

## Architecture controls observed

- Kestrel listeners are loopback for local settings, separate TLS loopback for USB, and optional TLS Wi-Fi listener.
- `RequestGate` restricts USB/Wi-Fi phone routes and rejects browser-origin/host anomalies on the local settings listener; Wi-Fi requires a paired token and a path allow-list.
- TLS certificates are pinned by the Android app (USB certificate is handed over via ADB; Wi-Fi pairing provides fingerprint).
- Settings APIs are not in the Wi-Fi allow-list. The Wi-Fi listener has separate webhook authorization.
- Secrets are redacted from settings responses where implemented (Steam key, MQTT password), and update repository defaults are disabled/migrated away from upstream.
- Process launches generally use `ProcessStartInfo.ArgumentList` rather than shell-string argument concatenation. The command widget intentionally invokes a shell for user-configured commands.

## Review leads / residual risks

### Medium — local machine process can call loopback APIs

The local settings API is protected against browser cross-origin requests and host rebinding, but it does not authenticate arbitrary local non-browser processes. A malicious process running as the same user (or another local user able to access loopback) may attempt API calls. This is a common local-service boundary; do not treat the loopback listener as protection from local malware. Review local API endpoint exposure and consider an additional per-user local secret or OS access control if the threat model includes hostile local processes.

References: `Program.cs` local Kestrel listener; `RequestGate.cs` local-port branch.

### Medium — command widget executes configured shell commands

`CommandRunner` deliberately executes the configured command through PowerShell or a login shell. Commands are in local config and only run for an enabled command widget when requested by a visible phone panel. This is powerful by design; imported/modified configuration should be treated as executable content. Avoid sharing configs with commands unless reviewed.

Reference: `agent/SmartPhoenix.Agent/CommandRunner.cs`.

### Low/Medium — webhook token in query strings

Webhook authorization accepts a query token for senders that cannot set headers. Query tokens can be captured in URL logs, browser history, proxies, or monitoring. Prefer Bearer headers when possible, keep webhook tokens separate from the phone pairing token, and rotate tokens after exposure.

Reference: `Lan.cs` webhook authorization.

### Low — broad system integration permissions

The agent can control media, OBS, apps, automation, command widgets, notifications, Docker/Discord/Steam/Home Assistant integrations and other desktop actions. Keep the agent updated, disable unused integrations, and use a dedicated phone pairing rather than sharing tokens.

## Automated checks performed here

- JavaScript syntax: **passed**, 173 files.
- release metadata / UI localization checks: **passed**.
- Python installer/autostart/uninstall/WinGet tests: **passed**.
- heuristic source scanner: **passed**, no high-confidence pattern matches (heuristic only).
- bridge/stream checks: **blocked**, Kotlin compiler dependency not cached.
- Android Gradle test/lint: **blocked**, Gradle distribution download failed due network DNS.
- .NET unit tests and Windows installer: **not run**, .NET SDK/Windows + Inno Setup unavailable in this environment.

## Recommendations before public distribution

1. Run `TEST-ALL.bat` on Windows with .NET 10 SDK, Java 17+, Node.js, Android SDK and internet access to Gradle dependencies.
2. Run `BUILD-ALL.bat`; confirm APK debug/release outputs and installer EXE.
3. Review imported command-widget configurations as executable code.
4. Prefer webhook Authorization headers over query tokens.
5. Consider a local-process threat model for loopback APIs and implement additional local authentication if needed.
6. Ensure release APK is signed with a private release keystore; the build fallback debug signing is suitable for local testing only.
