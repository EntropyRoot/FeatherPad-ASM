# Security policy

FeatherPad processes untrusted text and RTF files, so memory ownership, integer bounds, file replacement and callback ABI issues are considered security-sensitive.

## Reporting a vulnerability

Please use GitHub's **Private vulnerability reporting** feature for the repository rather than opening a public issue. Include:

- the affected edition;
- Windows version and architecture;
- a minimal input file or reproduction sequence;
- whether the issue reproduces in a source build;
- crash information, if available, with personal paths removed.

Avoid attaching documents containing private information. A report will be evaluated before details are made public.

## Scope

The project has no network client, updater, plug-in loader or background service. The primary security surface is local file parsing and saving. Prebuilt executables are not digitally signed; verify them against the `checksums.sha256` attached to the same GitHub Release, or build directly from the reviewed source.
