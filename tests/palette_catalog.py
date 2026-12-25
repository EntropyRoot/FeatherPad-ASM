"""Compare the searchable catalog to the actual menus of a running editor."""

import ctypes as ct
from ctypes import wintypes as win
import re

from editor_smoke import api, send

get_menu = api("GetMenu", win.HMENU, win.HWND)
submenu = api("GetSubMenu", win.HMENU, win.HMENU, ct.c_int)
item_count = api("GetMenuItemCount", ct.c_int, win.HMENU)
command_id = api("GetMenuItemID", win.UINT, win.HMENU, ct.c_int)
item_text = api("GetMenuStringW", ct.c_int, win.HMENU, win.UINT, win.LPWSTR, ct.c_int, win.UINT)

MF_BYPOSITION = 0x0400
LB_GETTEXT, LB_GETTEXTLEN, LB_GETCOUNT, LB_GETITEMDATA = 0x0189, 0x018A, 0x018B, 0x0199
RECENT_FILE_IDS = range(1460, 1469)
OPEN_PALETTE = 1590


def menu_commands(menu):
    for pos in range(item_count(menu)):
        child = submenu(menu, pos)
        if child:
            yield from menu_commands(child)
            continue
        action = command_id(menu, pos)
        if not action or action == OPEN_PALETTE or action in RECENT_FILE_IDS:
            continue
        caption = ct.create_unicode_buffer(512)
        assert item_text(menu, pos, caption, len(caption), MF_BYPOSITION)
        yield action, re.sub(r" {2,}", "\t", caption.value, count=1)


def check_catalog(main_window, list_hwnd):
    expected = dict(menu_commands(get_menu(main_window)))
    actual = {}
    for index in range(send(list_hwnd, LB_GETCOUNT)):
        size = send(list_hwnd, LB_GETTEXTLEN, index)
        assert 0 < size < 512, (index, size)
        text = ct.create_unicode_buffer(size + 1)
        send(list_hwnd, LB_GETTEXT, index, ct.addressof(text))
        category, separator, caption = text.value.partition(": ")
        assert category and separator and caption, text.value
        action = send(list_hwnd, LB_GETITEMDATA, index)
        assert action not in actual, f"Duplicate command {action}"
        actual[action] = caption
    assert actual.keys() == expected.keys(), (expected.keys() - actual.keys(), actual.keys() - expected.keys())
    for action, caption in expected.items():
        assert actual[action] == caption, (action, actual[action], caption)
    return len(actual)
