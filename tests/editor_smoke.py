"""Exercise the native editors against temporary files and an isolated settings profile."""

import ctypes as ct
from ctypes import wintypes as win
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

user32 = ct.WinDLL("user32", use_last_error=True)
WindowCallback = ct.WINFUNCTYPE(win.BOOL, win.HWND, win.LPARAM)


def api(name, result, *arguments):
    function = getattr(user32, name)
    function.restype = result
    function.argtypes = arguments
    return function


enum_windows = api("EnumWindows", win.BOOL, WindowCallback, win.LPARAM)
window_pid = api("GetWindowThreadProcessId", win.DWORD, win.HWND, ct.POINTER(win.DWORD))
get_child = api("GetDlgItem", win.HWND, win.HWND, ct.c_int)
send_timeout = api("SendMessageTimeoutW", win.LPARAM, win.HWND, win.UINT, win.WPARAM,
                   win.LPARAM, win.UINT, win.UINT, ct.POINTER(ct.c_size_t))

WM_CLOSE, WM_SETTEXT, WM_GETTEXT, WM_COMMAND = 0x0010, 0x000C, 0x000D, 0x0111
EM_GETSEL, EM_SETSEL, EM_REPLACESEL = 0x00B0, 0x00B1, 0x00C2
EDIT_ID, ID_SAVE = 100, 1002
ID_NEW_TAB, ID_NEXT_TAB, ID_PREV_TAB = 1210, 1212, 1213
SEARCH_EDIT_ID, REPLACE_EDIT_ID = 102, 104
REPLACE_ONE_ID, REPLACE_ALL_ID = 105, 106
ID_READ_ONLY = 1437
ID_FIND_PREVIOUS = 1276


def send(hwnd, message, wparam=0, lparam=0):
    result = ct.c_size_t()
    if not send_timeout(hwnd, message, wparam, lparam, 2, 5000, ct.byref(result)):
        raise ct.WinError(ct.get_last_error())
    return result.value


def find_window(process):
    matches = []

    @WindowCallback
    def visit(hwnd, _):
        pid = win.DWORD()
        window_pid(hwnd, ct.byref(pid))
        if pid.value == process.pid and get_child(hwnd, EDIT_ID):
            matches.append(hwnd)
        return True

    deadline = time.monotonic() + 10
    while process.poll() is None and time.monotonic() < deadline:
        enum_windows(visit, 0)
        if matches:
            return matches[0]
        time.sleep(0.05)
    raise RuntimeError(f"Editor window missing (process status {process.poll()})")


def edit_text(editor):
    buffer = ct.create_unicode_buffer(256)
    send(editor, WM_GETTEXT, len(buffer), ct.addressof(buffer))
    return buffer.value


def wait_for_text(editor, expected):
    deadline = time.monotonic() + 5
    while time.monotonic() < deadline:
        if edit_text(editor) == expected:
            return
        time.sleep(0.05)
    raise RuntimeError("Editor did not open the test document")


def set_text(control, text):
    buffer = ct.create_unicode_buffer(text)
    send(control, WM_SETTEXT, 0, ct.addressof(buffer))


def check_find_and_replace(window, editor):
    set_text(editor, "one two ONE")
    set_text(get_child(window, SEARCH_EDIT_ID), "one")
    send(editor, EM_SETSEL, 0, 0)
    for offset in (8, 0):
        send(window, WM_COMMAND, ID_FIND_PREVIOUS)
        start, end = win.DWORD(), win.DWORD()
        send(editor, EM_GETSEL, ct.addressof(start), ct.addressof(end))
        assert (start.value, end.value) == (offset, offset + 3), "reverse find"
    set_text(get_child(window, REPLACE_EDIT_ID), "یکی 🙂")
    send(window, WM_COMMAND, ID_READ_ONLY)
    for action in (REPLACE_ONE_ID, REPLACE_ALL_ID):
        send(window, WM_COMMAND, action)
        assert edit_text(editor) == "one two ONE", "replace on a read-only tab"
    send(window, WM_COMMAND, ID_READ_ONLY)
    send(window, WM_COMMAND, REPLACE_ALL_ID)
    assert edit_text(editor) == "یکی 🙂 two یکی 🙂", "replace all"


def exercise(exe, folder):
    document = folder / "sample.txt"
    original, edited = "سلام", "یادداشت 😀"
    document.write_text(original, encoding="utf-8")
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 0
    with subprocess.Popen([exe, document], cwd=folder, startupinfo=startup,
                          env={**os.environ, "APPDATA": str(folder)}) as process:
        try:
            window = find_window(process)
            editor = get_child(window, EDIT_ID)
            wait_for_text(editor, original)
            send(editor, EM_SETSEL, 0, -1)
            replacement = ct.create_unicode_buffer(edited)
            send(editor, EM_REPLACESEL, 1, ct.addressof(replacement))

            # A real file at the editor's first temporary name must survive Save.
            sibling = folder / f"{document.name}.~fp-{process.pid:08X}.tmp"
            sibling.write_bytes(b"already exists")
            send(window, WM_COMMAND, ID_SAVE)
            assert document.read_bytes() == edited.encode(), "saving UTF-8"
            assert sibling.exists() and sibling.read_bytes() == b"already exists", "temp collision"

            if exe.stem != "BabyPad":
                send(window, WM_COMMAND, ID_NEW_TAB)
                assert edit_text(editor) == "", "new tab"
                send(window, WM_COMMAND, ID_PREV_TAB)
                assert edit_text(editor) == edited, "switching to saved tab"
                send(window, WM_COMMAND, ID_NEXT_TAB)
                assert edit_text(editor) == "", "switching back to new tab"
            if exe.stem in ("FamilyPad", "FamilyCodePad"):
                send(window, WM_COMMAND, ID_PREV_TAB)
                check_find_and_replace(window, editor)
                send(window, WM_COMMAND, ID_SAVE)
            send(window, WM_CLOSE)
            assert process.wait(timeout=5) == 0, "exit status"
        finally:
            if process.poll() is None:
                process.kill()


if __name__ == "__main__":
    binaries = Path(sys.argv[1]).resolve()
    for edition in ("BabyPad", "FatherPad", "GrandFatherPad", "FamilyPad", "FamilyCodePad"):
        with tempfile.TemporaryDirectory() as folder:
            exercise(binaries / (edition + ".exe"), Path(folder))
            print(f"{edition} passed", flush=True)
