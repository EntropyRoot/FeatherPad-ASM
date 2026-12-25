"""Exercise native palette controls with a disposable document and settings profile."""

import ctypes as ct
from ctypes import wintypes as w
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

from editor_smoke import (EDIT_ID, EM_SETSEL, WM_CLOSE, WM_COMMAND, WindowCallback,
                          api, edit_text, enum_windows, find_window, get_child,
                          send, set_text, wait_for_text, window_pid)
from palette_catalog import check_catalog


PALETTE = 1590
QUERY_ID, RESULTS_ID = 200, 201
KEYDOWN, CHAR = 0x0100, 0x0102
LB_SETCURSEL, LB_GETCURSEL, LB_GETTEXT = 0x0186, 0x0188, 0x0189
LB_GETCOUNT, LB_SETTOPINDEX, LB_GETITEMHEIGHT = 0x018B, 0x0197, 0x01A1
is_window = api("IsWindow", w.BOOL, w.HWND)
post = api("PostMessageW", w.BOOL, w.HWND, w.UINT, w.WPARAM, w.LPARAM)


def palette_controls(process, main):
    send(main, WM_COMMAND, PALETTE)
    matches = []

    @WindowCallback
    def visit(hwnd, _):
        pid = w.DWORD()
        window_pid(hwnd, ct.byref(pid))
        if pid.value == process.pid:
            query, results = get_child(hwnd, QUERY_ID), get_child(hwnd, RESULTS_ID)
            if query and results:
                matches.append((hwnd, query, results))
        return True

    enum_windows(visit, 0)
    if not matches:
        raise RuntimeError("Palette did not open")
    return matches[0]


def row_label(results, index):
    buffer = ct.create_unicode_buffer(512)
    send(results, LB_GETTEXT, index, ct.addressof(buffer))
    return buffer.value


