# Contributing to FeatherPad ASM

Small native programs are unusually sensitive to changes that look harmless. A patch that saves a few bytes is useful only when it preserves correctness, ABI compliance and recoverability.

## Before opening a pull request

1. Build all five editions with `build.bat`.
2. Launch every executable on Windows x64.
3. For FatherPad, test creating, switching and closing tabs, including Persian or other non-ASCII text.
4. For GrandFatherPad, verify an RTF round trip containing bold text, text color and highlighting.
5. For FamilyPad, test find/replace, go-to-line, encoding and line-ending round trips, drag-and-drop, status updates, and external-change detection.
6. Confirm that failed allocations or file operations do not discard the previous valid document state.
7. Keep generated object, listing and debug files out of the commit.

## Assembly rules

- Follow the Microsoft x64 ABI: 16-byte call-site alignment, 32 bytes of shadow space, preserved nonvolatile registers and correct unwind declarations.
- Treat Win32 structures according to their SDK packing, not an assumed natural x64 layout.
- Allocate a replacement snapshot before releasing the current snapshot.
- Keep UI code re-entrancy-safe; Win32 calls such as `SetMenu` can synchronously deliver window messages.
- Prefer explicit ownership and failure paths over clever byte savings.
- Do not introduce the CRT, a framework, telemetry or network access without first discussing a fundamental change in project scope.

## Pull requests

Explain the user-visible behavior, binary-size change for each affected edition, and how the patch was tested. Focused patches are much easier to audit than broad mechanical rewrites.
