"""Check native RichEdit paste using the disposable GitHub runner's clipboard."""

import ctypes
from ctypes import wintypes as w
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

from editor_smoke import EDIT_ID, EM_SETSEL, WM_COMMAND, api, edit_text, find_window, get_child, send, wait_for_text


PLAIN = "plain Ù…ØªÙ† ðŸ™‚"
RICH = b"{\\rtf1\\ansi\\b formatted}\0"
WM_PASTE = 0x0302
WM_UNDO = 0x0304
ID_PASTE_PLAIN = 1277


def supply_clipboard(owner):
    kernel = ctypes.WinDLL("kernel32", use_last_error=True)
    kernel.GlobalAlloc.argtypes = [w.UINT, ctypes.c_size_t]
    kernel.GlobalAlloc.restype = w.HGLOBAL
    kernel.GlobalLock.argtypes = [w.HGLOBAL]
    kernel.GlobalLock.restype = ctypes.c_void_p
    kernel.GlobalUnlock.argtypes = [w.HGLOBAL]
    kernel.GlobalFree.argtypes = [w.HGLOBAL]
    kernel.GlobalFree.restype = w.HGLOBAL
    put = api("SetClipboardData", w.HANDLE, w.UINT, w.HANDLE)
    rtf = api("RegisterClipboardFormatW", w.UINT, w.LPCWSTR)("Rich Text Format")
    if not rtf:
        raise ctypes.WinError()
    open_clipboard = api("OpenClipboard", w.BOOL, w.HWND)
    for _ in range(40):
        if open_clipboard(owner):
            break
        time.sleep(0.05)
    else:
        raise RuntimeError("Could not open the runner clipboard")
    try:
        if not api("EmptyClipboard", w.BOOL)():
            raise ctypes.WinError()
        for fmt, data in [(rtf, RICH), (13, (PLAIN + "\0").encode("utf-16-le"))]:
            handle = kernel.GlobalAlloc(2, len(data))  # GMEM_MOVEABLE
            if not handle:
                raise MemoryError("GlobalAlloc")
            try:
                pointer = kernel.GlobalLock(handle)
                if not pointer:
                    raise ctypes.WinError()
                ctypes.memmove(pointer, data, len(data))
                kernel.GlobalUnlock(handle)
                if not put(fmt, handle):
                    raise ctypes.WinError()
            except BaseException:
                kernel.GlobalFree(handle)
                raise
    finally:
        api("CloseClipboard", w.BOOL)()


def test_editor(exe, profile):
    # A message-only window in this process owns the explicitly supplied formats.
    create = api("CreateWindowExW", w.HWND, w.DWORD, w.LPCWSTR, w.LPCWSTR, w.DWORD,
                 ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_int,
                 w.HWND, w.HMENU, w.HINSTANCE, ctypes.c_void_p)
    owner = create(0, "STATIC", None, 0, 0, 0, 0, 0, -3, None, None, None)
    if not owner:
        raise ctypes.WinError()
    try:
        supply_clipboard(owner)
        path = profile / "paste.txt"
        path.write_text("original", encoding="utf-8")
        startup = subprocess.STARTUPINFO()
        startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
        with subprocess.Popen([exe, path], startupinfo=startup,
                              env={**os.environ, "APPDATA": str(profile)}) as process:
            try:
                window = find_window(process)
                editor = get_child(window, EDIT_ID)
                wait_for_text(editor, "original")
                send(editor, EM_SETSEL, 0, -1)
                send(editor, WM_PASTE)
                assert edit_text(editor) == "formatted", "ordinary rich paste"
                send(editor, WM_UNDO)
                assert edit_text(editor) == "original", "undo rich paste"
                send(editor, EM_SETSEL, 0, -1)
                send(window, WM_COMMAND, ID_PASTE_PLAIN)
                assert edit_text(editor) == PLAIN, "Unicode plain-text paste"
                send(editor, WM_UNDO)
                assert edit_text(editor) == "original", "undo plain-text paste"
            finally:
                process.terminate()
    finally:
        api("DestroyWindow", w.BOOL, w.HWND)(owner)


if __name__ == "__main__":
    if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("CLIPBOARD_TEST_RUNNER") != "github-hosted":
        sys.exit("This test writes to the clipboard and requires a GitHub-hosted runner.")
    with tempfile.TemporaryDirectory() as folder:
        test_editor(Path(sys.argv[1], "FamilyCodePad.exe").resolve(), Path(folder))
    print("Rich paste, Unicode plain-text paste, and undo passed.")