def click_row(results, double=False):
    point = 6 | (max(1, send(results, LB_GETITEMHEIGHT, 0) // 2) << 16)
    send(results, 0x0201, 1, point)  # WM_LBUTTONDOWN
    send(results, 0x0202, 0, point)  # WM_LBUTTONUP
    if double:
        send(results, 0x0203, 1, point)  # WM_LBUTTONDBLCLK


class GuiThreadInfo(ct.Structure):
    _fields_ = [("cbSize", w.DWORD), ("flags", w.DWORD)] + [
        (name, w.HWND) for name in ("active", "focus", "capture", "menu", "move", "caret")
    ] + [("rect", w.RECT)]


def focused(control):
    state = GuiThreadInfo()
    state.cbSize = ct.sizeof(state)
    thread = window_pid(control, None)
    if not api("GetGUIThreadInfo", w.BOOL, w.DWORD, ct.POINTER(GuiThreadInfo))(thread, ct.byref(state)):
        raise ct.WinError(ct.get_last_error())
    return state.focus


def run_checks(process, main):
    editor = get_child(main, EDIT_ID)
    failures = []

    def check(name, body):
        popup, query, results = palette_controls(process, main)
        try:
            body(popup, query, results)
        except AssertionError as error:
            failures.append(f"{name}: {error}")
        finally:
            if is_window(popup):
                send(popup, WM_CLOSE)

    def catalog(_popup, _query, results):
        check_catalog(main, results)

    def terms(_popup, query, results):
        set_text(query, "   tAb   neW  ")
        assert send(results, LB_GETCOUNT) == 1, "missing reordered search terms"
        assert "new tab" in row_label(results, 0).lower()
        set_text(query, "Ctrl+Shift+Backspace")
        assert send(results, LB_GETCOUNT) == 1, "shortcut not searchable"

    def paging(_popup, query, results):
        send(results, KEYDOWN, 0x22)  # native Page Down defines the visible page size
        native = send(results, LB_GETCURSEL)
        assert native > 0
        send(results, LB_SETCURSEL, 0)
        send(results, LB_SETTOPINDEX, 0)
        send(query, KEYDOWN, 0x22)
        assert send(results, LB_GETCURSEL) == native, "query page step differs from native list"
        send(query, KEYDOWN, 0x21)
        assert send(results, LB_GETCURSEL) == 0, "Page Up did not return to the first row"

    def navigation(_popup, query, results):
        set_text(query, "line")
        send(query, EM_SETSEL, 4, 4)
        send(query, KEYDOWN, 9)
        assert focused(query) == results, "Tab did not focus the results"
        send(results, CHAR, ord("s"))
        assert focused(query) == query and edit_text(query) == "lines", "typing from the list"
        send(query, KEYDOWN, 9)
        send(results, CHAR, 8)
        assert focused(query) == query and edit_text(query) == "line", "Backspace from the list"
        send(query, KEYDOWN, 9)
        send(results, KEYDOWN, 9)
        assert focused(query) == query, "Tab did not return to the query"

    def cancel(popup, query, results):
        click_row(results)
        assert focused(query) == results
        send(results, KEYDOWN, 0x1B)
        assert not is_window(popup), "Escape from the clicked list left the popup open"

    def owner_shortcuts(popup, query, _results):
        # F5 in the search box must leave the document alone. After a click
        # in the document, the same F5 must reach the main accelerator table.
        text = edit_text(editor)
        assert post(query, KEYDOWN, 0x74, 1)
        assert post(query, CHAR, ord("x"), 1)
        wait_for_text(query, "x")
        assert edit_text(editor) == text
        send(editor, 0x0201, 1, 0x00060006)
        send(editor, 0x0202, 0, 0x00060006)
        assert post(editor, KEYDOWN, 0x74, 1)
        deadline = time.monotonic() + 1
        while edit_text(editor) == text and time.monotonic() < deadline:
            time.sleep(0.01)
        assert edit_text(editor) != text, "document F5 swallowed while the palette was open"
        assert is_window(popup), "clicking the owner closed its modeless palette"

    def enter(popup, query, results):
        set_text(query, "case")
        labels = [row_label(results, index) for index in range(send(results, LB_GETCOUNT))]
        upper = next((i for i, label in enumerate(labels) if "uppercase" in label.lower()), None)
        assert upper is not None, "uppercase command missing"
        click_row(results)
        send(results, LB_SETCURSEL, upper)
        send(results, KEYDOWN, 13)
        assert not is_window(popup), "Enter from the results left the popup open"
        wait_for_text(editor, "MIXED")

    def double_click(popup, query, results):
        set_text(query, "lowercase")
        assert send(results, LB_GETCOUNT) == 1
        click_row(results, double=True)
        assert not is_window(popup), "double-click did not execute"
        wait_for_text(editor, "mixed")

    def empty(popup, query, results):
        set_text(query, "zzzz-no-such-command")
        assert send(results, LB_GETCOUNT) == 0
        send(query, KEYDOWN, 13)
        assert is_window(popup) and edit_text(editor) == "mixed", "no-match Enter changed state"
        send(query, KEYDOWN, 0x1B)
        assert not is_window(popup)

    check("menu catalog", catalog)
    check("search", terms)
    check("paging", paging)
    check("navigation", navigation)
    check("Escape", cancel)
    check("editor shortcuts", owner_shortcuts)
    for name, body in (("Enter", enter), ("double-click", double_click)):
        set_text(editor, "mIxEd")
        send(editor, EM_SETSEL, 0, -1)
        check(name, body)
    check("no results", empty)
    if failures:
        raise AssertionError("; ".join(failures))


if __name__ == "__main__":
    bin_dir = Path(sys.argv[1]).resolve()
    editions = sys.argv[2:] or ["FamilyPad", "FamilyCodePad"]
    for edition in editions:
        with tempfile.TemporaryDirectory(prefix="pad-palette-") as folder:
            startup = subprocess.STARTUPINFO()
            startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
            with subprocess.Popen([bin_dir / (edition + ".exe")], startupinfo=startup, cwd=folder,
                                  env={**os.environ, "APPDATA": folder}) as process:
                try:
                    run_checks(process, find_window(process))
                    print(f"{edition}: catalog, search, paging, focus, list actions, and no results passed")
                finally:
                    if process.poll() is None:
                        process.kill()
