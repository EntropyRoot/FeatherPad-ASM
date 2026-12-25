; FeatherPad ASM -- compact native x64 text editor
; FamilyCodePad -- colorful native code editor in pure MASM x64.
;
; FamilyPad is the full-featured edition. On top of GrandFatherPad it adds
; find/replace (match case, whole word, replace all), go-to-line, a themed
; status bar, encoding round-trip (UTF-8/UTF-8 BOM/UTF-16 LE/BE/ANSI), line
; ending round-trip (CRLF/LF/CR), drag-and-drop, external-change detection,
; redo, word wrap, always-on-top and date/time insertion. It also repairs two
; RichEdit integration gaps of the sibling editions: EN_CHANGE requires an
; explicit EM_SETEVENTMASK, and dark mode must recolor the default character
; format because RichEdit ignores WM_CTLCOLOREDIT.

option casemap:none

; Edition is fixed inside this source; no command-line feature define is needed.
FAMILYCODEPAD EQU 1
FAMILYPAD EQU 1

IFDEF FAMILYPAD
GRANDFATHERPAD EQU 1
ENDIF

IFDEF GRANDFATHERPAD
FATHERPAD EQU 1
SEARCHPAD EQU 1
ENDIF
IFDEF FATHERPAD
IFNDEF SEARCHPAD
SEARCHPAD EQU 1
ENDIF
ENDIF
IFNDEF FATHERPAD
BABYPAD EQU 1
ENDIF

; -----------------------------------------------------------------------------
; Win32 imports (kept explicit so the PE imports only what it actually uses)
; -----------------------------------------------------------------------------

EXTERN GetModuleHandleW:PROC
EXTERN GetCommandLineW:PROC
EXTERN GetProcessHeap:PROC
EXTERN GetCurrentProcessId:PROC
EXTERN HeapAlloc:PROC
EXTERN HeapFree:PROC
EXTERN GlobalAlloc:PROC
EXTERN GlobalLock:PROC
EXTERN GlobalUnlock:PROC
EXTERN GlobalFree:PROC
IFDEF GRANDFATHERPAD
EXTERN HeapReAlloc:PROC
ENDIF
EXTERN LoadLibraryW:PROC
EXTERN GetProcAddress:PROC
EXTERN FreeLibrary:PROC
EXTERN ExitProcess:PROC
EXTERN lstrcpyW:PROC
EXTERN lstrcatW:PROC
EXTERN MultiByteToWideChar:PROC
EXTERN WideCharToMultiByte:PROC
EXTERN FindStringOrdinal:PROC
EXTERN CompareStringOrdinal:PROC
EXTERN CreateFileW:PROC
EXTERN GetFileSizeEx:PROC
EXTERN ReadFile:PROC
EXTERN WriteFile:PROC
EXTERN FlushFileBuffers:PROC
EXTERN CloseHandle:PROC
EXTERN DeleteFileW:PROC
EXTERN MoveFileExW:PROC
EXTERN MulDiv:PROC

EXTERN RegisterClassExW:PROC
EXTERN CreateWindowExW:PROC
EXTERN DefWindowProcW:PROC
EXTERN DestroyWindow:PROC
EXTERN ShowWindow:PROC
EXTERN UpdateWindow:PROC
EXTERN GetClientRect:PROC
EXTERN MoveWindow:PROC
EXTERN SetFocus:PROC
EXTERN SetWindowTextW:PROC
EXTERN GetWindowTextW:PROC
EXTERN GetWindowTextLengthW:PROC
EXTERN CharUpperBuffW:PROC
EXTERN CharLowerBuffW:PROC
EXTERN SendMessageW:PROC
EXTERN PostQuitMessage:PROC
EXTERN GetMessageW:PROC
EXTERN TranslateMessage:PROC
EXTERN DispatchMessageW:PROC
EXTERN LoadCursorW:PROC
EXTERN LoadIconW:PROC
IFDEF GRANDFATHERPAD
EXTERN CreateIcon:PROC
EXTERN DestroyIcon:PROC
ENDIF
EXTERN SetProcessDPIAware:PROC
EXTERN MessageBoxW:PROC
EXTERN InvalidateRect:PROC
EXTERN OpenClipboard:PROC
EXTERN EmptyClipboard:PROC
EXTERN SetClipboardData:PROC
EXTERN CloseClipboard:PROC
EXTERN GetDC:PROC
EXTERN ReleaseDC:PROC
EXTERN CreateMenu:PROC
EXTERN CreatePopupMenu:PROC
EXTERN AppendMenuW:PROC
EXTERN AppendMenuA:PROC
EXTERN SetMenu:PROC
EXTERN DrawMenuBar:PROC
EXTERN CheckMenuItem:PROC
EXTERN CheckMenuRadioItem:PROC
EXTERN CreateAcceleratorTableW:PROC
EXTERN DestroyAcceleratorTable:PROC
EXTERN TranslateAcceleratorW:PROC
EXTERN GetSysColor:PROC
EXTERN GetSysColorBrush:PROC
EXTERN wsprintfW:PROC

EXTERN CreateFontW:PROC
EXTERN CreateSolidBrush:PROC
EXTERN DeleteObject:PROC
EXTERN SetTextColor:PROC
EXTERN SetBkColor:PROC
EXTERN GetDeviceCaps:PROC

EXTERN GetOpenFileNameW:PROC
EXTERN GetSaveFileNameW:PROC
IFDEF GRANDFATHERPAD
EXTERN ChooseColorW:PROC
ENDIF

IFDEF FATHERPAD
EXTERN InitCommonControls:PROC
ENDIF

IFDEF FAMILYPAD
EXTERN GetFileAttributesExW:PROC
EXTERN GetLocalTime:PROC
EXTERN GetWindowRect:PROC
EXTERN SetWindowPos:PROC
EXTERN MessageBeep:PROC
EXTERN DrawTextW:PROC
EXTERN FillRect:PROC
EXTERN SetBkMode:PROC
EXTERN DragAcceptFiles:PROC
EXTERN DragQueryFileW:PROC
EXTERN DragFinish:PROC
EXTERN GetCursorPos:PROC
EXTERN ScreenToClient:PROC
ENDIF
IFDEF FAMILYCODEPAD
EXTERN ShellExecuteW:PROC
EXTERN SetTimer:PROC
EXTERN KillTimer:PROC
EXTERN GetEnvironmentVariableW:PROC
EXTERN GetPrivateProfileStringW:PROC
EXTERN GetPrivateProfileIntW:PROC
EXTERN WritePrivateProfileStringW:PROC
EXTERN TrackPopupMenu:PROC
EXTERN DestroyMenu:PROC
EXTERN DeleteMenu:PROC
EXTERN GetMenuItemCount:PROC
EXTERN GetMenuStringW:PROC
EXTERN GetWindowLongPtrW:PROC
EXTERN SetWindowLongPtrW:PROC
EXTERN MonitorFromWindow:PROC
EXTERN GetMonitorInfoW:PROC
EXTERN BeginPaint:PROC
EXTERN EndPaint:PROC
EXTERN SelectObject:PROC
EXTERN GetKeyState:PROC
EXTERN FindFirstFileW:PROC
EXTERN FindNextFileW:PROC
EXTERN FindClose:PROC
EXTERN lstrlenW:PROC
EXTERN PrintDlgW:PROC
EXTERN StartDocW:PROC
EXTERN StartPage:PROC
EXTERN EndPage:PROC
EXTERN EndDoc:PROC
EXTERN DeleteDC:PROC
EXTERN GetStockObject:PROC
EXTERN DrawFocusRect:PROC
EXTERN SystemParametersInfoW:PROC
EXTERN CreateFontIndirectW:PROC
EXTERN RoundRect:PROC
EXTERN ClientToScreen:PROC
EXTERN QueryPerformanceCounter:PROC
EXTERN GetSystemTimeAsFileTime:PROC
EXTERN CopyFileW:PROC
EXTERN SHFileOperationW:PROC
EXTERN GetModuleFileNameW:PROC
EXTERN AddClipboardFormatListener:PROC
EXTERN RemoveClipboardFormatListener:PROC
EXTERN GetClipboardData:PROC
EXTERN EnumChildWindows:PROC
EXTERN CallWindowProcW:PROC
EXTERN GetDlgItem:PROC
EXTERN PostMessageW:PROC
ENDIF

; -----------------------------------------------------------------------------
; Constants
; -----------------------------------------------------------------------------

NULL                    EQU 0
TRUE                    EQU 1
FALSE                   EQU 0

WM_CREATE               EQU 0001h
WM_DESTROY              EQU 0002h
WM_SIZE                 EQU 0005h
WM_SETFOCUS             EQU 0007h
WM_CLOSE                EQU 0010h
WM_ERASEBKGND           EQU 0014h
WM_SETFONT              EQU 0030h
WM_COMMAND              EQU 0111h
WM_NOTIFY               EQU 004Eh
WM_CTLCOLOREDIT         EQU 0133h
WM_CUT                  EQU 0300h
WM_COPY                 EQU 0301h
WM_PASTE                EQU 0302h
WM_CLEAR                EQU 0303h
WM_UNDO                 EQU 0304h
EM_SETSEL               EQU 00B1h
EM_SETLIMITTEXT         EQU 00C5h
EN_CHANGE               EQU 0300h

WS_OVERLAPPEDWINDOW     EQU 00CF0000h
WS_CLIPCHILDREN         EQU 02000000h
WS_CHILD                EQU 40000000h
WS_VISIBLE              EQU 10000000h
WS_HSCROLL              EQU 00100000h
WS_VSCROLL              EQU 00200000h
WS_CLIPSIBLINGS         EQU 04000000h
WS_EX_CLIENTEDGE        EQU 00000200h
ES_MULTILINE            EQU 00000004h
ES_AUTOVSCROLL          EQU 00000040h
ES_AUTOHSCROLL          EQU 00000080h
ES_NOHIDESEL            EQU 00000100h

CS_VREDRAW              EQU 0001h
CS_HREDRAW              EQU 0002h
COLOR_WINDOW            EQU 5
COLOR_WINDOWTEXT        EQU 8
COLOR_BTNFACE           EQU 15
IDC_IBEAM               EQU 32513
IDI_APPLICATION         EQU 32512
CW_USEDEFAULT           EQU 80000000h
SW_SHOWNORMAL           EQU 1

MF_BYCOMMAND            EQU 0000h
MF_STRING               EQU 0000h
MF_CHECKED              EQU 0008h
MF_UNCHECKED            EQU 0000h
MF_POPUP                EQU 0010h
MF_SEPARATOR            EQU 0800h

MB_OK                   EQU 0000h
MB_ICONERROR            EQU 0010h
MB_ICONWARNING          EQU 0030h
MB_ICONINFORMATION      EQU 0040h
MB_YESNOCANCEL          EQU 0003h
IDYES                   EQU 6
IDNO                    EQU 7
IDCANCEL                EQU 2

GENERIC_READ            EQU 80000000h
GENERIC_WRITE           EQU 40000000h
FILE_SHARE_READ         EQU 00000001h
OPEN_EXISTING           EQU 3
FILE_ATTRIBUTE_NORMAL   EQU 00000080h
FILE_ATTRIBUTE_TEMPORARY EQU 00000100h
FILE_FLAG_SEQUENTIAL_SCAN EQU 08000000h
INVALID_HANDLE_VALUE    EQU -1
MOVEFILE_REPLACE_EXISTING EQU 1
MOVEFILE_WRITE_THROUGH  EQU 8

CP_ACP                  EQU 0
CP_UTF8                 EQU 65001
MB_ERR_INVALID_CHARS    EQU 8

OFN_OVERWRITEPROMPT     EQU 00000002h
OFN_NOCHANGEDIR         EQU 00000008h
OFN_PATHMUSTEXIST       EQU 00000800h
OFN_FILEMUSTEXIST       EQU 00001000h
OFN_EXPLORER            EQU 00080000h

LOGPIXELSY              EQU 90
FW_NORMAL               EQU 400
DEFAULT_CHARSET         EQU 1
CLEARTYPE_QUALITY       EQU 5

DARK_BACKGROUND         EQU 00202020h
DARK_FOREGROUND         EQU 00E8E8E8h
DWMWA_USE_IMMERSIVE_DARK_MODE EQU 20

EDIT_ID                 EQU 100
ID_NEW                  EQU 1000
ID_OPEN                 EQU 1001
ID_SAVE                 EQU 1002
ID_SAVE_AS              EQU 1003
ID_EXIT                 EQU 1004
ID_UNDO                 EQU 1010
ID_CUT                  EQU 1011
ID_COPY                 EQU 1012
ID_PASTE                EQU 1013
ID_DELETE               EQU 1014
ID_SELECT_ALL           EQU 1015
ID_FONT_FIRST           EQU 1100
ID_FONT_12              EQU 1100
ID_FONT_14              EQU 1101
ID_FONT_16              EQU 1102
ID_FONT_18              EQU 1103
ID_FONT_20              EQU 1104
ID_FONT_24              EQU 1105
ID_FONT_LAST            EQU 1105
ID_FONT_INC             EQU 1110
ID_FONT_DEC             EQU 1111
ID_FONT_RESET           EQU 1112
ID_DARK                 EQU 1200
ID_NEW_TAB              EQU 1210
ID_CLOSE_TAB            EQU 1211
ID_NEXT_TAB             EQU 1212
ID_PREV_TAB             EQU 1213
ID_FIND                 EQU 1220
ID_FIND_NEXT            EQU 1221
ID_BOLD                 EQU 1230
ID_TEXT_COLOR           EQU 1231
ID_HIGHLIGHT_COLOR      EQU 1232

IFDEF FATHERPAD
TAB_ID                  EQU 101
MAX_TABS                EQU 32
TCM_FIRST               EQU 1300h
TCM_GETITEMCOUNT        EQU TCM_FIRST+4
TCM_DELETEITEM          EQU TCM_FIRST+8
TCM_GETITEMRECT         EQU TCM_FIRST+10
TCM_GETCURSEL           EQU TCM_FIRST+11
TCM_SETCURSEL           EQU TCM_FIRST+12
TCM_SETITEMSIZE         EQU TCM_FIRST+41
TCM_GETITEMW            EQU TCM_FIRST+60
TCM_SETITEMW            EQU TCM_FIRST+61
TCM_INSERTITEMW         EQU TCM_FIRST+62
TCIF_TEXT               EQU 1
TCN_SELCHANGE           EQU -551
NM_CLICK                EQU -2
TCS_FIXEDWIDTH          EQU 0400h
TCS_OWNERDRAWFIXED      EQU 2000h
ODS_SELECTED            EQU 0001h
ENDIF
IFDEF GRANDFATHERPAD
EM_GETCHARFORMAT        EQU 043Ah
EM_SETBKGNDCOLOR        EQU 0443h
EM_SETCHARFORMAT        EQU 0444h
EM_STREAMIN             EQU 0449h
EM_STREAMOUT            EQU 044Ah
SCF_SELECTION           EQU 1
SF_RTF                  EQU 2
CFM_BOLD                EQU 00000001h
CFE_BOLD                EQU 00000001h
CFM_BACKCOLOR           EQU 04000000h
CFM_COLOR               EQU 40000000h
CC_RGBINIT              EQU 00000001h
CC_FULLOPEN             EQU 00000002h
CC_SOLIDCOLOR           EQU 00000080h
ENDIF
IFDEF SEARCHPAD
SEARCH_EDIT_ID          EQU 102
SEARCH_BUTTON_ID        EQU 103
FIND_FROMSTART          EQU 00400000h
EM_GETSEL               EQU 00B0h
EM_SCROLLCARET           EQU 00B7h
SW_HIDE                 EQU 0
SW_SHOW                 EQU 5
ENDIF
IFDEF FAMILYPAD
REPLACE_EDIT_ID         EQU 104
REPLACE_BUTTON_ID       EQU 105
REPLACE_ALL_ID          EQU 106
GOTO_EDIT_ID            EQU 107
GOTO_BUTTON_ID          EQU 108
CASE_BUTTON_ID          EQU 109
WORD_BUTTON_ID          EQU 110
STATUS_ID               EQU 111
TAB_PLUS_ID             EQU 112

ID_REPLACE              EQU 1240
ID_GOTO                 EQU 1241
ID_REDO                 EQU 1242
ID_DATETIME             EQU 1243
ID_HIDE_BARS            EQU 1244
ID_SAVE_ALL             EQU 1245
ID_RELOAD               EQU 1246
ID_CLOSE_ALL            EQU 1247
ID_TOPMOST              EQU 1250
ID_WRAP                 EQU 1251
ID_AUTO_INDENT          EQU 1252
ID_SELECT_LINE          EQU 1260
ID_DUP_LINE             EQU 1261
ID_DELETE_LINE          EQU 1262
ID_UPPER                EQU 1263
ID_LOWER                EQU 1264
ID_INDENT               EQU 1265
ID_UNINDENT             EQU 1266
ID_TRIM                 EQU 1267
ID_STATS                EQU 1268
ID_COMMENT              EQU 1269
ID_MOVE_LINE_UP         EQU 1270
ID_MOVE_LINE_DOWN       EQU 1271
ID_JOIN_LINES           EQU 1272
ID_MATCH_BRACE          EQU 1273
ID_DELETE_LINE_START    EQU 1274
ID_DELETE_LINE_END      EQU 1275
ID_FIND_PREV            EQU 1276
ID_PASTE_PLAIN          EQU 1277
ID_ENC_FIRST            EQU 1300
ID_ENC_LAST             EQU 1304
ID_EOL_FIRST            EQU 1310
ID_EOL_LAST             EQU 1312

IFDEF FAMILYCODEPAD
CODE_RUN_BUTTON_ID      EQU 113
CODE_LANG_BUTTON_ID     EQU 114
CODE_COMMANDS_BUTTON_ID   EQU 115
CODE_TERMINAL_BUTTON_ID EQU 116
ID_CODE_RUN             EQU 1400
ID_COMPILER_DEFAULT     EQU 1484
ID_COMPILER_GNU         EQU 1485
ID_COMPILER_MSVC        EQU 1486
ID_CODE_TERMINAL        EQU 1401
ID_CODE_REFRESH         EQU 1402
ID_SNIPPET_MAIN         EQU 1403
ID_SNIPPET_CLASS        EQU 1404
ID_SNIPPET_TRY          EQU 1405
ID_LANG_FIRST           EQU 1410
ID_LANG_LAST            EQU 1425
ID_DUP_TAB              EQU 1430
ID_CLOSE_OTHERS         EQU 1431
ID_CLOSE_RIGHT          EQU 1432
ID_CLOSE_LEFT           EQU 1433
ID_COPY_PATH            EQU 1434
ID_OPEN_FOLDER          EQU 1435
ID_OPEN_DEFAULT         EQU 1436
ID_READ_ONLY            EQU 1437
ID_REMOVE_BLANK         EQU 1438
ID_TABS_TO_SPACES       EQU 1439
ID_SORT_ASC             EQU 1440
ID_SORT_DESC            EQU 1441
ID_REMOVE_DUPLICATES    EQU 1442
ID_SPACES_TO_TABS       EQU 1443
ID_SELECT_NEXT_OCC      EQU 1444
ID_SELECT_PREV_OCC      EQU 1445
ID_COUNT_OCCURRENCES    EQU 1446
ID_REOPEN_CLOSED        EQU 1447
ID_COPY_FILENAME        EQU 1448
ID_COPY_DIRECTORY       EQU 1449
ID_REVERSE_LINES        EQU 1450
ID_GUTTER               EQU 1451
ID_FULLSCREEN           EQU 1452
ID_BOOKMARK_TOGGLE      EQU 1453
ID_BOOKMARK_NEXT        EQU 1454
ID_BOOKMARK_PREV        EQU 1455
ID_BOOKMARK_CLEAR       EQU 1456
ID_RECENT_CLEAR         EQU 1458
ID_RECENT_FIRST         EQU 1460
ID_RECENT_LAST          EQU 1468
ID_SCROLL_UP            EQU 1470
ID_SCROLL_DOWN          EQU 1471
ID_INSERT_LINE_BELOW    EQU 1472
ID_INSERT_LINE_ABOVE    EQU 1473
ID_HIGHLIGHT_OCC        EQU 1474
ID_CLEAR_HIGHLIGHT      EQU 1475
ID_TRIM_ON_SAVE         EQU 1476
ID_SESSION              EQU 1477
ID_FIND_IN_FILES        EQU 1480
ID_OPEN_RESULT          EQU 1481
ID_PRINT                EQU 1482
ID_COMPLETE_WORD        EQU 1483
ID_COMPLETE_FIRST       EQU 1490
ID_COMPLETE_LAST        EQU 1504
LANG_TEXT               EQU 0
LANG_PYTHON             EQU 1
LANG_CPP                EQU 2
LANG_JS                 EQU 3
LANG_JSON               EQU 4
LANG_MASM               EQU 5
LANG_WEB                EQU 6
LANG_CSHARP             EQU 7
LANG_JAVA               EQU 8
LANG_GO                 EQU 9
LANG_RUST               EQU 10
LANG_SQL                EQU 11
LANG_MARKDOWN           EQU 12
LANG_BATCH              EQU 13
LANG_POWERSHELL         EQU 14
LANG_LUA                EQU 15
LANG_MAX                EQU 15
LTF_WEB_TAGS            EQU 1
LTF_MARKDOWN            EQU 2
SYNTAX_TEXT             EQU 0
SYNTAX_KEYWORD          EQU 1
SYNTAX_STRING           EQU 2
SYNTAX_COMMENT          EQU 3
SYNTAX_NUMBER           EQU 4
SYNTAX_TAG              EQU 5
SYNTAX_TIMER_ID         EQU 77
GUTTER_TIMER_ID         EQU 78
GUTTER_ID               EQU 117
MAX_RECENT              EQU 9
MAX_BOOKMARKS           EQU 16
EM_GETFIRSTVISIBLELINE  EQU 00CEh
EM_POSFROMCHAR          EQU 00D6h
NM_RCLICK               EQU -5
TPM_RIGHTBUTTON         EQU 0002h
GWL_STYLE               EQU -16
WS_CAPTION              EQU 00C00000h
WS_THICKFRAME           EQU 00040000h
MONITOR_DEFAULTTONEAREST EQU 2
SWP_FRAMECHANGED        EQU 0020h
SWP_NOZORDER            EQU 0004h
MF_BYPOSITION           EQU 0400h
MF_GRAYED               EQU 0001h
IDC_ARROW               EQU 32512
DT_GUTTER_FLAGS         EQU 0822h   ; RIGHT or SINGLELINE or NOPREFIX
GUTTER_DARK_TEXT        EQU 00858585h
GUTTER_LIGHT_TEXT       EQU 00909090h
WM_PAINT                EQU 000Fh
WM_LBUTTONDOWN          EQU 0201h
WM_LBUTTONDBLCLK        EQU 0203h
WM_MBUTTONDOWN          EQU 0207h
EM_LINESCROLL           EQU 00B6h
EM_CHARFROMPOS          EQU 00D7h
CFM_BACKCOLOR           EQU 04000000h
CFE_AUTOBACKCOLOR       EQU 04000000h
VK_CONTROL              EQU 11h
DT_TAB_DIRTY_FLAGS      EQU 0824h   ; LEFT or SINGLELINE or VCENTER or NOPREFIX
TAB_DIRTY_COLOR         EQU 000980E6h
HIGHLIGHT_BACK_DARK     EQU 00784818h
HIGHLIGHT_BACK_LIGHT    EQU 0080FFFFh
FILE_ATTRIBUTE_DIRECTORY EQU 10h
PD_RETURNDC             EQU 0100h
PD_NOSELECTION          EQU 0004h
PD_NOPAGENUMS           EQU 0008h
PD_USEDEVMODECOPIES     EQU 40000h
HORZRES                 EQU 8
VERTRES                 EQU 10
LOGPIXELSX              EQU 88
NULL_PEN                EQU 8
TPM_RETURNCMD           EQU 0100h
EM_FORMATRANGE          EQU 0439h
MAX_COMPLETIONS         EQU 15
FIF_MAX_HITS            EQU 400
FIF_MAX_DEPTH           EQU 8
GUTTER_BORDER_LIGHT     EQU 00C0C0C0h
COLOR_BTNSHADOW         EQU 16
CODEBAR_HEIGHT          EQU 38

MAX_SYNTAX_CHARS        EQU 100000

; --- FamilyCodePad expansion wave: text tools, inserts, extra line surgery ---
ID_TITLE_CASE           EQU 1530
ID_INVERT_CASE          EQU 1531
ID_SENTENCE_CASE        EQU 1532
ID_INSERT_GUID          EQU 1540
ID_INSERT_FILE_PATH     EQU 1541
ID_INSERT_UNIX_TIME     EQU 1542
ID_CONDENSE_BLANK       EQU 1545
ID_COPY_LINE_UP         EQU 1546
ID_COPY_LINE_DOWN       EQU 1547
ID_SHUFFLE_LINES        EQU 1548
ID_SORT_CS_ASC          EQU 1549
ID_SORT_CS_DESC         EQU 1550
ID_SORT_NUMERIC         EQU 1551
ID_THEME_FIRST          EQU 1520
ID_THEME_LAST           EQU 1525
THEME_COUNT             EQU 6
ID_HASH_SHA256          EQU 1560
ID_HASH_MD5             EQU 1561
ID_HASH_CRC32           EQU 1562
ID_B64_ENC              EQU 1565
ID_B64_DEC              EQU 1566
ID_URL_ENC              EQU 1567
ID_URL_DEC              EQU 1568
ID_HTML_ENC             EQU 1569
HEAP_ZERO_MEMORY        EQU 8
; --- Expansion wave 5: file conveniences -----------------------------------
ID_RENAME               EQU 1580
ID_RECYCLE              EQU 1581
ID_EXPORT_RTF           EQU 1582
ID_NEW_WINDOW           EQU 1583
ID_BACKUP_ON_SAVE       EQU 1584
ID_AUTO_SAVE            EQU 1585
AUTOSAVE_TIMER_ID       EQU 79
FO_DELETE               EQU 3
FOF_SILENT              EQU 0004h
FOF_NOCONFIRMATION      EQU 0010h
FOF_ALLOWUNDO           EQU 0040h
FOF_NOERRORUI           EQU 0400h
; --- Expansion wave 6: command palette --------------------------------------
ID_COMMAND_PALETTE      EQU 1590
PALETTE_EDIT_ID         EQU 200
PALETTE_LIST_ID         EQU 201
WS_POPUP                EQU 80000000h
WS_BORDER               EQU 00800000h
LB_ADDSTRING            EQU 0180h
LB_RESETCONTENT         EQU 0184h
LB_DELETESTRING         EQU 0182h
LB_SETITEMDATA          EQU 019Ah
LB_SETCURSEL            EQU 0186h
LB_GETCURSEL            EQU 0188h
LB_GETITEMDATA          EQU 0199h
LB_GETCOUNT             EQU 018Bh
LBS_NOTIFY              EQU 0001h
LBS_HASSTRINGS          EQU 0040h
LBN_DBLCLK              EQU 2
GWLP_WNDPROC            EQU -4
VK_ESCAPE               EQU 1Bh
VK_UP                   EQU 26h
VK_DOWN                 EQU 28h
VK_PRIOR                EQU 21h
VK_NEXT                 EQU 22h
WS_EX_TOOLWINDOW        EQU 00000080h
WM_CTLCOLORLISTBOX      EQU 0134h
; --- Expansion wave 7: clipboard ring ---------------------------------------
ID_CLIP_RING            EQU 1591
ID_CLIP_FIRST           EQU 1600
ID_CLIP_LAST            EQU 1609
CLIP_RING_MAX           EQU 10
CLIP_MAX_CHARS          EQU 2048
CLIP_PREVIEW_CHARS      EQU 47
WM_CLIPBOARDUPDATE      EQU 031Dh
CSTR_EQUAL              EQU 2
ENDIF

ENC_UTF8                EQU 0
ENC_UTF8_BOM            EQU 1
ENC_UTF16_LE            EQU 2
ENC_UTF16_BE            EQU 3
ENC_ANSI                EQU 4
EOL_CRLF                EQU 0
EOL_LF                  EQU 1
EOL_CR                  EQU 2

WM_ACTIVATE             EQU 0006h
WM_SETREDRAW            EQU 000Bh
WM_DRAWITEM             EQU 002Bh
WM_KEYDOWN              EQU 0100h
WM_CHAR                 EQU 0102h
WM_MOUSEWHEEL           EQU 020Ah
WM_DROPFILES            EQU 0233h
WM_TIMER                EQU 0113h
VK_RETURN               EQU 0Dh
MK_CONTROL              EQU 0008h
GMEM_MOVEABLE           EQU 0002h
CF_UNICODETEXT          EQU 13

EM_LINEINDEX            EQU 00BBh
EM_GETLINECOUNT         EQU 00BAh
EM_LINELENGTH           EQU 00C1h
EM_REPLACESEL           EQU 00C2h
EM_SETREADONLY          EQU 00CFh
EM_EXGETSEL             EQU 0434h
EM_EXLINEFROMCHAR       EQU 0436h
EM_EXSETSEL             EQU 0437h
EM_GETOLEINTERFACE      EQU 043Ch
EM_GETSELTEXT           EQU 043Eh
EM_PASTESPECIAL         EQU 0440h
EM_GETTEXTLENGTHEX      EQU 045Fh
GTL_NUMCHARS            EQU 8
EM_SETEVENTMASK         EQU 0445h
EM_SETTARGETDEVICE      EQU 0448h
EM_REDO                 EQU 0454h
EM_FINDTEXTEXW          EQU 047Ch
EM_GETTEXTRANGE         EQU 044Bh
EM_FINDWORDBREAK        EQU 044Ch
EM_SETZOOM              EQU 04E1h
ENM_CHANGE              EQU 00000001h
ENM_SELCHANGE           EQU 00000004h
ENM_DROPFILES           EQU 00100000h
EN_SELCHANGE            EQU 0702h
EN_DROPFILES            EQU 0703h
FR_DOWN                 EQU 1
FR_WHOLEWORD            EQU 2
FR_MATCHCASE            EQU 4
WB_LEFT                 EQU 0
WB_RIGHT                EQU 1
TOM_SUSPEND             EQU -9999995
TOM_RESUME              EQU -9999994
SCF_ALL                 EQU 4
CFE_AUTOCOLOR           EQU 40000000h

SBARS_SIZEGRIP          EQU 0100h
SB_SETPARTS             EQU 0404h
SB_SETTEXTW             EQU 040Bh
SBT_OWNERDRAW           EQU 1000h
CCM_SETBKCOLOR          EQU 2001h
CLR_DEFAULT             EQU 0FF000000h

ES_NUMBER               EQU 2000h
BS_AUTOCHECKBOX         EQU 3
BS_PUSHLIKE             EQU 1000h
BS_FLAT                 EQU 8000h
BS_OWNERDRAW            EQU 000Bh
BM_GETCHECK             EQU 00F0h
BST_CHECKED             EQU 1
DT_STATUS_FLAGS         EQU 8824h   ; SINGLELINE or VCENTER or NOPREFIX or END_ELLIPSIS
TRANSPARENT_MODE        EQU 1
DT_TAB_TEXT_FLAGS       EQU 8824h
DT_TAB_CLOSE_FLAGS      EQU 0825h   ; CENTER or SINGLELINE or VCENTER or NOPREFIX
DARK_TAB_ACTIVE         EQU 00343434h
DARK_TAB_INACTIVE       EQU 00252525h
TAB_ACCENT_COLOR        EQU 00D47800h
HWND_TOPMOST            EQU -1
HWND_NOTOPMOST          EQU -2
SWP_NOSIZE_NOMOVE       EQU 3
MB_YESNO                EQU 0004h
WC_NO_BEST_FIT_CHARS    EQU 00000400h
ENDIF

; -----------------------------------------------------------------------------
; WSTR emits UTF-16 text for wide APIs. ASCII_BYTES emits compact literals
; for menus and the command palette, checking every source character.
; -----------------------------------------------------------------------------

WSTR MACRO symbol:REQ, value:VARARG
symbol LABEL WORD
FORC ch, <value>
    dw '&ch'
ENDM
    dw 0
ENDM

ASCII_BYTES MACRO caption:VARARG
    FORC ch, <caption>
        .ERRNZ ('&ch' GT 7Fh)
        db '&ch'
    ENDM
    db 0
ENDM

; AppendMenuA can consume ASCII menu literals on every Windows code page.
; Shared UI strings and Unicode captions use the ordinary WSTR / AppendMenuW.
MENU_ASCII MACRO symbol:REQ, caption:VARARG
symbol LABEL BYTE
    ASCII_BYTES <caption>
    ALIGN 2
ENDM

TEXT_OFFSET MACRO stringLabel:REQ
    .ERRNZ ((stringLabel-UiTextBase) GT 0FFFFh)
    dw stringLabel-UiTextBase
ENDM

.const
UiTextBase LABEL BYTE
IFDEF FAMILYCODEPAD
IFDEF FAMILYPAD_PRODUCT
WSTR sClass, FamilyPadAsmWindow
WSTR sApp, FamilyPad
ELSE
WSTR sClass, FamilyCodePadAsmWindow
WSTR sApp, FamilyCodePad
ENDIF
ELSE
IFDEF FAMILYPAD
WSTR sClass, FamilyPadAsmWindow
WSTR sApp, FamilyPad
ELSE
IFDEF GRANDFATHERPAD
WSTR sClass, GrandFatherPadAsmWindow
WSTR sApp, GrandFatherPad
ELSE
IFDEF FATHERPAD
WSTR sClass, FatherPadAsmWindow
WSTR sApp, FatherPad
ELSE
WSTR sClass, BabyPadAsmWindow
WSTR sApp, BabyPad
ENDIF
ENDIF
ENDIF
ENDIF
sStar                   dw ' ','*',0
sDash                   dw ' ','-',' ',0
IFDEF GRANDFATHERPAD
WSTR sEditClass, RICHEDIT50W
WSTR sMsfteditDll, msftedit.dll
ELSE
WSTR sEditClass, EDIT
ENDIF
WSTR sUndo, Undo    Ctrl+Z
WSTR sCut, Cut    Ctrl+X
WSTR sCopy, Copy    Ctrl+C
WSTR sPaste, Paste    Ctrl+V
WSTR sDelete, Delete    Del
WSTR sSelectAll, Select All    Ctrl+A
WSTR sDark, Dark mode    Ctrl+D
WSTR s12, 12 pt
WSTR s14, 14 pt
WSTR s16, 16 pt
WSTR s18, 18 pt
WSTR s20, 20 pt
WSTR s24, 24 pt
WSTR sFile, File
WSTR sEdit, Edit
WSTR sView, View
WSTR sFontSize, Font size
WSTR sNew, New    Ctrl+N
WSTR sOpen, Open...    Ctrl+O
WSTR sSave, Save    Ctrl+S
WSTR sSaveAs, Save As...    Ctrl+Shift+S
WSTR sExit, Exit
IFDEF FATHERPAD
WSTR sNewTab, New Tab    Ctrl+T
WSTR sCloseTab, Close Tab    Ctrl+W
WSTR sTabClass, SysTabControl32
WSTR sUntitled, Untitled
WSTR sTabLimit, Maximum tab count reached.
WSTR sMemoryError, Not enough memory to preserve this tab.
ENDIF
IFDEF SEARCHPAD
WSTR sButtonClass, BUTTON
WSTR sFindNext, Find next
ENDIF
IFDEF GRANDFATHERPAD
WSTR sFormat, Format
WSTR sBold, Bold    Ctrl+B
WSTR sTextColor, Text color...
WSTR sHighlightColor, Highlight color...
ENDIF
IFDEF FAMILYPAD
WSTR sPlainEdit, EDIT
WSTR sStatusClass, msctls_statusbar32
WSTR sEncodingMenu, Encoding
WSTR sLineEndings, Line endings
MENU_ASCII sRedo, Redo    Ctrl+Y
MENU_ASCII sSaveAll, Save All    Ctrl+Alt+S
MENU_ASCII sReload, Reload from Disk    Ctrl+Shift+R
MENU_ASCII sCloseAll, Close All Tabs    Ctrl+Shift+W
MENU_ASCII sFindItem, Find...    Ctrl+F
MENU_ASCII sFindNextItem, Find next    F3
MENU_ASCII sFindPrevItem, Find Previous    Shift+F3
MENU_ASCII sPastePlain, Paste as Plain Text    Ctrl+Alt+V
MENU_ASCII sReplaceItem, Replace...    Ctrl+H
MENU_ASCII sGotoItem, Go to line...    Ctrl+G
MENU_ASCII sDateTimeItem, Insert date and time    F5
MENU_ASCII sSelectLine, Select Current Line    Ctrl+Shift+L
MENU_ASCII sDuplicateLine, Duplicate Current Line    Ctrl+Shift+D
MENU_ASCII sDeleteLine, Delete Current Line    Ctrl+L
MENU_ASCII sUppercase, UPPERCASE Selection    Ctrl+Shift+U
MENU_ASCII sLowercase, lowercase Selection    Ctrl+U
MENU_ASCII sIndent, Indent Selected Lines
MENU_ASCII sUnindent, Unindent Selected Lines
MENU_ASCII sTrim, Trim Trailing Spaces
MENU_ASCII sStats, Document Statistics    Ctrl+Shift+C
MENU_ASCII sComment, Toggle Line Comment    Ctrl+Q
MENU_ASCII sMoveLineUp, Move Current Line Up    Alt+Up
MENU_ASCII sMoveLineDown, Move Current Line Down    Alt+Down
MENU_ASCII sJoinLines, Join with Next Line    Ctrl+J
MENU_ASCII sMatchBrace, Go to Matching Brace    Ctrl+M
MENU_ASCII sDeleteLineStart, Delete to Line Start    Ctrl+Shift+Backspace
MENU_ASCII sDeleteLineEnd, Delete to Line End    Ctrl+Shift+Delete
MENU_ASCII sWrapItem, Word wrap
MENU_ASCII sTopmostItem, Always on top
MENU_ASCII sAutoIndentItem, Auto-indent
WSTR sEncUtf8, UTF-8
WSTR sEncUtf8Bom, UTF-8 with BOM
WSTR sEncUtf16Le, UTF-16 LE
WSTR sEncUtf16Be, UTF-16 BE
WSTR sEncAnsi, ANSI
MENU_ASCII sEolCrlf, Windows (CRLF)
MENU_ASCII sEolLf, Unix (LF)
MENU_ASCII sEolCr, Classic Mac (CR)
WSTR sReplaceBtn, Replace
WSTR sReplaceAllBtn, Replace all
WSTR sGoBtn, Go
WSTR sCaseBtn, Aa
WSTR sWordBtn, Word
WSTR sStatCrlf, CRLF
WSTR sStatLf, LF
WSTR sStatCr, CR
WSTR sNotFound, Not found
WSTR sReloadPrompt, File changed on disk. Reload and discard unsaved edits?
WSTR sReloadCurrentPrompt, Reload this file and discard unsaved edits?
WSTR sNoFilePath, This document has not been saved yet.
WSTR sAnsiLossPrompt, Some characters cannot be represented in ANSI. Save anyway?
WSTR sNoMatchingBrace, No matching brace found
sCharsFmt      dw '%','d',' ','c','h','a','r','s',0
sDateFmt       dw '%','0','4','d','-','%','0','2','d','-','%','0','2','d',' ', \
                  '%','0','2','d',':','%','0','2','d',0
sLnColFmt      dw 'L','n',' ','%','d',',',' ','C','o','l',' ','%','d',0
sLnColSelFmt   dw 'L','n',' ','%','d',',',' ','C','o','l',' ','%','d',' ',' ','S','e','l',' ','%','d',0
sReplacedFmt   dw 'R','e','p','l','a','c','e','d',' ','%','d',0
sTrimmedFmt    dw 'T','r','i','m','m','e','d',' ','%','d',' ','c','h','a','r','s',0
sStatsFmt      LABEL WORD
               dw 'C','h','a','r','a','c','t','e','r','s',':',' ','%','d',13,10
               dw 'W','o','r','d','s',':',' ','%','d',13,10
               dw 'L','i','n','e','s',':',' ','%','d',13,10
               dw 'S','e','l','e','c','t','e','d',':',' ','%','d',0
WSTR sStatsTitle, Document Statistics
sTabChar       dw 9,0
sCommentPrefix dw '/','/',' ',0
sSingleSpace   dw ' ',0
sTabPlus       dw '+',0
sTabCloseGlyph dw 00D7h,0

IFDEF FAMILYCODEPAD
WSTR sCodeMenu, Code
WSTR sLanguageMenu, Language
MENU_ASCII sRunCurrent, Run Current File    Ctrl+F5
MENU_ASCII sCompilerDefault, Use g++ from PATH
MENU_ASCII sCompilerGnu, Choose GCC or Clang Compiler...
MENU_ASCII sCompilerMsvc, Choose MSVC or clang-cl Compiler...
MENU_ASCII sOpenTerminal, Open Terminal Here    Ctrl+Alt+T
MENU_ASCII sRefreshSyntax, Refresh Syntax Colors    F8
WSTR sPythonSnippets, Python Snippets
MENU_ASCII sSnippetMainItem, Insert main entry point
MENU_ASCII sSnippetClassItem, Insert class template
MENU_ASCII sSnippetTryItem, Insert try / except
WSTR sLangText, Plain Text
WSTR sLangPython, Python
WSTR sLangCpp, C / C++
WSTR sLangJs, JavaScript / TypeScript
WSTR sLangJson, JSON
WSTR sLangMasm, MASM x64
WSTR sLangWeb, HTML / CSS
WSTR sLangCs, C#
WSTR sLangJava, Java
WSTR sLangGo, Go
WSTR sLangRust, Rust
WSTR sLangSql, SQL
WSTR sLangMd, Markdown
WSTR sLangBatch, Batch
WSTR sLangPs, PowerShell
WSTR sLangLua, Lua
sRunButton dw 025B6h,' ',' ','R','u','n',0
WSTR sCommandsButton, Commands...
sLanguageButtonFmt dw 'L','a','n','g','u','a','g','e',':',' ','%','s',' ',' ',025BEh,0
CodeButtonWidths db 72,192,100,80
WSTR sTerminalButton, Terminal
WSTR sDuplicateTab, Duplicate Current Tab    Ctrl+Alt+D
WSTR sCloseOthers, Close Other Tabs
WSTR sCloseRight, Close Tabs to the Right
WSTR sCloseLeft, Close Tabs to the Left
WSTR sCopyPath, Copy Full File Path
WSTR sOpenFolder, Open Containing Folder
MENU_ASCII sOpenDefault, Open in Default Application
MENU_ASCII sReadOnly, Read-only Mode    Ctrl+Alt+R
MENU_ASCII sRemoveBlank, Remove Blank Lines
MENU_ASCII sTabsToSpaces, Convert Tabs to 4 Spaces
MENU_ASCII sSortAsc, Sort Lines Ascending
MENU_ASCII sSortDesc, Sort Lines Descending
MENU_ASCII sRemoveDuplicates, Remove Duplicate Lines
MENU_ASCII sSpacesToTabs, Convert Leading 4 Spaces to Tabs
MENU_ASCII sSelectNextOcc, Select Next Occurrence    Ctrl+E
MENU_ASCII sSelectPrevOcc, Select Previous Occurrence    Ctrl+Shift+E
MENU_ASCII sCountOccurrences, Count Selected Occurrences
WSTR sReopenClosed, Reopen Last Closed Tab    Ctrl+Shift+T
WSTR sCopyFilename, Copy File Name
MENU_ASCII sCopyDirectory, Copy Directory Path
WSTR sNoClosedTab, No recently closed tab is available.
WSTR sOccurrencesTitle, Occurrence Count
MENU_ASCII sReverseLines, Reverse Line Order
MENU_ASCII sGutterItem, Line Numbers
MENU_ASCII sFullscreenItem, Full Screen    F11
MENU_ASCII sBookmarkToggle, Toggle Bookmark    Ctrl+F2
MENU_ASCII sBookmarkNext, Next Bookmark    F2
MENU_ASCII sBookmarkPrev, Previous Bookmark    Shift+F2
MENU_ASCII sBookmarkClear, Clear Bookmarks in Tab
MENU_ASCII sRecentFiles, Recent Files
WSTR sRecentClear, Clear Recent Files
WSTR sRecentEmpty, (empty)
WSTR sAppDataVar, APPDATA
WSTR sIniFileName, \FamilyCodePad.ini
WSTR sIniRecentSection, RecentFiles
WSTR sIniSettingsSection, Settings
WSTR sIniKeyDark, Dark
WSTR sIniKeyFont, FontPt
WSTR sIniKeyWrap, Wrap
WSTR sIniKeyAutoIndent, AutoIndent
WSTR sIniKeyGutter, Gutter
WSTR sGutterClass, FamilyCodePadGutter
MENU_ASCII sInsertLineBelow, Insert Line Below    Ctrl+Enter
MENU_ASCII sInsertLineAbove, Insert Line Above    Ctrl+Shift+Enter
MENU_ASCII sHighlightOcc, Highlight All Occurrences    Ctrl+Shift+H
MENU_ASCII sClearHighlight, Clear Occurrence Highlights    Esc
MENU_ASCII sTrimOnSaveItem, Trim Trailing Spaces on Save
MENU_ASCII sSessionItem, Reopen Files from Last Session
WSTR sIniKeyTrim, TrimOnSave
WSTR sIniSessionSection, Session
MENU_ASCII sFindInFilesItem, Find in Files (Selection)    Ctrl+Shift+F
MENU_ASCII sOpenResultItem, Open Search Result Line    F4
MENU_ASCII sPrintItem, Print...    Ctrl+P
MENU_ASCII sCompleteWordItem, Complete Word    Ctrl+Space
WSTR sFifNoMatches, No matches were found.
WSTR sFifNeedsFile, Save the file first so Find in Files knows which folder to search.
WSTR sFifNoResultLine, This line does not look like a search result.
WSTR sExtTxt, txt
WSTR sExtMd, md
WSTR sExtIni2, ini
WSTR sExtBat, bat
WSTR sExtLog, log
sFifStar        dw '\','*',0
sFifBackslash   dw '\',0
sFifLineFmt     dw '%','s','(','%','d',')',':',' ',0
sFifSummaryFmt  dw 13,10,'%','d',' ','m','a','t','c','h','e','s',' ','i','n',' ','%','d',' ','f','i','l','e','s',' ','(','%','d',' ','f','i','l','e','s',' ','s','c','a','n','n','e','d',')',13,10,0
sFifHead1       dw 'S','e','a','r','c','h',' ','r','e','s','u','l','t','s',' ','f','o','r',' ',22h,0
sFifHead2       dw 22h,' ','i','n',' ',0
sFifDblCrlf     dw 13,10,13,10,0

; Find in Files accepts every row; automatic language detection also reads
; the language ID, with LANG_TEXT as the default for unrecognized extensions.
EXTENSION_ROW MACRO ext:REQ, mode:REQ
    TEXT_OFFSET ext
    dw mode
ENDM
ALIGN 2
ExtensionTable LABEL BYTE
    EXTENSION_ROW sExtPy,LANG_PYTHON
    EXTENSION_ROW sExtPyw,LANG_PYTHON
    EXTENSION_ROW sExtC,LANG_CPP
    EXTENSION_ROW sExtH,LANG_CPP
    EXTENSION_ROW sExtCpp,LANG_CPP
    EXTENSION_ROW sExtHpp,LANG_CPP
    EXTENSION_ROW sExtCc,LANG_CPP
    EXTENSION_ROW sExtJs,LANG_JS
    EXTENSION_ROW sExtJsx,LANG_JS
    EXTENSION_ROW sExtTs,LANG_JS
    EXTENSION_ROW sExtTsx,LANG_JS
    EXTENSION_ROW sExtMjs,LANG_JS
    EXTENSION_ROW sExtJson,LANG_JSON
    EXTENSION_ROW sExtAsm,LANG_MASM
    EXTENSION_ROW sExtInc,LANG_MASM
    EXTENSION_ROW sExtHtml,LANG_WEB
    EXTENSION_ROW sExtHtm,LANG_WEB
    EXTENSION_ROW sExtCss,LANG_WEB
    EXTENSION_ROW sExtTxt,LANG_TEXT
    EXTENSION_ROW sExtMd,LANG_MARKDOWN
    EXTENSION_ROW sExtIni2,LANG_TEXT
    EXTENSION_ROW sExtBat,LANG_BATCH
    EXTENSION_ROW sExtLog,LANG_TEXT
    EXTENSION_ROW sExtCs,LANG_CSHARP
    EXTENSION_ROW sExtJava,LANG_JAVA
    EXTENSION_ROW sExtGo,LANG_GO
    EXTENSION_ROW sExtRs,LANG_RUST
    EXTENSION_ROW sExtSql,LANG_SQL
    EXTENSION_ROW sExtCmd,LANG_BATCH
    EXTENSION_ROW sExtPs1,LANG_POWERSHELL
    EXTENSION_ROW sExtPsm1,LANG_POWERSHELL
    EXTENSION_ROW sExtLua,LANG_LUA
ExtensionTableEnd LABEL BYTE

sIniRecentKeyFmt dw 'R','%','d',0
sIniSessionKeyFmt dw 'S','%','d',0
sIniIntFmt      dw '%','d',0
sGutterNumFmt   dw '%','d',0
sCrlfText       dw 13,10,0
sTabDirtyGlyph  dw 25CFh,0
WSTR sCmdExe, cmd.exe
WSTR sPythonRunnerMissing, Python could not be started. Install Python and make sure python is available in PATH.
WSTR sRunnerFailed, The code runner or terminal could not be started.
WSTR sNoRunner, This language mode has no direct runner. Choose Python, JavaScript, C / C++, MASM or HTML.
WSTR sCodeSavedFirst, Save the current code file before running it.
WSTR sClipboardFailed, Could not copy the file path to the clipboard.
WSTR sOpenPathFailed, Could not open the requested file or folder.
sOccurrenceFmt dw 'O','c','c','u','r','r','e','n','c','e','s',':',' ','%','d',0
ALIGN 16
IID_ITextDocument LABEL BYTE
    dd 08CC497C0h
    dw 0A1DFh,011CEh
    db 080h,098h,000h,0AAh,000h,047h,0BEh,05Dh
WSTR sExtPy, py
WSTR sExtPyw, pyw
WSTR sExtC, c
WSTR sExtH, h
WSTR sExtCpp, cpp
WSTR sExtHpp, hpp
WSTR sExtCc, cc
WSTR sExtJs, js
WSTR sExtJsx, jsx
WSTR sExtTs, ts
WSTR sExtTsx, tsx
WSTR sExtMjs, mjs
WSTR sExtJson, json
WSTR sExtAsm, asm
WSTR sExtInc, inc
WSTR sExtHtml, html
WSTR sExtHtm, htm
WSTR sExtCss, css
WSTR sExtCs, cs
WSTR sExtJava, java
WSTR sExtGo, go
WSTR sExtRs, rs
WSTR sExtSql, sql
WSTR sExtCmd, cmd
WSTR sExtPs1, ps1
WSTR sExtPsm1, psm1
WSTR sExtLua, lua
sPythonRunFmt   dw '/','k',' ','p','y','t','h','o','n',' ','-','u',' ','"','%','s','"',0
sJsRunFmt       dw '/','k',' ','n','o','d','e',' ','"','%','s','"',0
sMasmRunFmt     dw '/','k',' ','m','l','6','4',' ','/','n','o','l','o','g','o',' ','/','c',' ','"','%','s','"',0
sTerminalFmt    dw '/','k',' ','c','d',' ','/','d',' ','"','%','s','"',0
sCommentPython  dw '#',' ',0
sCommentMasm    dw ';',' ',0
sCommentSql     dw '-','-',' ',0
sCommentBatch   dw ':',':',' ',0
sPythonMainSnippet LABEL WORD
    dw 'd','e','f',' ','m','a','i','n','(',')',':',13,10
    dw ' ',' ',' ',' ','p','r','i','n','t','(','"','H','e','l','l','o',' ','f','r','o','m',' ','F','a','m','i','l','y','C','o','d','e','P','a','d','!','"',')',13,10,13,10
    dw 'i','f',' ','_','_','n','a','m','e','_','_',' ','=','=',' ','"','_','_','m','a','i','n','_','_','"',':',13,10
    dw ' ',' ',' ',' ','m','a','i','n','(',')',13,10,0
sPythonClassSnippet LABEL WORD
    dw 'c','l','a','s','s',' ','M','y','C','l','a','s','s',':',13,10
    dw ' ',' ',' ',' ','d','e','f',' ','_','_','i','n','i','t','_','_','(','s','e','l','f',',',' ','v','a','l','u','e',')',':',13,10
    dw ' ',' ',' ',' ',' ',' ',' ',' ','s','e','l','f','.','v','a','l','u','e',' ','=',' ','v','a','l','u','e',13,10,13,10
    dw ' ',' ',' ',' ','d','e','f',' ','r','u','n','(','s','e','l','f',')',':',13,10
    dw ' ',' ',' ',' ',' ',' ',' ',' ','r','e','t','u','r','n',' ','s','e','l','f','.','v','a','l','u','e',13,10,0
sPythonTrySnippet LABEL WORD
    dw 't','r','y',':',13,10
    dw ' ',' ',' ',' ','p','a','s','s',13,10
    dw 'e','x','c','e','p','t',' ','E','x','c','e','p','t','i','o','n',' ','a','s',' ','e','r','r',':',13,10
    dw ' ',' ',' ',' ','p','r','i','n','t','(','f','"','E','r','r','o','r',':',' ','{','e','r','r','}','"',')',13,10,0
sPairParen   dw '(',')',0
sPairBracket dw '[',']',0
sPairBrace   dw '{','}',0
sPairDouble  dw '"','"',0
sPairSingle  dw 027h,027h,0

; --- Expansion wave 1: tools menu, case transforms, inserts, line surgery ---
WSTR sToolsMenu, Tools
MENU_ASCII sTitleCase, Title Case Selection
MENU_ASCII sInvertCase, Invert Case of Selection
MENU_ASCII sSentenceCase, Sentence case selection
MENU_ASCII sInsertGuid, Insert New GUID
MENU_ASCII sInsertFilePath, Insert Current File Path
MENU_ASCII sInsertUnixTime, Insert Unix Timestamp
MENU_ASCII sCondenseBlank, Condense Blank Lines
MENU_ASCII sCopyLineUp, Copy Line Up    Alt+Shift+Up
MENU_ASCII sCopyLineDown, Copy Line Down    Alt+Shift+Down
MENU_ASCII sShuffleLines, Shuffle Lines
MENU_ASCII sSortCsAsc, Sort Lines A-Z (Case Sensitive)
MENU_ASCII sSortCsDesc, Sort Lines Z-A (Case Sensitive)
MENU_ASCII sSortNumeric, Sort Lines by Leading Number
; "{%08X-%04X-%04X-%04X-%08X%04X}" spelled out; WSTR cannot carry percents.
sGuidFmt LABEL WORD
    dw '{','%','0','8','X','-','%','0','4','X','-','%','0','4','X','-'
    dw '%','0','4','X','-','%','0','8','X','%','0','4','X','}',0

; --- Expansion wave 2: named color themes -----------------------------------
WSTR sThemeMenu, Theme
WSTR sThemeGraphite, Graphite Dark
WSTR sThemePaper, Paper Light
WSTR sThemeMidnight, Midnight Blue
WSTR sThemeSolarized, Solarized Dark
WSTR sThemeMonokai, Monokai
WSTR sThemeNord, Nord
WSTR sIniKeyTheme, Theme

; --- Expansion wave 5: file convenience strings ----------------------------
MENU_ASCII sRenameItem, Rename Current File...
MENU_ASCII sRecycleItem, Move File to Recycle Bin
MENU_ASCII sExportRtfItem, Export as RTF...
MENU_ASCII sNewWindowItem, Open New Window
MENU_ASCII sBackupOnSaveItem, Keep .bak Backup on Save
MENU_ASCII sAutoSaveItem, Auto-save Every Minute
WSTR sIniKeyBackup, BackupOnSave
WSTR sIniKeyAutoSave, AutoSave
WSTR sBakSuffix, .bak
WSTR sRecyclePrompt, Move this file to the Recycle Bin? The editor keeps the current text.
WSTR sRecycleFailed, The file could not be moved to the Recycle Bin.
WSTR sRenameFailed, The file could not be renamed. A file with that name may already exist.
WSTR sExportRtfFailed, The document could not be exported as RTF.
WSTR sRtfFilter, Rich Text Format (*.rtf)
sRtfExtOnly    dw '*','.','r','t','f',0,0
sRtfDefExt     dw 'r','t','f',0
sRtfExportFilter LABEL WORD
    dw 'R','i','c','h',' ','T','e','x','t',' ','F','o','r','m','a','t',' ','(','*','.','r','t','f',')',0
    dw '*','.','r','t','f',0
    dw 'A','l','l',' ','f','i','l','e','s',' ','(','*','.','*',')',0
    dw '*','.','*',0,0

; One 64-byte row per theme. Every color the painters consult lives here, so
; a theme switch is a row copy plus four brush rebuilds -- nothing else.
; Layout: is_dark, background, foreground, gutter text, tab active,
;         tab inactive, accent, keyword, string, comment, number, tag,
;         occurrence highlight, three reserved slots.
ALIGN 8
ThemeTable LABEL DWORD
    ; Graphite Dark -- the historical FamilyCodePad look.
    dd 1,00202020h,00E8E8E8h,00858585h,00343434h,00252525h,00D47800h
    dd 00D69C56h,007891CEh,0055996Ah,00A8CEB5h,00C086C5h,00784818h
    dd 0,0,0
    ; Paper Light -- calm paper white with the VS light palette.
    dd 0,00FAFAFAh,00202020h,00909090h,00FFFFFFh,00ECECECh,00D47800h
    dd 00FF0000h,001515A3h,00008000h,00588609h,00DB00AFh,0080FFFFh
    dd 0,0,0
    ; Midnight Blue -- deep navy surfaces with sky accents.
    dd 1,0033221Ah,00F0E0D8h,00967A6Ah,00493326h,003D2A1Fh,00FFC14Fh
    dd 00D69C56h,008AB5E8h,00997A5Ch,00FEDC9Ch,00C086C5h,006E4A1Eh
    dd 0,0,0
    ; Solarized Dark -- the classic base03 lab palette.
    dd 1,00362B00h,00A1A193h,00756E58h,00423607h,002C2300h,000089B5h
    dd 00D28B26h,0098A12Ah,00756E58h,008236D3h,00164BCBh,005C4C0Ah
    dd 0,0,0
    ; Monokai -- the well-known warm charcoal editor scheme.
    dd 1,00222827h,00F2F8F8h,008B9190h,00323D3Eh,00272E2Dh,002EE2A6h
    dd 007226F9h,0074DBE6h,005E7175h,00FF81AEh,00EFD966h,003E4849h
    dd 0,0,0
    ; Nord -- polar night surfaces with frost accents.
    dd 1,0040342Eh,00E9DED8h,00886E61h,0052423Bh,00473A33h,00D0C088h
    dd 00C1A181h,008CBEA3h,006A564Ch,00AD8EB4h,008BCBEBh,005E4C43h
    dd 0,0,0

ALIGN 8
ThemeNames dq sThemeGraphite,sThemePaper,sThemeMidnight,sThemeSolarized
           dq sThemeMonokai,sThemeNord

; --- Expansion wave 4: hash + text-encoder tool strings and tables ----------
MENU_ASCII sHashMenu, Hash of Selection or Document
MENU_ASCII sEncodeMenu, Encode / Decode Selection
MENU_ASCII sHashSha256, SHA-256
MENU_ASCII sHashMd5, MD5
MENU_ASCII sHashCrc32, CRC-32
MENU_ASCII sB64Enc, Base64 Encode
MENU_ASCII sB64Dec, Base64 Decode
MENU_ASCII sUrlEnc, URL Encode
MENU_ASCII sUrlDec, URL Decode
MENU_ASCII sHtmlEnc, HTML Entity Encode
WSTR sHashTitleSha256, SHA-256 (copied to clipboard)
WSTR sHashTitleMd5, MD5 (copied to clipboard)
WSTR sHashTitleCrc32, CRC-32 (copied to clipboard)
WSTR sHashEmpty, There is nothing to hash.
WSTR sEncodeNoSelection, Select some text to encode or decode first.
WSTR sDecodeFailed, The selection is not valid for this decoder.

ALIGN 4
Md5KTable dd 0D76AA478h,0E8C7B756h,0242070DBh,0C1BDCEEEh
          dd 0F57C0FAFh,04787C62Ah,0A8304613h,0FD469501h
          dd 0698098D8h,08B44F7AFh,0FFFF5BB1h,0895CD7BEh
          dd 06B901122h,0FD987193h,0A679438Eh,049B40821h
          dd 0F61E2562h,0C040B340h,0265E5A51h,0E9B6C7AAh
          dd 0D62F105Dh,002441453h,0D8A1E681h,0E7D3FBC8h
          dd 021E1CDE6h,0C33707D6h,0F4D50D87h,0455A14EDh
          dd 0A9E3E905h,0FCEFA3F8h,0676F02D9h,08D2A4C8Ah
          dd 0FFFA3942h,08771F681h,06D9D6122h,0FDE5380Ch
          dd 0A4BEEA44h,04BDECFA9h,0F6BB4B60h,0BEBFBC70h
          dd 0289B7EC6h,0EAA127FAh,0D4EF3085h,004881D05h
          dd 0D9D4D039h,0E6DB99E5h,01FA27CF8h,0C4AC5665h
          dd 0F4292244h,0432AFF97h,0AB9423A7h,0FC93A039h
          dd 0655B59C3h,08F0CCC92h,0FFEFF47Dh,085845DD1h
          dd 06FA87E4Fh,0FE2CE6E0h,0A3014314h,04E0811A1h
          dd 0F7537E82h,0BD3AF235h,02AD7D2BBh,0EB86D391h
Md5ShiftTable db 7,12,17,22,7,12,17,22,7,12,17,22,7,12,17,22
              db 5,9,14,20,5,9,14,20,5,9,14,20,5,9,14,20
              db 4,11,16,23,4,11,16,23,4,11,16,23,4,11,16,23
              db 6,10,15,21,6,10,15,21,6,10,15,21,6,10,15,21
ALIGN 4
Sha256KTable dd 0428A2F98h,071374491h,0B5C0FBCFh,0E9B5DBA5h
             dd 03956C25Bh,059F111F1h,0923F82A4h,0AB1C5ED5h
             dd 0D807AA98h,012835B01h,0243185BEh,0550C7DC3h
             dd 072BE5D74h,080DEB1FEh,09BDC06A7h,0C19BF174h
             dd 0E49B69C1h,0EFBE4786h,00FC19DC6h,0240CA1CCh
             dd 02DE92C6Fh,04A7484AAh,05CB0A9DCh,076F988DAh
             dd 0983E5152h,0A831C66Dh,0B00327C8h,0BF597FC7h
             dd 0C6E00BF3h,0D5A79147h,006CA6351h,014292967h
             dd 027B70A85h,02E1B2138h,04D2C6DFCh,053380D13h
             dd 0650A7354h,0766A0ABBh,081C2C92Eh,092722C85h
             dd 0A2BFE8A1h,0A81A664Bh,0C24B8B70h,0C76C51A3h
             dd 0D192E819h,0D6990624h,0F40E3585h,0106AA070h
             dd 019A4C116h,01E376C08h,02748774Ch,034B0BCB5h
             dd 0391C0CB3h,04ED8AA4Ah,05B9CCA4Fh,0682E6FF3h
             dd 0748F82EEh,078A5636Fh,084C87814h,08CC70208h
             dd 090BEFFFAh,0A4506CEBh,0BEF9A3F7h,0C67178F2h
Sha256HInit dd 06A09E667h,0BB67AE85h,03C6EF372h,0A54FF53Ah
            dd 0510E527Fh,09B05688Ch,01F83D9ABh,05BE0CD19h
; Base64 alphabet as bytes; the encoders widen each selected byte on the fly.
Base64Alphabet db 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'
               db '0123456789+/'
sHexDigits     db '0123456789abcdef'
sHexDigitsUpper db '0123456789ABCDEF'
sEntAmp   dw '&','a','m','p',';',0
sEntLt    dw '&','l','t',';',0
sEntGt    dw '&','g','t',';',0
sEntQuot  dw '&','q','u','o','t',';',0
sEntApos  dw '&','#','3','9',';',0

; --- Expansion wave 6: command palette captions and command table -----------
WSTR sPaletteClass, FamilyCodePadPalette
WSTR sPaletteTitle, Command Palette
WSTR sPaletteLabel, Search
sPaletteCue dw 'C','o','m','m','a','n','d',' ','n','a','m','e',' ','o','r',' ','s','h','o','r','t','c','u','t',2026h,0
WSTR sPaletteShortKeys, Enter Run   Esc Close
WSTR sPaletteEmpty, No matching commands
WSTR sPaletteOne, 1 command
sPaletteCount dw '%','u',' ','c','o','m','m','a','n','d','s',0
sPaletteKeys dw 2191h,2193h,' ','S','e','l','e','c','t',' ',' ',' ','E','n','t','e','r',' ','R','u','n',' ',' ',' ','E','s','c',' ','C','l','o','s','e',0
WSTR sPaletteStatic, STATIC
WSTR sListBoxClass, LISTBOX
MENU_ASCII sClipRingItem, Paste from Clipboard Ring    Ctrl+Shift+V
WSTR sClipEllipsis, ...
WSTR sPaletteHashGroup, Tools / Hash
WSTR sPaletteEncodeGroup, Tools / Encode

; Index with the parent menu slot. Recent filenames are deliberately omitted.
ALIGN 2
PaletteGroups LABEL WORD
    dw 0
    TEXT_OFFSET sFile
    TEXT_OFFSET sEdit
    TEXT_OFFSET sView
    TEXT_OFFSET sFontSize
    TEXT_OFFSET sFormat
    TEXT_OFFSET sEncodingMenu
    TEXT_OFFSET sLineEndings
    TEXT_OFFSET sLanguageMenu
    TEXT_OFFSET sCodeMenu
    TEXT_OFFSET sFile
    TEXT_OFFSET sThemeMenu
    TEXT_OFFSET sToolsMenu
    TEXT_OFFSET sPaletteHashGroup
    TEXT_OFFSET sPaletteEncodeGroup

ALIGN 8
LangNames dq sLangText,sLangPython,sLangCpp,sLangJs,sLangJson,sLangMasm,sLangWeb
          dq sLangCs,sLangJava,sLangGo,sLangRust,sLangSql,sLangMd,sLangBatch
          dq sLangPs,sLangLua

; Per-language scanner traits: 24 bytes per row.
; word line-comment char 1, word line-comment char 2 (0 = single char),
; word scanner flags, word toggle-comment marker chars, word extra string
; quote (0 = none), padding, then the toggle-comment prefix text.
LTROW MACRO lc1:REQ, lc2:REQ, flagsv:REQ, mlen:REQ, xq:REQ, prefix:REQ
    dw lc1,lc2,flagsv,mlen,xq,0
    dd 0
    dq prefix
ENDM

ALIGN 8
LangTraits LABEL BYTE
    LTROW 0,0,0,2,0,sCommentPrefix                    ; Plain Text
    LTROW '#',0,0,1,0,sCommentPython                  ; Python
    LTROW '/','/',0,2,0,sCommentPrefix                ; C / C++
    LTROW '/','/',0,2,'`',sCommentPrefix              ; JavaScript
    LTROW 0,0,0,2,0,sCommentPrefix                    ; JSON
    LTROW ';',0,0,1,0,sCommentMasm                    ; MASM
    LTROW 0,0,LTF_WEB_TAGS,2,0,sCommentPrefix         ; HTML / CSS
    LTROW '/','/',0,2,0,sCommentPrefix                ; C#
    LTROW '/','/',0,2,0,sCommentPrefix                ; Java
    LTROW '/','/',0,2,'`',sCommentPrefix              ; Go
    LTROW '/','/',0,2,0,sCommentPrefix                ; Rust
    LTROW '-','-',0,2,0,sCommentSql                   ; SQL
    LTROW 0,0,LTF_MARKDOWN,2,'`',sCommentPrefix       ; Markdown
    LTROW ':',':',0,2,0,sCommentBatch                 ; Batch
    LTROW '#',0,0,1,0,sCommentPython                  ; PowerShell
    LTROW '-','-',0,2,0,sCommentSql                   ; Lua

; Each entry stores a byte length and lowercase ASCII spelling. A zero
; length ends the list. Offsets are relative to KeywordData so the PE loader
; does not need to relocate a pointer for each keyword.
KEYWORDS MACRO spellings:VARARG
    FOR spelling, <spellings>
        db @SizeStr(<spelling>) - 2, spelling  ; omit the two source quotes
    ENDM
ENDM

KeywordData LABEL BYTE
    db 0                              ; plain text and Markdown
PythonKeywords LABEL BYTE
    KEYWORDS 'and', 'as', 'assert', 'async', 'await', 'break', 'class'
    KEYWORDS 'continue', 'def', 'del', 'elif', 'else', 'except', 'false'
    KEYWORDS 'finally', 'for', 'from', 'global', 'if', 'import', 'in'
    KEYWORDS 'is', 'lambda', 'none', 'nonlocal', 'not', 'or', 'pass'
    KEYWORDS 'raise', 'return', 'true', 'try', 'while', 'with', 'yield'
    KEYWORDS 'print', 'range', 'len', 'list', 'dict', 'self'
    db 0
CppKeywords LABEL BYTE
    KEYWORDS 'break', 'case', 'class', 'const', 'continue', 'delete', 'do'
    KEYWORDS 'else', 'enum', 'extern', 'for', 'if', 'int', 'namespace'
    KEYWORDS 'new', 'nullptr', 'private', 'protected', 'public', 'return'
    KEYWORDS 'static', 'struct', 'switch', 'template', 'true', 'false'
    KEYWORDS 'try', 'typedef', 'using', 'void', 'while'
    db 0
JsKeywords LABEL BYTE
    KEYWORDS 'async', 'await', 'break', 'case', 'catch', 'class', 'const'
    KEYWORDS 'continue', 'delete', 'do', 'else', 'export', 'extends', 'false'
    KEYWORDS 'finally', 'for', 'function', 'if', 'import', 'in', 'let'
    KEYWORDS 'new', 'null', 'return', 'super', 'switch', 'this', 'throw'
    KEYWORDS 'true', 'try', 'typeof', 'var', 'void', 'while', 'with', 'yield'
    db 0
JsonKeywords LABEL BYTE
    KEYWORDS 'true', 'false', 'null'
    db 0
MasmKeywords LABEL BYTE
    KEYWORDS 'proc', 'ret', 'mov', 'lea', 'call', 'jmp', 'cmp', 'test'
    KEYWORDS 'push', 'pop', 'xor', 'and', 'or', 'add', 'sub', 'db', 'dw'
    KEYWORDS 'dd', 'dq', 'equ', 'extern', 'ifdef', 'else', 'endif'
    KEYWORDS 'code', 'data'
    db 0
WebKeywords LABEL BYTE
    KEYWORDS 'div', 'span', 'script', 'style', 'body', 'html', 'head'
    KEYWORDS 'class', 'display', 'color', 'background', 'grid', 'flex'
    db 0
CsKeywords LABEL BYTE
    KEYWORDS 'using', 'namespace', 'class', 'public', 'private', 'protected'
    KEYWORDS 'static', 'void', 'int', 'string', 'var', 'new', 'return', 'if'
    KEYWORDS 'else', 'for', 'foreach', 'while', 'switch', 'case', 'break'
    KEYWORDS 'continue', 'try', 'catch', 'finally', 'throw', 'null', 'true'
    KEYWORDS 'false', 'async', 'await', 'readonly', 'sealed', 'interface'
    KEYWORDS 'enum', 'struct', 'get', 'set', 'this', 'base'
    db 0
JavaKeywords LABEL BYTE
    KEYWORDS 'package', 'import', 'class', 'extends', 'implements'
    KEYWORDS 'public', 'private', 'protected', 'static', 'final', 'void'
    KEYWORDS 'int', 'new', 'return', 'if', 'else', 'for', 'while'
    KEYWORDS 'switch', 'case', 'break', 'continue', 'try', 'catch'
    KEYWORDS 'finally', 'throw', 'throws', 'null', 'true', 'false'
    KEYWORDS 'abstract', 'interface', 'enum', 'this', 'super'
    KEYWORDS 'instanceof', 'boolean'
    db 0
GoKeywords LABEL BYTE
    KEYWORDS 'func', 'package', 'import', 'var', 'const', 'type', 'struct'
    KEYWORDS 'interface', 'map', 'chan', 'go', 'defer', 'range', 'return'
    KEYWORDS 'if', 'else', 'for', 'switch', 'case', 'break', 'continue'
    KEYWORDS 'select', 'goto', 'fallthrough', 'nil', 'true', 'false'
    KEYWORDS 'make', 'new', 'len', 'cap', 'append', 'error'
    db 0
RustKeywords LABEL BYTE
    KEYWORDS 'fn', 'let', 'mut', 'const', 'static', 'struct', 'enum'
    KEYWORDS 'impl', 'trait', 'for', 'in', 'if', 'else', 'while', 'loop'
    KEYWORDS 'match', 'return', 'break', 'continue', 'pub', 'use', 'mod'
    KEYWORDS 'crate', 'self', 'super', 'ref', 'move', 'async', 'await'
    KEYWORDS 'dyn', 'unsafe', 'where', 'true', 'false', 'some', 'none'
    KEYWORDS 'ok', 'err'
    db 0
SqlKeywords LABEL BYTE
    KEYWORDS 'select', 'from', 'where', 'insert', 'into', 'values'
    KEYWORDS 'update', 'delete', 'create', 'table', 'alter', 'drop'
    KEYWORDS 'index', 'join', 'inner', 'left', 'right', 'outer', 'on'
    KEYWORDS 'group', 'by', 'order', 'having', 'union', 'distinct'
    KEYWORDS 'limit', 'offset', 'as', 'and', 'or', 'not', 'null', 'like'
    KEYWORDS 'between', 'exists', 'primary', 'key', 'foreign'
    db 0
BatchKeywords LABEL BYTE
    KEYWORDS 'echo', 'set', 'if', 'else', 'goto', 'call', 'exit', 'for'
    KEYWORDS 'in', 'do', 'not', 'exist', 'errorlevel', 'rem', 'pause'
    KEYWORDS 'setlocal', 'endlocal', 'shift', 'start', 'defined'
    db 0
PsKeywords LABEL BYTE
    KEYWORDS 'function', 'param', 'if', 'else', 'elseif', 'foreach'
    KEYWORDS 'while', 'do', 'switch', 'return', 'break', 'continue', 'try'
    KEYWORDS 'catch', 'finally', 'throw', 'begin', 'process', 'end', 'in'
    KEYWORDS 'true', 'false', 'null'
    db 0
LuaKeywords LABEL BYTE
    KEYWORDS 'local', 'function', 'end', 'if', 'then', 'else', 'elseif'
    KEYWORDS 'for', 'in', 'do', 'while', 'repeat', 'until', 'return'
    KEYWORDS 'break', 'nil', 'true', 'false', 'and', 'or', 'not', 'print'
    db 0

IF ($ - KeywordData) GT 0FFFFh
    .ERR <Keyword dictionary offsets exceed 16 bits>
ENDIF

ALIGN 2
LANG_DICT MACRO lists:VARARG
    FOR dictionary, <lists>
        dw dictionary - KeywordData
    ENDM
ENDM
LangKeywordOffsets LABEL WORD
    LANG_DICT KeywordData, PythonKeywords, CppKeywords, JsKeywords, JsonKeywords
    LANG_DICT MasmKeywords, WebKeywords, CsKeywords, JavaKeywords, GoKeywords
    LANG_DICT RustKeywords, SqlKeywords, KeywordData, BatchKeywords, PsKeywords, LuaKeywords
ENDIF

ALIGN 8
EolNames  dq sStatCrlf, sStatLf, sStatCr
EncNames  dq sEncUtf8, sEncUtf8Bom, sEncUtf16Le, sEncUtf16Be, sEncAnsi

; Each menu row stores the caption as a 16-bit byte offset from UiTextBase.
; Slots: 0 main, 1 File, 2 Edit, 3 View, 4 Font,
; 5 Format, 6 Encoding, 7 Line endings, 8 Language, 9 Code, 10 Recent Files
; (rebuilt dynamically). child 0FFh appends a command row; any other child
; appends that slot as a popup.
MENU_ROW_ASCII EQU 8000h
MROW MACRO tgt:REQ, child:REQ, idv:REQ, flg:REQ, strp:REQ
    db tgt, child
    dw idv
    .ERRNZ ((flg) AND MENU_ROW_ASCII)
    IFIDNI <strp>,<0>
        dw flg,0
    ELSE
        IF (TYPE strp) EQ 1
            dw (flg) OR MENU_ROW_ASCII
        ELSE
            dw flg
        ENDIF
        TEXT_OFFSET strp
    ENDIF
ENDM

ALIGN 8
MenuRows LABEL BYTE
    MROW 1,0FFh,ID_NEW,MF_STRING,sNew
    MROW 1,0FFh,ID_NEW_TAB,MF_STRING,sNewTab
    MROW 1,0FFh,ID_CLOSE_TAB,MF_STRING,sCloseTab
    MROW 1,0FFh,ID_CLOSE_ALL,MF_STRING,sCloseAll
IFDEF FAMILYCODEPAD
    MROW 1,0FFh,ID_DUP_TAB,MF_STRING,sDuplicateTab
    MROW 1,0FFh,ID_CLOSE_OTHERS,MF_STRING,sCloseOthers
    MROW 1,0FFh,ID_CLOSE_RIGHT,MF_STRING,sCloseRight
    MROW 1,0FFh,ID_CLOSE_LEFT,MF_STRING,sCloseLeft
    MROW 1,0FFh,ID_REOPEN_CLOSED,MF_STRING,sReopenClosed
ENDIF
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,0FFh,ID_OPEN,MF_STRING,sOpen
    MROW 1,0FFh,ID_SAVE,MF_STRING,sSave
    MROW 1,0FFh,ID_SAVE_AS,MF_STRING,sSaveAs
    MROW 1,0FFh,ID_SAVE_ALL,MF_STRING,sSaveAll
    MROW 1,0FFh,ID_RELOAD,MF_STRING,sReload
IFDEF FAMILYCODEPAD
    MROW 1,0FFh,ID_PRINT,MF_STRING,sPrintItem
ENDIF
IFDEF FAMILYCODEPAD
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,10,0,MF_POPUP,sRecentFiles
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,0FFh,ID_COPY_PATH,MF_STRING,sCopyPath
    MROW 1,0FFh,ID_COPY_FILENAME,MF_STRING,sCopyFilename
    MROW 1,0FFh,ID_COPY_DIRECTORY,MF_STRING,sCopyDirectory
    MROW 1,0FFh,ID_OPEN_FOLDER,MF_STRING,sOpenFolder
    MROW 1,0FFh,ID_OPEN_DEFAULT,MF_STRING,sOpenDefault
    MROW 1,0FFh,ID_READ_ONLY,MF_STRING,sReadOnly
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,0FFh,ID_RENAME,MF_STRING,sRenameItem
    MROW 1,0FFh,ID_RECYCLE,MF_STRING,sRecycleItem
    MROW 1,0FFh,ID_EXPORT_RTF,MF_STRING,sExportRtfItem
    MROW 1,0FFh,ID_NEW_WINDOW,MF_STRING,sNewWindowItem
    MROW 1,0FFh,ID_BACKUP_ON_SAVE,MF_STRING,sBackupOnSaveItem
    MROW 1,0FFh,ID_AUTO_SAVE,MF_STRING,sAutoSaveItem
ENDIF
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,0FFh,ID_EXIT,MF_STRING,sExit
    MROW 2,0FFh,ID_UNDO,MF_STRING,sUndo
    MROW 2,0FFh,ID_REDO,MF_STRING,sRedo
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_CUT,MF_STRING,sCut
    MROW 2,0FFh,ID_COPY,MF_STRING,sCopy
    MROW 2,0FFh,ID_PASTE,MF_STRING,sPaste
    MROW 2,0FFh,ID_PASTE_PLAIN,MF_STRING,sPastePlain
    MROW 2,0FFh,ID_DELETE,MF_STRING,sDelete
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_SELECT_ALL,MF_STRING,sSelectAll
IFDEF FAMILYCODEPAD
    MROW 2,0FFh,ID_CLIP_RING,MF_STRING,sClipRingItem
ENDIF
    MROW 2,0FFh,ID_SELECT_LINE,MF_STRING,sSelectLine
    MROW 2,0FFh,ID_DUP_LINE,MF_STRING,sDuplicateLine
    MROW 2,0FFh,ID_DELETE_LINE,MF_STRING,sDeleteLine
    MROW 2,0FFh,ID_MOVE_LINE_UP,MF_STRING,sMoveLineUp
    MROW 2,0FFh,ID_MOVE_LINE_DOWN,MF_STRING,sMoveLineDown
IFDEF FAMILYCODEPAD
    MROW 2,0FFh,ID_COPY_LINE_UP,MF_STRING,sCopyLineUp
    MROW 2,0FFh,ID_COPY_LINE_DOWN,MF_STRING,sCopyLineDown
ENDIF
    MROW 2,0FFh,ID_JOIN_LINES,MF_STRING,sJoinLines
IFDEF FAMILYCODEPAD
    MROW 2,0FFh,ID_INSERT_LINE_BELOW,MF_STRING,sInsertLineBelow
    MROW 2,0FFh,ID_INSERT_LINE_ABOVE,MF_STRING,sInsertLineAbove
ENDIF
    MROW 2,0FFh,ID_DELETE_LINE_START,MF_STRING,sDeleteLineStart
    MROW 2,0FFh,ID_DELETE_LINE_END,MF_STRING,sDeleteLineEnd
    MROW 2,0FFh,ID_MATCH_BRACE,MF_STRING,sMatchBrace
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_FIND,MF_STRING,sFindItem
    MROW 2,0FFh,ID_FIND_NEXT,MF_STRING,sFindNextItem
    MROW 2,0FFh,ID_FIND_PREV,MF_STRING,sFindPrevItem
IFDEF FAMILYCODEPAD
    MROW 2,0FFh,ID_SELECT_NEXT_OCC,MF_STRING,sSelectNextOcc
    MROW 2,0FFh,ID_SELECT_PREV_OCC,MF_STRING,sSelectPrevOcc
    MROW 2,0FFh,ID_COUNT_OCCURRENCES,MF_STRING,sCountOccurrences
    MROW 2,0FFh,ID_HIGHLIGHT_OCC,MF_STRING,sHighlightOcc
    MROW 2,0FFh,ID_CLEAR_HIGHLIGHT,MF_STRING,sClearHighlight
    MROW 2,0FFh,ID_FIND_IN_FILES,MF_STRING,sFindInFilesItem
    MROW 2,0FFh,ID_OPEN_RESULT,MF_STRING,sOpenResultItem
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_BOOKMARK_TOGGLE,MF_STRING,sBookmarkToggle
    MROW 2,0FFh,ID_BOOKMARK_NEXT,MF_STRING,sBookmarkNext
    MROW 2,0FFh,ID_BOOKMARK_PREV,MF_STRING,sBookmarkPrev
    MROW 2,0FFh,ID_BOOKMARK_CLEAR,MF_STRING,sBookmarkClear
ENDIF
    MROW 2,0FFh,ID_REPLACE,MF_STRING,sReplaceItem
    MROW 2,0FFh,ID_GOTO,MF_STRING,sGotoItem
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_INDENT,MF_STRING,sIndent
    MROW 2,0FFh,ID_UNINDENT,MF_STRING,sUnindent
    MROW 2,0FFh,ID_COMMENT,MF_STRING,sComment
    MROW 2,0FFh,ID_UPPER,MF_STRING,sUppercase
    MROW 2,0FFh,ID_LOWER,MF_STRING,sLowercase
IFDEF FAMILYCODEPAD
    MROW 2,0FFh,ID_TITLE_CASE,MF_STRING,sTitleCase
    MROW 2,0FFh,ID_INVERT_CASE,MF_STRING,sInvertCase
    MROW 2,0FFh,ID_SENTENCE_CASE,MF_STRING,sSentenceCase
ENDIF
    MROW 2,0FFh,ID_TRIM,MF_STRING,sTrim
IFDEF FAMILYCODEPAD
    MROW 2,0FFh,ID_REMOVE_BLANK,MF_STRING,sRemoveBlank
    MROW 2,0FFh,ID_TABS_TO_SPACES,MF_STRING,sTabsToSpaces
    MROW 2,0FFh,ID_SPACES_TO_TABS,MF_STRING,sSpacesToTabs
    MROW 2,0FFh,ID_SORT_ASC,MF_STRING,sSortAsc
    MROW 2,0FFh,ID_SORT_DESC,MF_STRING,sSortDesc
    MROW 2,0FFh,ID_REMOVE_DUPLICATES,MF_STRING,sRemoveDuplicates
    MROW 2,0FFh,ID_REVERSE_LINES,MF_STRING,sReverseLines
    MROW 2,0FFh,ID_SHUFFLE_LINES,MF_STRING,sShuffleLines
    MROW 2,0FFh,ID_SORT_CS_ASC,MF_STRING,sSortCsAsc
    MROW 2,0FFh,ID_SORT_CS_DESC,MF_STRING,sSortCsDesc
    MROW 2,0FFh,ID_SORT_NUMERIC,MF_STRING,sSortNumeric
    MROW 2,0FFh,ID_CONDENSE_BLANK,MF_STRING,sCondenseBlank
ENDIF
    MROW 2,0FFh,ID_STATS,MF_STRING,sStats
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_DATETIME,MF_STRING,sDateTimeItem
    MROW 5,0FFh,ID_BOLD,MF_STRING,sBold
    MROW 5,0FFh,ID_TEXT_COLOR,MF_STRING,sTextColor
    MROW 5,0FFh,ID_HIGHLIGHT_COLOR,MF_STRING,sHighlightColor
    MROW 5,0FFh,0,MF_SEPARATOR,0
    MROW 5,7,0,MF_POPUP,sLineEndings
    MROW 7,0FFh,ID_EOL_FIRST,MF_STRING,sEolCrlf
    MROW 7,0FFh,ID_EOL_FIRST+1,MF_STRING,sEolLf
    MROW 7,0FFh,ID_EOL_FIRST+2,MF_STRING,sEolCr
    MROW 6,0FFh,ID_ENC_FIRST,MF_STRING,sEncUtf8
    MROW 6,0FFh,ID_ENC_FIRST+1,MF_STRING,sEncUtf8Bom
    MROW 6,0FFh,ID_ENC_FIRST+2,MF_STRING,sEncUtf16Le
    MROW 6,0FFh,ID_ENC_FIRST+3,MF_STRING,sEncUtf16Be
    MROW 6,0FFh,ID_ENC_FIRST+4,MF_STRING,sEncAnsi
    MROW 4,0FFh,ID_FONT_12,MF_STRING,s12
    MROW 4,0FFh,ID_FONT_14,MF_STRING,s14
    MROW 4,0FFh,ID_FONT_16,MF_STRING,s16
    MROW 4,0FFh,ID_FONT_18,MF_STRING,s18
    MROW 4,0FFh,ID_FONT_20,MF_STRING,s20
    MROW 4,0FFh,ID_FONT_24,MF_STRING,s24
    MROW 3,0FFh,ID_DARK,MF_STRING or MF_CHECKED,sDark
    MROW 3,0FFh,ID_WRAP,MF_STRING or MF_CHECKED,sWrapItem
    MROW 3,0FFh,ID_AUTO_INDENT,MF_STRING or MF_CHECKED,sAutoIndentItem
IFDEF FAMILYCODEPAD
    MROW 3,0FFh,ID_GUTTER,MF_STRING or MF_CHECKED,sGutterItem
    MROW 3,0FFh,ID_FULLSCREEN,MF_STRING,sFullscreenItem
    MROW 3,0FFh,ID_TRIM_ON_SAVE,MF_STRING,sTrimOnSaveItem
    MROW 3,0FFh,ID_SESSION,MF_STRING or MF_CHECKED,sSessionItem
ENDIF
    MROW 3,0FFh,ID_TOPMOST,MF_STRING,sTopmostItem
    MROW 3,0FFh,0,MF_SEPARATOR,0
    MROW 3,4,0,MF_POPUP,sFontSize
IFDEF FAMILYCODEPAD
    MROW 3,11,0,MF_POPUP,sThemeMenu
    MROW 11,0FFh,ID_THEME_FIRST,MF_STRING,sThemeGraphite
    MROW 11,0FFh,ID_THEME_FIRST+1,MF_STRING,sThemePaper
    MROW 11,0FFh,ID_THEME_FIRST+2,MF_STRING,sThemeMidnight
    MROW 11,0FFh,ID_THEME_FIRST+3,MF_STRING,sThemeSolarized
    MROW 11,0FFh,ID_THEME_FIRST+4,MF_STRING,sThemeMonokai
    MROW 11,0FFh,ID_THEME_FIRST+5,MF_STRING,sThemeNord
ENDIF
IFDEF FAMILYCODEPAD
    MROW 8,0FFh,ID_LANG_FIRST,MF_STRING,sLangText
    MROW 8,0FFh,ID_LANG_FIRST+1,MF_STRING,sLangPython
    MROW 8,0FFh,ID_LANG_FIRST+2,MF_STRING,sLangCpp
    MROW 8,0FFh,ID_LANG_FIRST+3,MF_STRING,sLangJs
    MROW 8,0FFh,ID_LANG_FIRST+4,MF_STRING,sLangJson
    MROW 8,0FFh,ID_LANG_FIRST+5,MF_STRING,sLangMasm
    MROW 8,0FFh,ID_LANG_FIRST+6,MF_STRING,sLangWeb
    MROW 8,0FFh,ID_LANG_FIRST+7,MF_STRING,sLangCs
    MROW 8,0FFh,ID_LANG_FIRST+8,MF_STRING,sLangJava
    MROW 8,0FFh,ID_LANG_FIRST+9,MF_STRING,sLangGo
    MROW 8,0FFh,ID_LANG_FIRST+10,MF_STRING,sLangRust
    MROW 8,0FFh,ID_LANG_FIRST+11,MF_STRING,sLangSql
    MROW 8,0FFh,ID_LANG_FIRST+12,MF_STRING,sLangMd
    MROW 8,0FFh,ID_LANG_FIRST+13,MF_STRING,sLangBatch
    MROW 8,0FFh,ID_LANG_FIRST+14,MF_STRING,sLangPs
    MROW 8,0FFh,ID_LANG_FIRST+15,MF_STRING,sLangLua
    MROW 9,0FFh,ID_CODE_RUN,MF_STRING,sRunCurrent
    MROW 9,0FFh,ID_COMPILER_DEFAULT,MF_STRING,sCompilerDefault
    MROW 9,0FFh,ID_COMPILER_GNU,MF_STRING,sCompilerGnu
    MROW 9,0FFh,ID_COMPILER_MSVC,MF_STRING,sCompilerMsvc
    MROW 9,0FFh,ID_CODE_TERMINAL,MF_STRING,sOpenTerminal
    MROW 9,0FFh,ID_CODE_REFRESH,MF_STRING,sRefreshSyntax
    MROW 9,0FFh,ID_COMPLETE_WORD,MF_STRING,sCompleteWordItem
    MROW 9,0FFh,0,MF_SEPARATOR,0
    MROW 9,0FFh,ID_SNIPPET_MAIN,MF_STRING,sSnippetMainItem
    MROW 9,0FFh,ID_SNIPPET_CLASS,MF_STRING,sSnippetClassItem
    MROW 9,0FFh,ID_SNIPPET_TRY,MF_STRING,sSnippetTryItem
ENDIF
IFDEF FAMILYCODEPAD
    ; Tools popup (slot 12): inserts and document utilities.
    MROW 12,0FFh,ID_INSERT_GUID,MF_STRING,sInsertGuid
    MROW 12,0FFh,ID_INSERT_FILE_PATH,MF_STRING,sInsertFilePath
    MROW 12,0FFh,ID_INSERT_UNIX_TIME,MF_STRING,sInsertUnixTime
    MROW 12,0FFh,0,MF_SEPARATOR,0
    MROW 12,13,0,MF_POPUP,sHashMenu
    MROW 12,14,0,MF_POPUP,sEncodeMenu
    MROW 13,0FFh,ID_HASH_SHA256,MF_STRING,sHashSha256
    MROW 13,0FFh,ID_HASH_MD5,MF_STRING,sHashMd5
    MROW 13,0FFh,ID_HASH_CRC32,MF_STRING,sHashCrc32
    MROW 14,0FFh,ID_B64_ENC,MF_STRING,sB64Enc
    MROW 14,0FFh,ID_B64_DEC,MF_STRING,sB64Dec
    MROW 14,0FFh,ID_URL_ENC,MF_STRING,sUrlEnc
    MROW 14,0FFh,ID_URL_DEC,MF_STRING,sUrlDec
    MROW 14,0FFh,ID_HTML_ENC,MF_STRING,sHtmlEnc
ENDIF
    MROW 0,1,0,MF_POPUP,sFile
    MROW 0,2,0,MF_POPUP,sEdit
IFDEF FAMILYCODEPAD
    MROW 0,9,0,MF_POPUP,sCodeMenu
    MROW 0,8,0,MF_POPUP,sLanguageMenu
    MROW 0,12,0,MF_POPUP,sToolsMenu
ENDIF
    MROW 0,5,0,MF_POPUP,sFormat
    MROW 0,6,0,MF_POPUP,sEncodingMenu
    MROW 0,3,0,MF_POPUP,sView
MENU_ROW_SIZE EQU 8
MENU_ROW_COUNT EQU ($-MenuRows)/MENU_ROW_SIZE
IFDEF FAMILYCODEPAD
    ; The Recent Files submenu builds its own entries. Only its fixed action
    ; belongs in the command picker; GetMenuStringW checks if it is present.
    MROW 10,0FFh,ID_RECENT_CLEAR,MF_STRING,sRecentClear
PaletteMenuRowsEnd LABEL BYTE
ENDIF
ENDIF
WSTR sFontFace, Consolas
WSTR sDarkTheme, DarkMode_Explorer
WSTR sLightTheme, Explorer
WSTR sDwmDll, dwmapi.dll
WSTR sUxThemeDll, uxtheme.dll
WSTR sPrompt, Save changes to this document?
WSTR sOpenError, Could not open or decode the text file.
WSTR sSaveError, Could not save the text file safely.
WSTR sTooLarge, This file is too large for the compact editor.
IFDEF FAMILYCODEPAD
WSTR sDefaultExt, py
ELSE
IFDEF GRANDFATHERPAD
WSTR sDefaultExt, rtf
ELSE
WSTR sDefaultExt, txt
ENDIF
ENDIF
sTempFormat dw '%','s','.','~','f','p','-','%','0','8','X','.','t','m','p',0
sEmpty                  dw 0

; OPENFILENAME filter: each pair is terminated separately, then double-NUL.
IFDEF FAMILYCODEPAD
sFilter dw 'C','o','d','e',' ','f','i','l','e','s',' ','(','P','y','t','h','o','n',',',' ','C','+','+',',',' ','J','S',',',' ','J','S','O','N',',',' ','M','A','S','M',')',0
        dw '*','.','p','y',';','*','.','p','y','w',';','*','.','c',';','*','.','h',';','*','.','c','p','p',';','*','.','h','p','p',';'
        dw '*','.','j','s',';','*','.','t','s',';','*','.','j','s','o','n',';','*','.','a','s','m',';','*','.','i','n','c',';'
        dw '*','.','h','t','m','l',';','*','.','c','s','s',0
        dw 'P','y','t','h','o','n',' ','(','*','.','p','y',';','*','.','p','y','w',')',0
        dw '*','.','p','y',';','*','.','p','y','w',0
        dw 'A','l','l',' ','f','i','l','e','s',' ','(','*','.','*',')',0
        dw '*','.','*',0,0
ELSE
IFDEF GRANDFATHERPAD
sFilter dw 'R','i','c','h',' ','T','e','x','t',' ','(','*','.','r','t','f',')',0
        dw '*','.','r','t','f',0
        dw 'T','e','x','t',' ','f','i','l','e','s',' ','(','*','.','t','x','t',')',0
        dw '*','.','t','x','t',0
        dw 'A','l','l',' ','f','i','l','e','s',' ','(','*','.','*',')',0
        dw '*','.','*',0,0
ELSE
sFilter dw 'T','e','x','t',' ','f','i','l','e','s',' ','(','*','.','t','x','t',')',0
        dw '*','.','t','x','t',0
        dw 'A','l','l',' ','f','i','l','e','s',' ','(','*','.','*',')',0
        dw '*','.','*',0,0
ENDIF
ENDIF

aDwmFunction            db "DwmSetWindowAttribute",0
aThemeFunction          db "SetWindowTheme",0

ALIGN 4
FontPoints              dd 12,14,16,18,20,24

IFDEF GRANDFATHERPAD
; CreateIcon requires DWORD-aligned scanlines: 16 rows * 4 bytes per mask.
; AND=1 plus XOR=1 draws by inversion, so the glyph survives either title-bar
; theme without spending bytes on a second color bitmap or a resource section.
GrandIconAndMask        db 64 dup(0FFh)
IFDEF FAMILYPAD
IFDEF FAMILYCODEPAD
; FamilyCodePad shows angle brackets, the code glyph, drawn by inversion.
GrandIconXorMask        db 00h,00h,00h,00h, 00h,00h,00h,00h
                        db 10h,08h,00h,00h, 20h,04h,00h,00h
                        db 40h,02h,00h,00h, 80h,01h,00h,00h
                        db 80h,01h,00h,00h, 40h,02h,00h,00h
                        db 20h,04h,00h,00h, 10h,08h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
ELSE
; FamilyPad draws a small heart; inversion keeps it visible on either theme.
GrandIconXorMask        db 00h,00h,00h,00h, 0Eh,70h,00h,00h
                        db 1Fh,0F8h,00h,00h, 3Fh,0FCh,00h,00h
                        db 3Fh,0FCh,00h,00h, 3Fh,0FCh,00h,00h
                        db 1Fh,0F8h,00h,00h, 0Fh,0F0h,00h,00h
                        db 07h,0E0h,00h,00h, 03h,0C0h,00h,00h
                        db 01h,80h,00h,00h, 00h,00h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
ENDIF
ELSE
GrandIconXorMask        db 00h,00h,00h,00h, 03h,0C0h,00h,00h
                        db 0Ch,30h,00h,00h, 10h,08h,00h,00h
                        db 20h,04h,00h,00h, 40h,02h,00h,00h
                        db 40h,00h,00h,00h, 40h,00h,00h,00h
                        db 40h,3Eh,00h,00h, 40h,02h,00h,00h
                        db 20h,04h,00h,00h, 10h,08h,00h,00h
                        db 0Ch,30h,00h,00h, 03h,0C0h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
ENDIF
ENDIF

; ACCEL is 6 bytes: flags, pad, key, command.
; FVIRTKEY | FCONTROL = 09h; FSHIFT adds 04h.
ALIGN 2
Accelerators LABEL BYTE
    db 09h,0
    dw 'N',ID_NEW
    db 09h,0
    dw 'O',ID_OPEN
    db 09h,0
    dw 'S',ID_SAVE
    db 0Dh,0
    dw 'S',ID_SAVE_AS
    db 09h,0
    dw 'A',ID_SELECT_ALL
    db 09h,0
    dw 'D',ID_DARK
    db 09h,0
    dw 0BBh,ID_FONT_INC        ; VK_OEM_PLUS
    db 0Dh,0
    dw 0BBh,ID_FONT_INC
    db 09h,0
    dw 06Bh,ID_FONT_INC        ; VK_ADD
    db 09h,0
    dw 0BDh,ID_FONT_DEC        ; VK_OEM_MINUS
    db 09h,0
    dw 06Dh,ID_FONT_DEC        ; VK_SUBTRACT
    db 09h,0
    dw '0',ID_FONT_RESET
IFDEF FATHERPAD
    db 09h,0
    dw 'T',ID_NEW_TAB
    db 09h,0
    dw 'W',ID_CLOSE_TAB
    db 09h,0
    dw 09h,ID_NEXT_TAB          ; Ctrl+Tab
    db 0Dh,0
    dw 09h,ID_PREV_TAB          ; Ctrl+Shift+Tab
IFDEF SEARCHPAD
    db 09h,0
    dw 'F',ID_FIND
    db 01h,0
    dw 072h,ID_FIND_NEXT        ; F3
IFDEF GRANDFATHERPAD
    db 09h,0
    dw 'B',ID_BOLD
IFDEF FAMILYPAD
    db 09h,0
    dw 'H',ID_REPLACE
    db 09h,0
    dw 'G',ID_GOTO
    db 09h,0
    dw 'Y',ID_REDO
    db 01h,0
    dw 074h,ID_DATETIME         ; F5
    db 01h,0
    dw 01Bh,ID_HIDE_BARS        ; Esc dismisses the tool bars
    db 19h,0
    dw 'S',ID_SAVE_ALL          ; Ctrl+Alt+S
    db 0Dh,0
    dw 'R',ID_RELOAD            ; Ctrl+Shift+R
    db 0Dh,0
    dw 'W',ID_CLOSE_ALL         ; Ctrl+Shift+W
    db 0Dh,0
    dw 'L',ID_SELECT_LINE       ; Ctrl+Shift+L
    db 0Dh,0
    dw 'D',ID_DUP_LINE          ; Ctrl+Shift+D
    db 09h,0
    dw 'L',ID_DELETE_LINE       ; Ctrl+L
    db 0Dh,0
    dw 'U',ID_UPPER             ; Ctrl+Shift+U
    db 09h,0
    dw 'U',ID_LOWER             ; Ctrl+U
    db 0Dh,0
    dw 'C',ID_STATS             ; Ctrl+Shift+C
    db 09h,0
    dw 'Q',ID_COMMENT           ; Ctrl+Q
    db 11h,0
    dw 026h,ID_MOVE_LINE_UP     ; Alt+Up
    db 11h,0
    dw 028h,ID_MOVE_LINE_DOWN   ; Alt+Down
    db 09h,0
    dw 'J',ID_JOIN_LINES        ; Ctrl+J
    db 09h,0
    dw 'M',ID_MATCH_BRACE       ; Ctrl+M
    db 0Dh,0
    dw 008h,ID_DELETE_LINE_START ; Ctrl+Shift+Backspace
    db 0Dh,0
    dw 02Eh,ID_DELETE_LINE_END  ; Ctrl+Shift+Delete
    db 05h,0
    dw 072h,ID_FIND_PREV        ; Shift+F3
    db 19h,0
    dw 'V',ID_PASTE_PLAIN       ; Ctrl+Alt+V
IFDEF FAMILYCODEPAD
    db 09h,0
    dw 074h,ID_CODE_RUN          ; Ctrl+F5
    db 19h,0
    dw 'T',ID_CODE_TERMINAL      ; Ctrl+Alt+T
    db 01h,0
    dw 077h,ID_CODE_REFRESH      ; F8
    db 19h,0
    dw 'D',ID_DUP_TAB            ; Ctrl+Alt+D
    db 19h,0
    dw 'R',ID_READ_ONLY          ; Ctrl+Alt+R
    db 0Dh,0
    dw 'T',ID_REOPEN_CLOSED      ; Ctrl+Shift+T
    db 09h,0
    dw 'E',ID_SELECT_NEXT_OCC    ; Ctrl+E
    db 0Dh,0
    dw 'E',ID_SELECT_PREV_OCC    ; Ctrl+Shift+E
    db 01h,0
    dw 07Ah,ID_FULLSCREEN        ; F11
    db 09h,0
    dw 071h,ID_BOOKMARK_TOGGLE   ; Ctrl+F2
    db 01h,0
    dw 071h,ID_BOOKMARK_NEXT     ; F2
    db 05h,0
    dw 071h,ID_BOOKMARK_PREV     ; Shift+F2
    db 09h,0
    dw 026h,ID_SCROLL_UP         ; Ctrl+Up
    db 09h,0
    dw 028h,ID_SCROLL_DOWN       ; Ctrl+Down
    db 09h,0
    dw 00Dh,ID_INSERT_LINE_BELOW ; Ctrl+Enter
    db 0Dh,0
    dw 00Dh,ID_INSERT_LINE_ABOVE ; Ctrl+Shift+Enter
    db 0Dh,0
    dw 'H',ID_HIGHLIGHT_OCC      ; Ctrl+Shift+H
    db 0Dh,0
    dw 'F',ID_FIND_IN_FILES      ; Ctrl+Shift+F
    db 01h,0
    dw 073h,ID_OPEN_RESULT       ; F4
    db 09h,0
    dw 'P',ID_PRINT              ; Ctrl+P
    db 09h,0
    dw 020h,ID_COMPLETE_WORD     ; Ctrl+Space
    db 15h,0
    dw 026h,ID_COPY_LINE_UP      ; Alt+Shift+Up
    db 15h,0
    dw 028h,ID_COPY_LINE_DOWN    ; Alt+Shift+Down
    db 0Dh,0
    dw 'P',ID_COMMAND_PALETTE     ; Ctrl+Shift+P
    db 0Dh,0
    dw 'V',ID_CLIP_RING           ; Ctrl+Shift+V
ENDIF
ENDIF
ENDIF
ENDIF
ENDIF
ACCEL_COUNT EQU ($-Accelerators)/6

.data
g_dark                  dd TRUE
g_dirty                 dd FALSE
g_suppress              dd FALSE
g_font_pt               dd 12
g_dpi                    dd 96
g_io_count              dd 0
g_total                 dd 0
g_data_size             dd 0
g_char_count            dd 0
g_codepage               dd CP_UTF8
g_codeflags              dd MB_ERR_INVALID_CHARS
IFDEF GRANDFATHERPAD
g_last_text_color        dd 00000000h
g_last_highlight_color   dd 0000FFFFh
ENDIF
IFDEF FATHERPAD
g_tab_count              dd 0
g_tab_active             dd 0
g_tab_height             dd 34
ENDIF
IFDEF SEARCHPAD
g_search_visible         dd FALSE
g_search_height          dd 32
g_search_match           dd 0
g_search_query_chars     dd 0
g_search_document_chars  dd 0
g_selection_start        dd 0
g_selection_end          dd 0
ENDIF
IFDEF FAMILYPAD
g_replace_visible        dd FALSE
g_goto_visible           dd FALSE
g_encoding               dd ENC_UTF8
g_eol                    dd EOL_CRLF
g_wrap                   dd TRUE
g_auto_indent            dd TRUE
g_topmost                dd FALSE
g_reload_guard           dd FALSE
g_status_height          dd 0
IFDEF FAMILYCODEPAD
g_language               dd LANG_PYTHON
g_comment_marker_len     dd 1
g_codebar_height         dd CODEBAR_HEIGHT
g_toolbar_count          dd 0
g_read_only              dd FALSE
g_closed_length          dd 0
g_closed_dirty           dd FALSE
g_closed_encoding        dd ENC_UTF8
g_closed_eol             dd EOL_CRLF
g_closed_language        dd LANG_TEXT
g_closed_readonly        dd FALSE
g_gutter_visible         dd TRUE
g_gutter_width           dd 48
g_gutter_first           dd -1
g_gutter_caret           dd -1
g_gutter_lines           dd -1
g_fullscreen             dd FALSE
g_mru_count              dd 0
g_trim_on_save           dd FALSE
g_session_remember       dd TRUE
g_highlight_active       dd FALSE
g_fif_len                dd 0
g_fif_cap                dd 0
g_fif_hits               dd 0
g_fif_files              dd 0
g_fif_scanned            dd 0
g_fif_qlen               dd 0
g_complete_count         dd 0
; Live copy of the active ThemeTable row; painters read only these.
g_theme                  dd 0
g_clr_bg                 dd DARK_BACKGROUND
g_clr_fg                 dd DARK_FOREGROUND
g_clr_gutter_text        dd GUTTER_DARK_TEXT
g_clr_tab_active         dd DARK_TAB_ACTIVE
g_clr_tab_inactive       dd DARK_TAB_INACTIVE
g_clr_accent             dd TAB_ACCENT_COLOR
g_clr_kw                 dd 00D69C56h
g_clr_str                dd 007891CEh
g_clr_cmt                dd 0055996Ah
g_clr_num                dd 00A8CEB5h
g_clr_tag                dd 00C086C5h
g_clr_hl                 dd HIGHLIGHT_BACK_DARK
; Scanner traits of the active language (mirrors its LangTraits row).
g_lc1                    dd '#'
g_lc2                    dd 0
g_lang_flags             dd 0
g_extra_quote            dd 0
ENDIF
ENDIF
IFDEF FAMILYCODEPAD
ALIGN 8
g_comment_prefix_ptr     dq sCommentPython
ENDIF

.data?
ALIGN 8
g_instance              dq ?
g_heap                  dq ?
g_main                  dq ?
g_editor                dq ?
g_font                   dq ?
g_dark_brush             dq ?
g_menu                   dq ?
g_file_menu              dq ?
g_edit_menu              dq ?
g_view_menu              dq ?
g_font_menu              dq ?
IFDEF GRANDFATHERPAD
g_format_menu            dq ?
g_msftedit_module        dq ?
g_custom_icon            dq ?
ENDIF
g_accelerators           dq ?
g_dwm_module             dq ?
g_theme_module           dq ?
g_dwm_function           dq ?
g_theme_function         dq ?
g_data_ptr               dq ?
IFDEF FATHERPAD
g_tab_control            dq ?
ENDIF
IFDEF SEARCHPAD
g_search_editor          dq ?
g_search_button          dq ?
ENDIF
IFDEF FAMILYPAD
; Contiguous so theming and font propagation can loop over the block.
g_family_ctrls    LABEL QWORD
g_replace_editor         dq ?
g_replace_button         dq ?
g_replace_all_button     dq ?
g_goto_editor            dq ?
g_goto_button            dq ?
g_case_button            dq ?
g_word_button            dq ?
g_tab_plus_button        dq ?
IFDEF FAMILYCODEPAD
g_code_run_button        dq ?
g_code_lang_button       dq ?
g_code_commands_button   dq ?
g_code_terminal_button   dq ?
FAMILY_CTRL_COUNT EQU 12
ELSE
FAMILY_CTRL_COUNT EQU 8
ENDIF
g_status_bar             dq ?
g_tab_active_brush       dq ?
g_tab_inactive_brush     dq ?
g_tab_accent_brush       dq ?
g_encoding_menu          dq ?
g_eol_menu               dq ?
g_file_time              dq ?
IFDEF FAMILYCODEPAD
g_language_menu          dq ?
g_code_menu              dq ?
g_toolbar_font           dq ?
g_closed_buffer          dq ?
g_closed_filetime        dq ?
g_gutter                 dq ?
g_recent_menu            dq ?
g_saved_style            dq ?
g_set_app_mode           dq ?
g_flush_menus            dq ?
g_fif_ptr                dq ?
g_theme_menu             dq ?
g_tools_menu             dq ?
g_hash_menu              dq ?
g_encode_menu            dq ?
g_rng_state              dq ?
g_backup_on_save         dd ?
g_auto_save              dd ?
g_palette_count          dd ?
g_clip_count             dd ?
ALIGN 8
g_palette_wnd            dq ?
g_palette_edit           dq ?
g_palette_list           dq ?
g_palette_label          dq ?
g_palette_status         dq ?
g_palette_keys           dq ?
g_palette_empty          dq ?
g_palette_unit           dd ?
g_palette_edit_proc      dq ?
g_palette_list_proc      dq ?
g_clip_ring              dq CLIP_RING_MAX dup(?)
ENDIF
ENDIF

ALIGN 8
g_wc                    db 80 dup(?)
g_msg                   db 48 dup(?)
g_ofn                   db 152 dup(?)
g_file_size             dq ?
g_toolbar_caption       dw 64 dup(?)
g_path                  dw 260 dup(?)
g_dialog_path           dw 260 dup(?)
g_temp_path             dw 288 dup(?)
g_title                 dw 560 dup(?)
IFDEF FATHERPAD
ALIGN 8
g_tab_buffers           dq MAX_TABS dup(?)
g_tab_lengths           dd MAX_TABS dup(?)
g_tab_dirty             dd MAX_TABS dup(?)
g_tab_paths             dw MAX_TABS*260 dup(?)
g_tcitem                db 40 dup(?)
ENDIF
IFDEF GRANDFATHERPAD
ALIGN 8
g_stream_state          db 32 dup(?)     ; buffer size capacity offset
g_editstream            db 20 dup(?)     ; EDITSTREAM is #pragma pack(push,4)
g_charformat            db 116 dup(?)    ; CHARFORMAT2W
g_choosecolor           db 72 dup(?)     ; CHOOSECOLORW
g_customcolors          dd 16 dup(?)
ENDIF
IFDEF FAMILYPAD
ALIGN 8
g_findtextex            db 24 dup(?)     ; FINDTEXTEXW
g_textrange             db 16 dup(?)     ; TEXTRANGEW
IFDEF FAMILYCODEPAD
; Slots: 0 main, 1 File, 2 Edit, 3 View, 4 Font, 5 Format, 6 Encoding,
; 7 Line endings, 8 Language, 9 Code, 10 Recent, 11 Theme, 12 Tools,
; 13 Hash, 14 Encode, 15 spare.
g_menu_slots            dq 16 dup(?)
ELSE
g_menu_slots            dq 8 dup(?)
ENDIF
g_tab_filetime          dq MAX_TABS dup(?)
g_tab_encoding          dd MAX_TABS dup(?)
g_tab_eol               dd MAX_TABS dup(?)
IFDEF FAMILYCODEPAD
g_tab_language          dd MAX_TABS dup(?)
g_tab_readonly          dd MAX_TABS dup(?)
ENDIF
g_find_text             dw 260 dup(?)
g_replace_text          dw 260 dup(?)
g_status_line           dw 96 dup(?)
g_status_chars          dw 48 dup(?)
g_line_probe            dw 8 dup(?)
g_tab_draw_text         dw 260 dup(?)
g_indent_source         dw 260 dup(?)
g_indent_insert         dw 264 dup(?)
g_stats_text            dw 512 dup(?)
g_fad                   db 40 dup(?)     ; WIN32_FILE_ATTRIBUTE_DATA
IFDEF FAMILYCODEPAD
g_sb_edges              dd 5 dup(?)
g_run_params            dw 1024 dup(?)
g_terminal_folder       dw 260 dup(?)
g_syntax_line           dw 4096 dup(?)
g_closed_path           dw 260 dup(?)
g_ini_path              dw 288 dup(?)
g_mru_paths             dw MAX_RECENT*260 dup(?)
g_mru_scratch           dw 260 dup(?)
g_ini_key_text          dw 16 dup(?)
g_ini_int_text          dw 16 dup(?)
g_gutter_text           dw 16 dup(?)
g_fif_query             dw 128 dup(?)
g_fif_line              dw 640 dup(?)
g_fif_dir               dw 260 dup(?)
g_complete_prefix       dw 64 dup(?)
g_complete_words        dw MAX_COMPLETIONS*64 dup(?)
g_tool_text             dw 96 dup(?)
g_hash_digest           db 32 dup(?)
g_hash_text             dw 96 dup(?)
g_backup_path           dw 300 dup(?)
g_recycle_path          dw 300 dup(?)
g_module_path           dw 300 dup(?)
g_palette_query         dw 128 dup(?)
g_clip_preview          dw 64 dup(?)
ALIGN 8
g_shfileop              db 64 dup(?)
ALIGN 8
g_paintstruct           db 72 dup(?)
g_monitor_info          dd 10 dup(?)
g_saved_rect            dd 4 dup(?)
g_tab_bookmarks         dd MAX_TABS*MAX_BOOKMARKS dup(?)
g_tab_bookmark_count    dd MAX_TABS dup(?)
g_printdlg              db 120 dup(?)
g_docinfo               db 40 dup(?)
g_formatrange           db 56 dup(?)
ELSE
g_sb_edges              dd 4 dup(?)
ENDIF
ENDIF

.code

; Send EDX, R8 and R9 to the active edit control. These leaf wrappers use
; the caller's Win64 shadow space and return SendMessageW's LRESULT.
EXTERN __imp_SendMessageW:QWORD

SendEditorCommand PROC                  ; EDX = message, no parameters
    xor r8d,r8d
    xor r9d,r9d
    jmp SendEditorMessage
SendEditorCommand ENDP

SendEditorMessage PROC                  ; EDX = message, R8 = wParam, R9 = lParam
    mov rcx,g_editor
    jmp qword ptr [__imp_SendMessageW]
SendEditorMessage ENDP

; These leaf functions forward to Win32 with the editor's usual handles and
; return the original API result using the caller's existing shadow space.
EXTERN __imp_HeapAlloc:QWORD
EXTERN __imp_HeapFree:QWORD
EXTERN __imp_SetFocus:QWORD
EXTERN __imp_MessageBoxW:QWORD

AllocateBuffer PROC                     ; R8 = byte count, uninitialized
    mov rcx,g_heap
    xor edx,edx
    jmp qword ptr [__imp_HeapAlloc]
AllocateBuffer ENDP

FreeBuffer PROC                         ; R8 = allocation from g_heap
    mov rcx,g_heap
    xor edx,edx
    jmp qword ptr [__imp_HeapFree]
FreeBuffer ENDP

FocusEditor PROC
    mov rcx,g_editor
    jmp qword ptr [__imp_SetFocus]
FocusEditor ENDP

ReportMemoryError PROC
    lea rdx,sMemoryError
    mov r9d,MB_OK or MB_ICONERROR
    jmp EditorMessageBox
ReportMemoryError ENDP

EditorMessageBox PROC                   ; RDX = message, R9D = buttons and icon
    mov rcx,g_main
    lea r8,sApp
    jmp qword ptr [__imp_MessageBoxW]
EditorMessageBox ENDP

; -----------------------------------------------------------------------------
; Tiny UI helpers
; -----------------------------------------------------------------------------

UpdateTitle PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    lea rcx,g_title
    lea rdx,sApp
    call lstrcpyW
    cmp g_dirty,FALSE
    je short title_path
    lea rcx,g_title
    lea rdx,sStar
    call lstrcatW
title_path:
    cmp word ptr g_path,0
    je short title_set
    lea rcx,g_title
    lea rdx,sDash
    call lstrcatW
    lea rcx,g_title
    lea rdx,g_path
    call lstrcatW
title_set:
    mov rcx,g_main
    lea rdx,g_title
    call SetWindowTextW
IFDEF FAMILYCODEPAD
    ; The tab strip mirrors the dirty state with a per-tab dot; UpdateTitle
    ; runs exactly on those transitions, so repaint the strip here.
    mov rcx,g_tab_control
    test rcx,rcx
    jz short title_tabs_done
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
title_tabs_done:
ENDIF
    add rsp,40
    ret
UpdateTitle ENDP

IFNDEF FAMILYPAD
CreateMenus PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    call CreateMenu
    mov g_menu,rax
    call CreatePopupMenu
    mov g_file_menu,rax
    call CreatePopupMenu
    mov g_edit_menu,rax
    call CreatePopupMenu
    mov g_view_menu,rax
    call CreatePopupMenu
    mov g_font_menu,rax
IFDEF GRANDFATHERPAD
    call CreatePopupMenu
    mov g_format_menu,rax
ENDIF

    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_NEW
    lea r9,sNew
    call AppendMenuW
IFDEF FATHERPAD
    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_NEW_TAB
    lea r9,sNewTab
    call AppendMenuW
    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_CLOSE_TAB
    lea r9,sCloseTab
    call AppendMenuW
    mov rcx,g_file_menu
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
ENDIF
    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_OPEN
    lea r9,sOpen
    call AppendMenuW
    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_SAVE
    lea r9,sSave
    call AppendMenuW
    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_SAVE_AS
    lea r9,sSaveAs
    call AppendMenuW
    mov rcx,g_file_menu
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
    mov rcx,g_file_menu
    mov edx,MF_STRING
    mov r8d,ID_EXIT
    lea r9,sExit
    call AppendMenuW

    mov rcx,g_edit_menu
    mov edx,MF_STRING
    mov r8d,ID_UNDO
    lea r9,sUndo
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_STRING
    mov r8d,ID_CUT
    lea r9,sCut
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_STRING
    mov r8d,ID_COPY
    lea r9,sCopy
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_STRING
    mov r8d,ID_PASTE
    lea r9,sPaste
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_STRING
    mov r8d,ID_DELETE
    lea r9,sDelete
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
    mov rcx,g_edit_menu
    mov edx,MF_STRING
    mov r8d,ID_SELECT_ALL
    lea r9,sSelectAll
    call AppendMenuW

    mov rcx,g_font_menu
    mov edx,MF_STRING
    mov r8d,ID_FONT_12
    lea r9,s12
    call AppendMenuW
    mov rcx,g_font_menu
    mov edx,MF_STRING
    mov r8d,ID_FONT_14
    lea r9,s14
    call AppendMenuW
    mov rcx,g_font_menu
    mov edx,MF_STRING
    mov r8d,ID_FONT_16
    lea r9,s16
    call AppendMenuW
    mov rcx,g_font_menu
    mov edx,MF_STRING
    mov r8d,ID_FONT_18
    lea r9,s18
    call AppendMenuW
    mov rcx,g_font_menu
    mov edx,MF_STRING
    mov r8d,ID_FONT_20
    lea r9,s20
    call AppendMenuW
    mov rcx,g_font_menu
    mov edx,MF_STRING
    mov r8d,ID_FONT_24
    lea r9,s24
    call AppendMenuW

IFDEF GRANDFATHERPAD
    mov rcx,g_format_menu
    mov edx,MF_STRING
    mov r8d,ID_BOLD
    lea r9,sBold
    call AppendMenuW
    mov rcx,g_format_menu
    mov edx,MF_STRING
    mov r8d,ID_TEXT_COLOR
    lea r9,sTextColor
    call AppendMenuW
    mov rcx,g_format_menu
    mov edx,MF_STRING
    mov r8d,ID_HIGHLIGHT_COLOR
    lea r9,sHighlightColor
    call AppendMenuW
ENDIF

    mov rcx,g_view_menu
    mov edx,MF_STRING or MF_CHECKED
    mov r8d,ID_DARK
    lea r9,sDark
    call AppendMenuW
    mov rcx,g_view_menu
    mov edx,MF_POPUP
    mov r8,g_font_menu
    lea r9,sFontSize
    call AppendMenuW

    mov rcx,g_menu
    mov edx,MF_POPUP
    mov r8,g_file_menu
    lea r9,sFile
    call AppendMenuW
    mov rcx,g_menu
    mov edx,MF_POPUP
    mov r8,g_edit_menu
    lea r9,sEdit
    call AppendMenuW
IFDEF GRANDFATHERPAD
    mov rcx,g_menu
    mov edx,MF_POPUP
    mov r8,g_format_menu
    lea r9,sFormat
    call AppendMenuW
ENDIF
    mov rcx,g_menu
    mov edx,MF_POPUP
    mov r8,g_view_menu
    lea r9,sView
    call AppendMenuW

    mov rcx,g_main
    mov rdx,g_menu
    call SetMenu
    add rsp,40
    ret
CreateMenus ENDP
ENDIF

ResolveThemes PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    lea rcx,sDwmDll
    call LoadLibraryW
    mov g_dwm_module,rax
    test rax,rax
    jz short resolve_uxtheme
    mov rcx,rax
    lea rdx,aDwmFunction
    call GetProcAddress
    mov g_dwm_function,rax
resolve_uxtheme:
    lea rcx,sUxThemeDll
    call LoadLibraryW
    mov g_theme_module,rax
    test rax,rax
    jz short resolve_done
    mov rcx,rax
    lea rdx,aThemeFunction
    call GetProcAddress
    mov g_theme_function,rax
IFDEF FAMILYCODEPAD
    ; Undocumented but stable since 1809: ordinal 135 SetPreferredAppMode and
    ; ordinal 136 FlushMenuThemes give this app real dark popup menus.
    mov rcx,g_theme_module
    mov edx,135
    call GetProcAddress
    mov g_set_app_mode,rax
    mov rcx,g_theme_module
    mov edx,136
    call GetProcAddress
    mov g_flush_menus,rax
ENDIF
resolve_done:
    add rsp,40
    ret
ResolveThemes ENDP

ApplyTheme PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    mov rax,g_dwm_function
    test rax,rax
    jz short apply_edit_theme
    mov rcx,g_main
    mov edx,DWMWA_USE_IMMERSIVE_DARK_MODE
    lea r8,g_dark
    mov r9d,4
    call rax
apply_edit_theme:
    mov rax,g_theme_function
    test rax,rax
    jz apply_check
    mov rcx,g_editor
    cmp g_dark,FALSE
    je short apply_light_name
    lea rdx,sDarkTheme
    jmp short apply_theme_call
apply_light_name:
    lea rdx,sLightTheme
apply_theme_call:
    xor r8d,r8d
    call rax
IFDEF FATHERPAD
    mov rax,g_theme_function
    test rax,rax
    jz short apply_check
    mov rcx,g_tab_control
    cmp g_dark,FALSE
    je short apply_tab_light_name
    lea rdx,sDarkTheme
    jmp short apply_tab_theme_call
apply_tab_light_name:
    lea rdx,sLightTheme
apply_tab_theme_call:
    xor r8d,r8d
    call rax
ENDIF
IFDEF SEARCHPAD
    mov rax,g_theme_function
    mov rcx,g_search_editor
    cmp g_dark,FALSE
    je short apply_search_light
    lea rdx,sDarkTheme
    jmp short apply_search_call
apply_search_light:
    lea rdx,sLightTheme
apply_search_call:
    xor r8d,r8d
    call rax
    mov rax,g_theme_function
    mov rcx,g_search_button
    cmp g_dark,FALSE
    je short apply_button_light
    lea rdx,sDarkTheme
    jmp short apply_button_call
apply_button_light:
    lea rdx,sLightTheme
apply_button_call:
    xor r8d,r8d
    call rax
ENDIF
apply_check:
    mov rcx,g_view_menu
    mov edx,ID_DARK
    mov r8d,MF_BYCOMMAND
    cmp g_dark,FALSE
    je short apply_unchecked
    or r8d,MF_CHECKED
    jmp short apply_invalidate
apply_unchecked:
    or r8d,MF_UNCHECKED
apply_invalidate:
    call CheckMenuItem
IFDEF FAMILYCODEPAD
    ; Keep the theme radio group in step with whichever path recolored us.
    mov rcx,g_theme_menu
    test rcx,rcx
    jz short apply_theme_radio_done
    mov edx,ID_THEME_FIRST
    mov r8d,ID_THEME_LAST
    mov r9d,ID_THEME_FIRST
    add r9d,g_theme
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
apply_theme_radio_done:
ENDIF
IFDEF GRANDFATHERPAD
IFDEF FAMILYCODEPAD
    mov r9d,g_clr_bg
ELSE
    cmp g_dark,FALSE
    je short apply_rich_light_background
    mov r9d,DARK_BACKGROUND
    jmp short apply_rich_background
apply_rich_light_background:
    mov ecx,COLOR_WINDOW
    call GetSysColor
    mov r9d,eax
apply_rich_background:
ENDIF
    mov edx,EM_SETBKGNDCOLOR
    xor r8d,r8d
    call SendEditorMessage
ENDIF
IFDEF FAMILYPAD
    ; Theme the FamilyPad-only controls and refresh the status-bar drawing.
    call ApplyFamilyTheme
ENDIF
    mov rcx,g_editor
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    mov rcx,g_main
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
IFDEF FAMILYCODEPAD
    ; Popup menus follow the editor theme: ForceDark (2) or Default (0).
    mov rax,g_set_app_mode
    test rax,rax
    jz short apply_menus_flushed
    xor ecx,ecx
    cmp g_dark,FALSE
    je short apply_menu_mode
    mov ecx,2
apply_menu_mode:
    call rax
    mov rax,g_flush_menus
    test rax,rax
    jz short apply_menus_flushed
    call rax
apply_menus_flushed:
ENDIF
    mov rcx,g_main
    call DrawMenuBar
IFDEF FAMILYCODEPAD
    call PaletteApplyTheme
ENDIF
    add rsp,40
    ret
ApplyTheme ENDP

UpdateFont PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,120
    .allocstack 120
    .endprolog

    ; RichEdit answers WM_SETFONT with EN_CHANGE; a font change must not mark
    ; the document dirty. Save and restore so nested suppression survives.
    mov eax,g_suppress
    mov dword ptr [rsp+112],eax
    mov g_suppress,TRUE

    mov g_dpi,96
    mov rcx,g_main
    call GetDC
    mov rbx,rax
    test rax,rax
    jz short font_have_dpi
    mov rcx,rax
    mov edx,LOGPIXELSY
    call GetDeviceCaps
    test eax,eax
    jz short font_release_dc
    mov g_dpi,eax
font_release_dc:
    mov rcx,g_main
    mov rdx,rbx
    call ReleaseDC
font_have_dpi:
IFDEF FATHERPAD
    mov ecx,34
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov g_tab_height,eax
IFDEF SEARCHPAD
    mov ecx,32
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov g_search_height,eax
ENDIF
IFDEF FAMILYCODEPAD
    ; The code toolbar must scale with the DPI or its captions clip.
    mov ecx,CODEBAR_HEIGHT
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov g_codebar_height,eax
ENDIF
ENDIF
    mov ecx,g_font_pt
    mov edx,g_dpi
    mov r8d,72
    call MulDiv
    neg eax

    mov ecx,eax
    xor edx,edx
    xor r8d,r8d
    xor r9d,r9d
    mov qword ptr [rsp+32],FW_NORMAL
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov qword ptr [rsp+64],DEFAULT_CHARSET
    mov qword ptr [rsp+72],0
    mov qword ptr [rsp+80],0
    mov qword ptr [rsp+88],CLEARTYPE_QUALITY
    mov qword ptr [rsp+96],0
    lea rax,sFontFace
    mov qword ptr [rsp+104],rax
    call CreateFontW
    mov rsi,rax
    test rax,rax
    jz font_done

    mov rax,g_font
    test rax,rax
    jz short font_store
    mov rcx,rax
    call DeleteObject
font_store:
    mov g_font,rsi
    mov edx,WM_SETFONT
    mov r8,rsi
    mov r9d,TRUE
    call SendEditorMessage

    xor eax,eax
    cmp g_font_pt,12
    jne short font_check14
    mov eax,ID_FONT_12
    jmp short font_mark
font_check14:
    cmp g_font_pt,14
    jne short font_check16
    mov eax,ID_FONT_14
    jmp short font_mark
font_check16:
    cmp g_font_pt,16
    jne short font_check18
    mov eax,ID_FONT_16
    jmp short font_mark
font_check18:
    cmp g_font_pt,18
    jne short font_check20
    mov eax,ID_FONT_18
    jmp short font_mark
font_check20:
    cmp g_font_pt,20
    jne short font_check24
    mov eax,ID_FONT_20
    jmp short font_mark
font_check24:
    cmp g_font_pt,24
    jne short font_mark
    mov eax,ID_FONT_24
font_mark:
    mov rcx,g_font_menu
    mov edx,ID_FONT_FIRST
    mov r8d,ID_FONT_LAST
    mov r9d,eax
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
IFDEF FAMILYPAD
    call ApplyFamilyFonts
    call FamilyRelayout
ENDIF
    mov rcx,g_editor
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
font_done:
    mov eax,dword ptr [rsp+112]
    mov g_suppress,eax
    add rsp,120
    pop rsi
    pop rbx
    ret
UpdateFont ENDP

IFDEF GRANDFATHERPAD
; RichEdit streaming callbacks. RTF snapshots preserve every formatting run
; across tab switches without keeping one heavyweight RichEdit window per tab.

StreamOutCallback PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rbx,rcx                     ; STREAM_STATE
    mov rsi,rdx                     ; RichEdit source bytes
    mov dword ptr [rsp+48],r8d
    mov r12,r9                      ; pcb
    mov dword ptr [r12],0
    mov rax,qword ptr [rbx+8]
    mov r10d,dword ptr [rsp+48]
    add r10,rax                     ; required size
    jc stream_out_failure
    cmp r10,qword ptr [rbx+16]
    jbe short stream_out_copy

    mov r11,qword ptr [rbx+16]
    test r11,r11
    jnz short stream_out_grow
    mov r11,4096
stream_out_grow:
    cmp r11,r10
    jae short stream_out_allocate
    shl r11,1
    jc stream_out_failure
    jmp short stream_out_grow
stream_out_allocate:
    mov qword ptr [rsp+40],r11
    mov r8,qword ptr [rbx+0]
    test r8,r8
    jz short stream_out_first_alloc
    mov rcx,g_heap
    xor edx,edx
    mov r9,r11
    call HeapReAlloc
    jmp short stream_out_allocated
stream_out_first_alloc:
    mov r8,r11
    call AllocateBuffer
stream_out_allocated:
    test rax,rax
    jz short stream_out_failure
    mov qword ptr [rbx+0],rax
    mov r11,qword ptr [rsp+40]
    mov qword ptr [rbx+16],r11

stream_out_copy:
    mov rdi,qword ptr [rbx+0]
    add rdi,qword ptr [rbx+8]
    mov ecx,dword ptr [rsp+48]
    cld
    rep movsb
    mov eax,dword ptr [rsp+48]
    add qword ptr [rbx+8],rax
    mov dword ptr [r12],eax
    xor eax,eax
    jmp short stream_out_done
stream_out_failure:
    mov eax,1
stream_out_done:
    add rsp,56
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
StreamOutCallback ENDP

StreamInCallback PROC FRAME
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    .endprolog

    mov rax,rcx                     ; STREAM_STATE survives REP
    mov r10,r9
    mov dword ptr [r10],0
    mov r11,qword ptr [rax+8]
    sub r11,qword ptr [rax+24]
    jbe short stream_in_done
    mov ecx,r8d
    cmp r11,rcx
    jae short stream_in_count_ready
    mov ecx,r11d
stream_in_count_ready:
    mov rsi,qword ptr [rax+0]
    add rsi,qword ptr [rax+24]
    mov rdi,rdx
    mov r11d,ecx
    cld
    rep movsb
    add qword ptr [rax+24],r11
    mov dword ptr [r10],r11d
stream_in_done:
    xor eax,eax
    pop rdi
    pop rsi
    ret
StreamInCallback ENDP

CaptureRichActiveTab PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog

    mov qword ptr [g_stream_state+0],0
    mov qword ptr [g_stream_state+8],0
    mov qword ptr [g_stream_state+16],0
    mov qword ptr [g_stream_state+24],0
    lea rax,g_stream_state
    mov qword ptr [g_editstream+0],rax
    mov dword ptr [g_editstream+8],0
    lea rax,StreamOutCallback
    mov qword ptr [g_editstream+12],rax
    mov edx,EM_STREAMOUT
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendEditorMessage
    cmp dword ptr [g_editstream+8],0
    jne capture_rich_failure
    mov rsi,qword ptr [g_stream_state+0]
    test rsi,rsi
    jz capture_rich_failure

    mov ebx,g_tab_active
    lea rax,g_tab_buffers
    mov r8,qword ptr [rax+rbx*8]
    mov qword ptr [rax+rbx*8],rsi
    lea rax,g_tab_lengths
    mov edx,dword ptr [g_stream_state+8]
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_dirty
    mov edx,g_dirty
    mov dword ptr [rax+rbx*4],edx
IFDEF FAMILYPAD
    lea rax,g_tab_encoding
    mov edx,g_encoding
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_eol
    mov edx,g_eol
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_filetime
    mov rdx,g_file_time
    mov qword ptr [rax+rbx*8],rdx
IFDEF FAMILYCODEPAD
    lea rax,g_tab_language
    mov edx,g_language
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_readonly
    mov edx,g_read_only
    mov dword ptr [rax+rbx*4],edx
ENDIF
ENDIF
    mov qword ptr [g_stream_state+0],0 ; ownership transferred to the tab
    test r8,r8
    jz short capture_rich_path
    call FreeBuffer
capture_rich_path:
    mov ecx,ebx
    call TabPathAddress
    mov rcx,rax
    lea rdx,g_path
    call lstrcpyW
    mov eax,TRUE
    jmp short capture_rich_done

capture_rich_failure:
    mov r8,qword ptr [g_stream_state+0]
    test r8,r8
    jz short capture_rich_report
    call FreeBuffer
    mov qword ptr [g_stream_state+0],0
capture_rich_report:
    call ReportMemoryError
    xor eax,eax
capture_rich_done:
    add rsp,40
    pop rsi
    pop rbx
    ret
CaptureRichActiveTab ENDP

ClearCharFormat PROC FRAME
    push rdi
    .pushreg rdi
    .endprolog
    lea rdi,g_charformat
    xor eax,eax
    mov ecx,14
    cld
    rep stosq
    mov dword ptr [rdi],0
    pop rdi
    ret
ClearCharFormat ENDP

MarkRichDirty PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp g_dirty,TRUE
    je short mark_rich_done
    mov g_dirty,TRUE
    mov eax,g_tab_active
    lea rcx,g_tab_dirty
    mov dword ptr [rcx+rax*4],TRUE
    call UpdateTitle
mark_rich_done:
    add rsp,40
    ret
MarkRichDirty ENDP

ToggleBold PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov edx,EM_GETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendEditorMessage
    mov eax,dword ptr [g_charformat+8]
    and eax,CFE_BOLD
    xor eax,CFE_BOLD
    mov dword ptr [g_charformat+4],CFM_BOLD
    mov dword ptr [g_charformat+8],eax
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendEditorMessage
    call MarkRichDirty
    call FocusEditor
    add rsp,40
    ret
ToggleBold ENDP

ChooseFormatColor PROC FRAME
    push rbx
    .pushreg rbx
    push rdi
    .pushreg rdi
    sub rsp,40
    .allocstack 40
    .endprolog

    mov ebx,ecx                     ; zero=text color one=highlight
    lea rdi,g_choosecolor
    xor eax,eax
    mov ecx,9
    cld
    rep stosq
    mov dword ptr [g_choosecolor+0],72
    mov rax,g_main
    mov qword ptr [g_choosecolor+8],rax
    lea rax,g_customcolors
    mov qword ptr [g_choosecolor+32],rax
    mov dword ptr [g_choosecolor+40],CC_RGBINIT or CC_FULLOPEN or CC_SOLIDCOLOR
    test ebx,ebx
    jnz short choose_highlight_initial
    mov eax,g_last_text_color
    jmp short choose_initial_ready
choose_highlight_initial:
    mov eax,g_last_highlight_color
choose_initial_ready:
    mov dword ptr [g_choosecolor+24],eax
    lea rcx,g_choosecolor
    call ChooseColorW
    test eax,eax
    jz short choose_color_done
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov eax,dword ptr [g_choosecolor+24]
    test ebx,ebx
    jnz short choose_apply_highlight
    mov g_last_text_color,eax
    mov dword ptr [g_charformat+4],CFM_COLOR
    mov dword ptr [g_charformat+20],eax
    jmp short choose_send_format
choose_apply_highlight:
    mov g_last_highlight_color,eax
    mov dword ptr [g_charformat+4],CFM_BACKCOLOR
    mov dword ptr [g_charformat+96],eax
choose_send_format:
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendEditorMessage
    call MarkRichDirty
    call FocusEditor
choose_color_done:
    add rsp,40
    pop rdi
    pop rbx
    ret
ChooseFormatColor ENDP
ENDIF

IFDEF FAMILYPAD
; -----------------------------------------------------------------------------
; FamilyPad engine
;
; Everything below drives the single shared RichEdit. Find and replace use
; EM_FINDTEXTEXW so match positions stay native RichEdit character indices;
; a GetWindowTextW+FindStringOrdinal scan would drift on RichEdit documents
; because WM_GETTEXT expands the internal CR line ends to CRLF pairs.
; -----------------------------------------------------------------------------

StatusSetPart PROC FRAME                ; ecx = part index, rdx = static text
    sub rsp,40
    .allocstack 40
    .endprolog
    mov eax,ecx
    or eax,0100h                   ; SBT_NOBORDERS
    cmp g_dark,FALSE
    je status_part_send
    or eax,SBT_OWNERDRAW                ; dark parts are painted in WM_DRAWITEM
status_part_send:
    mov rcx,g_status_bar
    test rcx,rcx
    jz status_part_done
    mov r9,rdx
    mov edx,SB_SETTEXTW
    mov r8d,eax
    call SendMessageW
status_part_done:
    add rsp,40
    ret
StatusSetPart ENDP

StatusRefresh PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,64
    .allocstack 64
    .endprolog

    cmp g_status_bar,0
    je status_refresh_done
    cmp g_editor,0
    je status_refresh_done
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov ebx,dword ptr [rsp+48]      ; cpMin
    mov esi,dword ptr [rsp+52]      ; cpMax
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendEditorMessage
    mov edi,eax                     ; zero-based line
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendEditorMessage
    mov r9d,ebx
    sub r9d,eax
    inc r9d                         ; one-based column
    lea r8d,[rdi+1]                 ; one-based line
    cmp esi,ebx
    jne status_refresh_sel
    lea rcx,g_status_line
    lea rdx,sLnColFmt
    call wsprintfW
    jmp status_refresh_line_done
status_refresh_sel:
    mov eax,esi
    sub eax,ebx
    mov qword ptr [rsp+32],rax
    lea rcx,g_status_line
    lea rdx,sLnColSelFmt
    call wsprintfW
status_refresh_line_done:
    xor ecx,ecx
    lea rdx,g_status_line
    call StatusSetPart
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov r8d,eax
    lea rcx,g_status_chars
    lea rdx,sCharsFmt
    call wsprintfW
    mov ecx,1
    lea rdx,g_status_chars
    call StatusSetPart
IFDEF FAMILYCODEPAD
    mov eax,g_language
    lea rdx,LangNames
    mov rdx,qword ptr [rdx+rax*8]
    mov ecx,2
    call StatusSetPart
    mov eax,g_eol
    lea rdx,EolNames
    mov rdx,qword ptr [rdx+rax*8]
    mov ecx,3
    call StatusSetPart
    mov eax,g_encoding
    lea rdx,EncNames
    mov rdx,qword ptr [rdx+rax*8]
    mov ecx,4
    call StatusSetPart
ELSE
    mov eax,g_eol
    lea rdx,EolNames
    mov rdx,qword ptr [rdx+rax*8]
    mov ecx,2
    call StatusSetPart
    mov eax,g_encoding
    lea rdx,EncNames
    mov rdx,qword ptr [rdx+rax*8]
    mov ecx,3
    call StatusSetPart
ENDIF
status_refresh_done:
    add rsp,64
    pop rdi
    pop rsi
    pop rbx
    ret
StatusRefresh ENDP

UpdateEncodingMenu PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rcx,g_encoding_menu
    test rcx,rcx
    jz enc_menu_done
    mov edx,ID_ENC_FIRST
    mov r8d,ID_ENC_LAST
    mov r9d,ID_ENC_FIRST
    add r9d,g_encoding
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
enc_menu_done:
    add rsp,56
    ret
UpdateEncodingMenu ENDP

UpdateEolMenu PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rcx,g_eol_menu
    test rcx,rcx
    jz eol_menu_done
    mov edx,ID_EOL_FIRST
    mov r8d,ID_EOL_LAST
    mov r9d,ID_EOL_FIRST
    add r9d,g_eol
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
eol_menu_done:
    add rsp,56
    ret
UpdateEolMenu ENDP

FamilyRelayout PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rcx,g_main
    lea rdx,[rsp+32]
    call GetClientRect
    mov ecx,dword ptr [rsp+40]
    mov edx,dword ptr [rsp+44]
    call LayoutTabbedChildren
    add rsp,56
    ret
FamilyRelayout ENDP

LayoutTabbedChildren PROC FRAME         ; ecx = client width, edx = client height
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    sub rsp,72
    .allocstack 72
    .endprolog

    mov ebx,ecx                     ; client width
    mov esi,edx                     ; client height

    ; The status bar positions itself along the bottom edge.
    mov rcx,g_status_bar
    mov edx,WM_SIZE
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_status_bar
    lea rdx,[rsp+48]
    call GetWindowRect
    mov eax,dword ptr [rsp+60]
    sub eax,dword ptr [rsp+52]
    mov g_status_height,eax

    ; Right-aligned status parts, scaled with the DPI.
IFDEF FAMILYCODEPAD
    mov ecx,110
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r12d,ebx
    sub r12d,eax
    mov dword ptr [g_sb_edges+12],r12d
    ; Wider EOL and character parts so larger fonts do not ellipsize them.
    mov ecx,76
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    sub r12d,eax
    mov dword ptr [g_sb_edges+8],r12d
    mov ecx,96
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    sub r12d,eax
    mov dword ptr [g_sb_edges+4],r12d
    mov ecx,140
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    sub r12d,eax
    ; At narrow widths keep the cursor position and encoding readable.
    ; Repeated boundaries collapse the three middle parts without changing IDs.
    mov ecx,88
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    cmp r12d,eax
    jge short layout_status_ready
    mov r12d,ebx
    sub r12d,eax
    cmp r12d,eax
    jge short layout_status_compact
    mov r12d,ebx                    ; only room for the cursor position
layout_status_compact:
    mov dword ptr [g_sb_edges+4],r12d
    mov dword ptr [g_sb_edges+8],r12d
    mov dword ptr [g_sb_edges+12],r12d
layout_status_ready:
    mov dword ptr [g_sb_edges+0],r12d
    mov dword ptr [g_sb_edges+16],-1
    mov rcx,g_status_bar
    mov edx,SB_SETPARTS
    mov r8d,5
    lea r9,g_sb_edges
    call SendMessageW
ELSE
    mov ecx,110
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r12d,ebx
    sub r12d,eax
    mov dword ptr [g_sb_edges+8],r12d
    mov ecx,56
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    sub r12d,eax
    mov dword ptr [g_sb_edges+4],r12d
    mov ecx,110
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    sub r12d,eax
    mov dword ptr [g_sb_edges+0],r12d
    mov dword ptr [g_sb_edges+12],-1
    mov rcx,g_status_bar
    mov edx,SB_SETPARTS
    mov r8d,4
    lea r9,g_sb_edges
    call SendMessageW
ENDIF

    ; Generous fixed-width tabs leave room for an in-tab close glyph.
    mov ecx,168
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r12d,eax

    ; The + action remains pinned at the right edge; × lives in every tab.
    mov ecx,30
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r13d,eax                    ; tab action button width
    mov r14d,ebx
    sub r14d,eax
    sub r14d,6
    jns short layout_tab_width_ready
    xor r14d,r14d
layout_tab_width_ready:
    mov eax,g_tab_count
    imul eax,r12d
    add eax,6
    cmp eax,r14d
    jae short layout_tab_used_width_ready
    mov r14d,eax                     ; + follows the last visible tab
layout_tab_used_width_ready:
    mov rcx,g_tab_control
    xor edx,edx
    xor r8d,r8d
    mov r9d,r14d
    mov eax,g_tab_height
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    ; Size items only after growing the strip, otherwise the control scrolls
    ; its newly selected tab and can keep earlier tabs unnecessarily hidden.
    mov eax,g_tab_height
    sub eax,2
    shl eax,16
    mov ecx,r12d
    and ecx,0FFFFh
    or eax,ecx
    mov rcx,g_tab_control
    mov edx,TCM_SETITEMSIZE
    xor r8d,r8d
    mov r9d,eax
    call SendMessageW
    mov rcx,g_tab_plus_button
    mov edx,r14d
    add edx,3
    mov r8d,3
    mov r9d,r13d
    mov eax,g_tab_height
    sub eax,6
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov edi,g_tab_height            ; running top edge
IFDEF FAMILYCODEPAD
    ; Keep the primary actions visible. Secondary actions stay in the menus
    ; when the client is too narrow to show a whole button.
    mov ecx,6
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r14d,eax                    ; DPI-scaled outer margin and button gap
    mov r12d,eax                    ; next button x
    xor r13d,r13d
layout_code_button:
    lea rax,CodeButtonWidths
    movzx ecx,byte ptr [rax+r13]
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r9d,ebx
    sub r9d,r14d
    sub r9d,r12d                    ; remaining width
    cmp r9d,eax
    jge short layout_code_width_ready
    cmp r13d,1
    jne short layout_code_hide_rest
    lea ecx,[r14*8]                 ; keep a compact language selector
    cmp r9d,ecx
    jl short layout_code_hide_rest
    mov eax,r9d
layout_code_width_ready:
    lea r10,g_code_run_button       ; four consecutive button HWNDs
    mov rcx,qword ptr [r10+r13*8]
    mov r9d,eax
    mov edx,r12d
    add r12d,eax
    add r12d,r14d
    lea r8d,[rdi+r14]
    mov eax,g_codebar_height
    sub eax,r14d
    sub eax,r14d
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    lea r10,g_code_run_button
    mov rcx,qword ptr [r10+r13*8]
    mov edx,8                       ; SW_SHOWNA
    call ShowWindow
    inc r13d
    cmp r13d,4
    jb layout_code_button
    mov g_toolbar_count,r13d
    jmp short layout_code_height
layout_code_hide_rest:
    mov g_toolbar_count,r13d
layout_code_hide_next:
    lea r10,g_code_run_button
    mov rcx,qword ptr [r10+r13*8]
    xor edx,edx                     ; SW_HIDE
    call ShowWindow
    inc r13d
    cmp r13d,4
    jb short layout_code_hide_next
layout_code_height:
    cmp r12d,r14d
    je short layout_code_done
    add edi,g_codebar_height
layout_code_done:
ENDIF
    mov r12d,g_search_height        ; bar row height

    cmp g_search_visible,FALSE
    je layout_replace_row
    mov ecx,64
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r13d,eax                    ; word-button width
    mov ecx,40
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r14d,eax                    ; case-button width
    mov ecx,96
    mov edx,g_dpi
    mov r8d,96
    call MulDiv                     ; find-button width
    mov r10d,ebx
    sub r10d,4
    sub r10d,r13d
    mov dword ptr [rsp+56],r10d     ; word x
    sub r10d,4
    sub r10d,r14d
    mov dword ptr [rsp+60],r10d     ; case x
    sub r10d,4
    sub r10d,eax
    mov dword ptr [rsp+64],r10d     ; find x
    mov dword ptr [rsp+68],eax      ; find width
    mov eax,dword ptr [rsp+64]
    sub eax,8
    jns layout_find_width_ok
    xor eax,eax
layout_find_width_ok:
    mov r9d,eax
    mov rcx,g_search_editor
    mov edx,4
    mov r8d,edi
    add r8d,4
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_search_button
    mov edx,dword ptr [rsp+64]
    mov r8d,edi
    add r8d,4
    mov r9d,dword ptr [rsp+68]
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_case_button
    mov edx,dword ptr [rsp+60]
    mov r8d,edi
    add r8d,4
    mov r9d,r14d
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_word_button
    mov edx,dword ptr [rsp+56]
    mov r8d,edi
    add r8d,4
    mov r9d,r13d
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    add edi,r12d

layout_replace_row:
    cmp g_replace_visible,FALSE
    je layout_goto_row
    mov ecx,110
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r13d,eax                    ; replace-all width
    mov ecx,96
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r14d,eax                    ; replace width
    mov r10d,ebx
    sub r10d,4
    sub r10d,r13d
    mov dword ptr [rsp+56],r10d     ; replace-all x
    sub r10d,4
    sub r10d,r14d
    mov dword ptr [rsp+60],r10d     ; replace x
    mov eax,r10d
    sub eax,8
    jns layout_replace_width_ok
    xor eax,eax
layout_replace_width_ok:
    mov r9d,eax
    mov rcx,g_replace_editor
    mov edx,4
    mov r8d,edi
    add r8d,4
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_replace_button
    mov edx,dword ptr [rsp+60]
    mov r8d,edi
    add r8d,4
    mov r9d,r14d
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_replace_all_button
    mov edx,dword ptr [rsp+56]
    mov r8d,edi
    add r8d,4
    mov r9d,r13d
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    add edi,r12d

layout_goto_row:
    cmp g_goto_visible,FALSE
    je layout_editor
    mov ecx,160
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r13d,eax                    ; goto edit width
    mov ecx,64
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r14d,eax                    ; go button width
    mov rcx,g_goto_editor
    mov edx,4
    mov r8d,edi
    add r8d,4
    mov r9d,r13d
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_goto_button
    lea edx,[r13+8]
    mov r8d,edi
    add r8d,4
    mov r9d,r14d
    mov eax,r12d
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    add edi,r12d

layout_editor:
    mov eax,esi
    sub eax,edi
    sub eax,g_status_height
    jns layout_editor_ok
    xor eax,eax
layout_editor_ok:
IFDEF FAMILYCODEPAD
    ; The line-number gutter borrows the left edge of the editor band. Width
    ; follows the font so four to five digits stay visible at any DPI.
    mov r14d,eax                    ; editor band height
    xor r12d,r12d                   ; gutter width is zero while hidden
    cmp g_gutter_visible,FALSE
    je layout_gutter_ready
    mov ecx,g_font_pt
    lea ecx,[rcx*4+10]
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov r12d,eax
layout_gutter_ready:
    mov g_gutter_width,r12d
    cmp g_gutter,0
    je layout_gutter_moved
    mov rcx,g_gutter
    xor edx,edx
    mov r8d,edi
    mov r9d,r12d
    mov dword ptr [rsp+32],r14d
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
layout_gutter_moved:
    mov eax,ebx
    sub eax,r12d
    jns layout_editor_width_ok
    xor eax,eax
layout_editor_width_ok:
    mov rcx,g_editor
    mov edx,r12d
    mov r8d,edi
    mov r9d,eax
    mov dword ptr [rsp+32],r14d
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
ELSE
    mov rcx,g_editor
    xor edx,edx
    mov r8d,edi
    mov r9d,ebx
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
ENDIF
    add rsp,72
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
LayoutTabbedChildren ENDP

ShowSearchBar PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,576
    .allocstack 576
    .endprolog

    ; Seed the query with a short single-line selection.
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov eax,dword ptr [rsp+44]
    sub eax,dword ptr [rsp+40]
    jle search_seed_done
    cmp eax,255
    ja search_seed_done
    mov ebx,eax
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    lea rdx,[rsp+48]
    mov ecx,ebx
search_seed_scan:
    test ecx,ecx
    jz search_seed_apply
    movzx eax,word ptr [rdx]
    cmp eax,0Dh
    je search_seed_done
    cmp eax,0Ah
    je search_seed_done
    add rdx,2
    dec ecx
    jmp search_seed_scan
search_seed_apply:
    mov rcx,g_search_editor
    lea rdx,[rsp+48]
    call SetWindowTextW
search_seed_done:
    mov g_search_visible,TRUE
    mov rcx,g_search_editor
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_search_button
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_case_button
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_word_button
    mov edx,SW_SHOW
    call ShowWindow
    call FamilyRelayout
    mov rcx,g_search_editor
    call SetFocus
    mov rcx,g_search_editor
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendMessageW
    add rsp,576
    pop rbx
    ret
ShowSearchBar ENDP

ShowReplaceBar PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    call ShowSearchBar
    mov g_replace_visible,TRUE
    mov rcx,g_replace_editor
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_replace_button
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_replace_all_button
    mov edx,SW_SHOW
    call ShowWindow
    call FamilyRelayout
    mov rcx,g_search_editor
    call GetWindowTextLengthW
    test eax,eax
    jz show_replace_done
    mov rcx,g_replace_editor
    call SetFocus
    mov rcx,g_replace_editor
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendMessageW
show_replace_done:
    add rsp,40
    ret
ShowReplaceBar ENDP

ShowGotoBar PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    mov g_goto_visible,TRUE
    mov rcx,g_goto_editor
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_goto_button
    mov edx,SW_SHOW
    call ShowWindow
    call FamilyRelayout
    mov rcx,g_goto_editor
    call SetFocus
    mov rcx,g_goto_editor
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendMessageW
    add rsp,40
    ret
ShowGotoBar ENDP

HideAllBars PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
IFDEF FAMILYCODEPAD
    ; Esc is also the exit for occurrence highlighting.
    call ClearHighlights
ENDIF
    mov g_search_visible,FALSE
    mov g_replace_visible,FALSE
    mov g_goto_visible,FALSE
    mov rcx,g_search_editor
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_search_button
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_case_button
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_word_button
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_replace_editor
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_replace_button
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_replace_all_button
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_goto_editor
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_goto_button
    mov edx,SW_HIDE
    call ShowWindow
    call FamilyRelayout
    call FocusEditor
    add rsp,40
    ret
HideAllBars ENDP

FindMatch PROC FRAME                    ; ECX = keep focus, EDX = FR_DOWN or 0
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,72
    .allocstack 72
    .endprolog

    mov ebx,ecx
    mov esi,edx
    mov rcx,g_search_editor
    lea rdx,g_find_text
    mov r8d,260
    call GetWindowTextW
    test eax,eax
    jnz find_have_query
    call ShowSearchBar
    xor eax,eax
    jmp find_family_done
find_have_query:
    mov rcx,g_case_button
    mov edx,BM_GETCHECK
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    cmp eax,BST_CHECKED
    jne find_case_ready
    or esi,FR_MATCHCASE
find_case_ready:
    mov rcx,g_word_button
    mov edx,BM_GETCHECK
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    cmp eax,BST_CHECKED
    jne find_word_ready
    or esi,FR_WHOLEWORD
find_word_ready:
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    lea rax,g_find_text
    mov qword ptr [g_findtextex+8],rax
    test esi,FR_DOWN
    jz short find_backward_range
    mov eax,dword ptr [rsp+52]
    mov dword ptr [g_findtextex+0],eax
    mov dword ptr [g_findtextex+4],-1
    jmp short find_initial_range
find_backward_range:
    mov eax,dword ptr [rsp+48]
    mov dword ptr [g_findtextex+0],eax
    mov dword ptr [g_findtextex+4],0
find_initial_range:
    mov edx,EM_FINDTEXTEXW
    mov r8,rsi
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    jne find_family_select
    test esi,FR_DOWN
    jz short find_backward_wrap
    cmp dword ptr [rsp+52],0
    je find_family_missing          ; the whole document was already searched
    mov dword ptr [g_findtextex+0],0
    mov dword ptr [g_findtextex+4],-1
    jmp short find_wrapped_range
find_backward_wrap:
    ; Get the length in RichEdit character positions (one unit per CR).
    mov dword ptr [rsp+56],GTL_NUMCHARS
    mov dword ptr [rsp+60],1200
    mov edx,EM_GETTEXTLENGTHEX
    lea r8,[rsp+56]
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,dword ptr [rsp+48]
    je find_family_missing
    mov dword ptr [g_findtextex+0],eax
find_wrapped_range:
    mov edx,EM_FINDTEXTEXW
    mov r8,rsi
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    jne find_family_select
find_family_missing:
    mov ecx,30h
    call MessageBeep
    xor ecx,ecx
    lea rdx,sNotFound
    call StatusSetPart
    xor eax,eax
    jmp find_family_done
find_family_select:
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_findtextex+16
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    test ebx,ebx
    jnz find_family_refresh
    call FocusEditor
find_family_refresh:
    call StatusRefresh
    mov eax,TRUE
find_family_done:
    add rsp,72
    pop rsi
    pop rbx
    ret
FindMatch ENDP

ReplaceOne PROC FRAME                   ; ecx = TRUE keeps focus where it is
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,592
    .allocstack 592
    .endprolog

    mov edi,ecx
    mov rcx,g_search_editor
    lea rdx,g_find_text
    mov r8d,260
    call GetWindowTextW
    mov ebx,eax
    test eax,eax
    jnz replace_have_query
    call ShowReplaceBar
    jmp replace_one_done
replace_have_query:
    mov rcx,g_replace_editor
    lea rdx,g_replace_text
    mov r8d,260
    call GetWindowTextW
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov eax,dword ptr [rsp+52]
    sub eax,dword ptr [rsp+48]
    cmp eax,ebx
    jne replace_seek_next
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    lea r9,[rsp+64]
    call SendEditorMessage
    mov rcx,g_case_button
    mov edx,BM_GETCHECK
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    xor esi,esi                     ; ignore-case flag for the equality probe
    cmp eax,BST_CHECKED
    je replace_compare
    mov esi,TRUE
replace_compare:
    mov ecx,FIND_FROMSTART
    lea rdx,[rsp+64]
    mov r8d,ebx
    lea r9,g_find_text
    mov eax,ebx
    mov qword ptr [rsp+32],rax
    mov qword ptr [rsp+40],rsi
    call FindStringOrdinal
    test eax,eax
    jnz replace_seek_next           ; selection is not the query
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_replace_text
    call SendEditorMessage
replace_seek_next:
    mov ecx,edi
    mov edx,FR_DOWN
    call FindMatch
replace_one_done:
    add rsp,592
    pop rdi
    pop rsi
    pop rbx
    ret
ReplaceOne ENDP

ReplaceAll PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,32                      ; five pushes align RSP; reserve shadow space
    .allocstack 32
    .endprolog

    mov rcx,g_search_editor
    lea rdx,g_find_text
    mov r8d,260
    call GetWindowTextW
    mov ebx,eax
    test eax,eax
    jnz replace_all_query
    call ShowReplaceBar
    jmp replace_all_done
replace_all_query:
    mov rcx,g_replace_editor
    lea rdx,g_replace_text
    mov r8d,260
    call GetWindowTextW
    mov esi,eax                     ; replacement length
    mov edi,FR_DOWN
    mov rcx,g_case_button
    mov edx,BM_GETCHECK
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    cmp eax,BST_CHECKED
    jne replace_all_case_done
    or edi,FR_MATCHCASE
replace_all_case_done:
    mov rcx,g_word_button
    mov edx,BM_GETCHECK
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    cmp eax,BST_CHECKED
    jne replace_all_flags_done
    or edi,FR_WHOLEWORD
replace_all_flags_done:
    mov edx,WM_SETREDRAW
    call SendEditorCommand
    xor r12d,r12d                   ; scan position
    xor r13d,r13d                   ; replacement count
replace_all_loop:
    mov dword ptr [g_findtextex+0],r12d
    mov dword ptr [g_findtextex+4],-1
    lea rax,g_find_text
    mov qword ptr [g_findtextex+8],rax
    mov edx,EM_FINDTEXTEXW
    mov r8,rdi
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    je replace_all_finish
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_findtextex+16
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_replace_text
    call SendEditorMessage
    mov r12d,dword ptr [g_findtextex+16]
    add r12d,esi
    inc r13d
    jmp replace_all_loop
replace_all_finish:
    mov edx,WM_SETREDRAW
    mov r8d,TRUE
    xor r9d,r9d
    call SendEditorMessage
    mov rcx,g_editor
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    call StatusRefresh
    lea rcx,g_status_line
    lea rdx,sReplacedFmt
    mov r8d,r13d
    call wsprintfW
    xor ecx,ecx
    lea rdx,g_status_line
    call StatusSetPart
    test r13d,r13d
    jnz replace_all_done
    mov ecx,30h
    call MessageBeep
replace_all_done:
    add rsp,32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
ReplaceAll ENDP

GotoLine PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,96
    .allocstack 96
    .endprolog

    mov rcx,g_goto_editor
    lea rdx,[rsp+48]
    mov r8d,16
    call GetWindowTextW
    test eax,eax
    jz goto_beep
    lea rdx,[rsp+48]
    xor eax,eax
goto_parse:
    movzx ecx,word ptr [rdx]
    test ecx,ecx
    jz goto_parsed
    sub ecx,'0'
    cmp ecx,9
    ja goto_beep
    imul eax,eax,10
    add eax,ecx
    cmp eax,00FFFFFFh
    jbe goto_parse_next
    mov eax,00FFFFFFh
goto_parse_next:
    add rdx,2
    jmp goto_parse
goto_parsed:
    test eax,eax
    jz goto_beep
    dec eax
    mov ebx,eax
    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    cmp ebx,eax
    jb goto_line_ok
    mov ebx,eax
    dec ebx
goto_line_ok:
    mov edx,EM_LINEINDEX
    mov r8d,ebx
    xor r9d,r9d
    call SendEditorMessage
    test eax,eax
    jns goto_have_char
    xor eax,eax
goto_have_char:
    mov edx,EM_SETSEL
    mov r8d,eax
    mov r9d,eax
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    mov g_goto_visible,FALSE
    mov rcx,g_goto_editor
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_goto_button
    mov edx,SW_HIDE
    call ShowWindow
    call FamilyRelayout
    call FocusEditor
    call StatusRefresh
    jmp goto_done
goto_beep:
    mov ecx,30h
    call MessageBeep
goto_done:
    add rsp,96
    pop rbx
    ret
GotoLine ENDP

InsertDateTime PROC FRAME
    sub rsp,152
    .allocstack 152
    .endprolog
    lea rcx,[rsp+56]
    call GetLocalTime
    lea rcx,[rsp+72]
    lea rdx,sDateFmt
    movzx r8d,word ptr [rsp+56]     ; year
    movzx r9d,word ptr [rsp+58]     ; month
    movzx eax,word ptr [rsp+62]     ; day
    mov qword ptr [rsp+32],rax
    movzx eax,word ptr [rsp+64]     ; hour
    mov qword ptr [rsp+40],rax
    movzx eax,word ptr [rsp+66]     ; minute
    mov qword ptr [rsp+48],rax
    call wsprintfW
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,[rsp+72]
    call SendEditorMessage
    call FocusEditor
    add rsp,152
    ret
InsertDateTime ENDP

ToggleTopmost PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    xor g_topmost,TRUE
    mov rcx,g_main
    mov rdx,HWND_NOTOPMOST
    cmp g_topmost,FALSE
    je topmost_apply
    mov rdx,HWND_TOPMOST
topmost_apply:
    xor r8d,r8d
    xor r9d,r9d
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],SWP_NOSIZE_NOMOVE
    call SetWindowPos
    mov rcx,g_view_menu
    mov edx,ID_TOPMOST
    mov r8d,MF_BYCOMMAND
    cmp g_topmost,FALSE
    je topmost_uncheck
    or r8d,MF_CHECKED
    jmp topmost_check
topmost_uncheck:
    or r8d,MF_UNCHECKED
topmost_check:
    call CheckMenuItem
    add rsp,56
    ret
ToggleTopmost ENDP

ToggleWrap PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_wrap,TRUE
    mov rcx,g_editor
    mov edx,EM_SETTARGETDEVICE
    xor r8d,r8d
    mov r9d,1
    cmp g_wrap,FALSE
    je wrap_apply
    xor r9d,r9d
wrap_apply:
    call SendMessageW
    mov rcx,g_view_menu
    mov edx,ID_WRAP
    mov r8d,MF_BYCOMMAND
    cmp g_wrap,FALSE
    je wrap_uncheck
    or r8d,MF_CHECKED
    jmp wrap_check
wrap_uncheck:
    or r8d,MF_UNCHECKED
wrap_check:
    call CheckMenuItem
    add rsp,40
    ret
ToggleWrap ENDP

SetEncodingMode PROC FRAME              ; ecx = new encoding index
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp ecx,g_encoding
    je enc_mode_refresh
    mov g_encoding,ecx
    mov g_dirty,TRUE
    mov eax,g_tab_active
    lea rdx,g_tab_dirty
    mov dword ptr [rdx+rax*4],TRUE
    call UpdateTitle
enc_mode_refresh:
    call UpdateEncodingMenu
    call SyncActiveMetadata
    call StatusRefresh
    add rsp,40
    ret
SetEncodingMode ENDP

SetEolMode PROC FRAME                   ; ecx = new line-ending index
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp ecx,g_eol
    je eol_mode_refresh
    mov g_eol,ecx
    mov g_dirty,TRUE
    mov eax,g_tab_active
    lea rdx,g_tab_dirty
    mov dword ptr [rdx+rax*4],TRUE
    call UpdateTitle
eol_mode_refresh:
    call UpdateEolMenu
    call SyncActiveMetadata
    call StatusRefresh
    add rsp,40
    ret
SetEolMode ENDP

; Return EAX = current-line start, EDX = next-line start/document end and
; R8D = content end (excluding the line break). All values are RichEdit CPs.
GetCurrentLineBounds PROC FRAME
    sub rsp,72
    .allocstack 72
    .endprolog
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov r9d,dword ptr [rsp+48]
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendEditorMessage
    mov dword ptr [rsp+64],eax       ; line index
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    mov dword ptr [rsp+56],eax       ; line start
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    add eax,dword ptr [rsp+56]
    mov dword ptr [rsp+60],eax       ; content end
    mov eax,dword ptr [rsp+64]
    inc eax
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    test eax,eax
    jns short line_bounds_next_ready
    mov rcx,g_editor
    call GetWindowTextLengthW
line_bounds_next_ready:
    mov edx,eax
    mov eax,dword ptr [rsp+56]
    mov r8d,dword ptr [rsp+60]
    add rsp,72
    ret
GetCurrentLineBounds ENDP

SelectCurrentLine PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    call GetCurrentLineBounds
    mov dword ptr [g_textrange+0],eax
    mov dword ptr [g_textrange+4],r8d
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    call StatusRefresh
    add rsp,40
    ret
SelectCurrentLine ENDP

DuplicateCurrentLine PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,40
    .allocstack 40
    .endprolog
    call GetCurrentLineBounds
    mov ebx,eax                     ; source start
    mov esi,edx                     ; insertion / next-line start
    mov edi,r8d                     ; content end
    mov eax,esi
    sub eax,ebx
    mov r8,rax
    shl r8,2                        ; room for CRLF expansion by RichEdit
    add r8,16
    call AllocateBuffer
    mov r12,rax
    test rax,rax
    jz duplicate_memory_error
    mov dword ptr [g_textrange+0],ebx
    mov dword ptr [g_textrange+4],esi
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov r9,r12
    cmp esi,edi
    jne short duplicate_capture
    mov word ptr [r12+0],13
    mov word ptr [r12+2],10
    lea r9,[r12+4]
duplicate_capture:
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    call SendEditorMessage
    mov dword ptr [g_textrange+0],esi
    mov dword ptr [g_textrange+4],esi
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,r12
    call SendEditorMessage
    jmp short duplicate_free
duplicate_memory_error:
    call ReportMemoryError
    jmp short duplicate_done
duplicate_free:
    mov r8,r12
    call FreeBuffer
    call StatusRefresh
duplicate_done:
    add rsp,40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
DuplicateCurrentLine ENDP

DeleteCurrentLine PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    call GetCurrentLineBounds
    cmp edx,r8d
    jne short delete_line_range_ready
    test eax,eax
    jz short delete_line_range_ready
    dec eax                          ; include the preceding line break on last line
delete_line_range_ready:
    mov dword ptr [g_textrange+0],eax
    mov dword ptr [g_textrange+4],edx
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendEditorMessage
    call StatusRefresh
    add rsp,40
    ret
DeleteCurrentLine ENDP

TransformSelectionCase PROC FRAME       ; ECX = TRUE for upper, FALSE for lower
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,ecx
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov esi,dword ptr [g_textrange+4]
    sub esi,dword ptr [g_textrange+0]
    jle transform_case_beep
    mov eax,esi
    mov r8,rax
    shl r8,2
    add r8,4
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz transform_case_memory
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    mov r9,rdi
    call SendEditorMessage
    mov edx,eax
    mov rcx,rdi
    test ebx,ebx
    jz short transform_lower
    call CharUpperBuffW
    jmp short transform_apply
transform_lower:
    call CharLowerBuffW
transform_apply:
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rdi
    call SendEditorMessage
    mov r8,rdi
    call FreeBuffer
    call StatusRefresh
    jmp short transform_case_done
transform_case_memory:
    call ReportMemoryError
    jmp short transform_case_done
transform_case_beep:
    mov ecx,30h
    call MessageBeep
transform_case_done:
    add rsp,32
    pop rdi
    pop rsi
    pop rbx
    ret
TransformSelectionCase ENDP

ChangeIndentation PROC FRAME             ; ECX = TRUE indent, FALSE unindent
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,40
    .allocstack 40
    .endprolog
    mov r12d,ecx
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov ebx,dword ptr [g_textrange+0]
    mov esi,dword ptr [g_textrange+4]
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendEditorMessage
    mov ebx,eax                     ; first line
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,esi
    call SendEditorMessage
    mov edi,eax                     ; last line
    cmp esi,dword ptr [g_textrange+0]
    je short indentation_loop
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,esi
    jne short indentation_loop
    dec edi                         ; selection ends at start of the next line
indentation_loop:
    cmp edi,ebx
    jl indentation_done
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendEditorMessage
    mov esi,eax                     ; current line start
    test r12d,r12d
    jz indentation_remove
    mov dword ptr [g_textrange+0],esi
    mov dword ptr [g_textrange+4],esi
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sTabChar
    call SendEditorMessage
    jmp indentation_next
indentation_remove:
    mov edx,EM_LINELENGTH
    mov r8d,esi
    xor r9d,r9d
    call SendEditorMessage
    test eax,eax
    jz indentation_next
    cmp eax,4
    jbe short indentation_probe_size
    mov eax,4
indentation_probe_size:
    mov dword ptr [g_textrange+0],esi
    add eax,esi
    mov dword ptr [g_textrange+4],eax
    lea rax,g_line_probe
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    xor ecx,ecx
    cmp word ptr [g_line_probe],9
    jne short indentation_count_spaces
    mov ecx,1
    jmp short indentation_delete
indentation_count_spaces:
    lea rax,g_line_probe
    cmp ecx,4
    jae short indentation_delete
    cmp word ptr [rax+rcx*2],' '
    jne short indentation_delete
    inc ecx
    jmp short indentation_count_spaces
indentation_delete:
    test ecx,ecx
    jz indentation_next
    mov dword ptr [g_textrange+0],esi
    lea eax,[rsi+rcx]
    mov dword ptr [g_textrange+4],eax
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendEditorMessage
indentation_next:
    dec edi
    jmp indentation_loop
indentation_done:
    call FocusEditor
    call StatusRefresh
    add rsp,40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
ChangeIndentation ENDP

; ECX = line index. Returns EAX = indentation length, EDX = comment flag,
; R8D = line start and R9D = nonblank flag. The first 258 characters are cached.
ProbeLineComment PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    mov dword ptr [rsp+48],ecx
    mov edx,EM_LINEINDEX
    mov r8d,dword ptr [rsp+48]
    xor r9d,r9d
    call SendEditorMessage
    mov dword ptr [rsp+40],eax
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,258
    jbe short comment_probe_length_ready
    mov eax,258
comment_probe_length_ready:
    mov dword ptr [rsp+44],eax
    mov word ptr [g_indent_source],0
    mov ecx,dword ptr [rsp+40]
    mov dword ptr [g_textrange+0],ecx
    add eax,ecx
    mov dword ptr [g_textrange+4],eax
    lea rax,g_indent_source
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    xor ecx,ecx
    lea r10,g_indent_source
comment_probe_indent:
    cmp ecx,dword ptr [rsp+44]
    jae short comment_probe_plain
    movzx eax,word ptr [r10+rcx*2]
    cmp eax,' '
    je short comment_probe_indent_next
    cmp eax,9
    jne short comment_probe_marker
comment_probe_indent_next:
    inc ecx
    jmp short comment_probe_indent
comment_probe_marker:
    mov eax,dword ptr [rsp+44]
    sub eax,ecx
IFDEF FAMILYCODEPAD
    cmp eax,g_comment_marker_len
    jb short comment_probe_plain
    mov rdx,g_comment_prefix_ptr
    movzx edx,word ptr [rdx]
    cmp word ptr [r10+rcx*2],dx
    jne short comment_probe_plain
    cmp g_comment_marker_len,1
    je short comment_probe_found
    mov rdx,g_comment_prefix_ptr
    movzx edx,word ptr [rdx+2]
    cmp word ptr [r10+rcx*2+2],dx
    jne short comment_probe_plain
comment_probe_found:
ELSE
    cmp eax,2
    jb short comment_probe_plain
    cmp word ptr [r10+rcx*2],'/'
    jne short comment_probe_plain
    cmp word ptr [r10+rcx*2+2],'/'
    jne short comment_probe_plain
ENDIF
    mov eax,ecx
    mov edx,TRUE
    mov r8d,dword ptr [rsp+40]
    mov r9d,TRUE
    jmp short comment_probe_done
comment_probe_plain:
    mov eax,ecx
    xor edx,edx
    mov r8d,dword ptr [rsp+40]
    xor r9d,r9d
    cmp ecx,dword ptr [rsp+44]
    jae short comment_probe_done
    mov r9d,TRUE
comment_probe_done:
    add rsp,56
    ret
ProbeLineComment ENDP

ToggleLineComment PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,32
    .allocstack 32
    .endprolog
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov ebx,dword ptr [g_textrange+0]
    mov esi,dword ptr [g_textrange+4]
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendEditorMessage
    mov ebx,eax
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,esi
    call SendEditorMessage
    mov edi,eax
    cmp esi,dword ptr [g_textrange+0]
    je short comment_first_pass
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,esi
    jne short comment_first_pass
    dec edi
comment_first_pass:
    mov r12d,TRUE                   ; uncomment only when every line is commented
    mov esi,ebx
comment_probe_loop:
    cmp esi,edi
    jg short comment_apply_start
    mov ecx,esi
    call ProbeLineComment
    test r9d,r9d
    jz short comment_probe_next
    test edx,edx
    jnz short comment_probe_next
    xor r12d,r12d
comment_probe_next:
    inc esi
    jmp short comment_probe_loop
comment_apply_start:
    mov esi,edi
comment_apply_loop:
    cmp esi,ebx
    jl comment_apply_done
    mov ecx,esi
    call ProbeLineComment
    test r9d,r9d
    jz comment_apply_next
    mov r13d,eax                    ; indentation offset
    add r8d,eax                     ; insertion/removal CP
    mov dword ptr [g_textrange+0],r8d
    mov dword ptr [g_textrange+4],r8d
    test r12d,r12d
    jz short comment_insert
    mov eax,r8d
IFDEF FAMILYCODEPAD
    add eax,g_comment_marker_len
ELSE
    add eax,2
ENDIF
    lea r10,g_indent_source
IFDEF FAMILYCODEPAD
    mov ecx,r13d
    add ecx,g_comment_marker_len
    cmp word ptr [r10+rcx*2],' '
ELSE
    cmp word ptr [r10+r13*2+4],' '
ENDIF
    jne short comment_remove_range
    inc eax
comment_remove_range:
    mov dword ptr [g_textrange+4],eax
comment_insert:
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    test r12d,r12d
    jnz short comment_replace
IFDEF FAMILYCODEPAD
    mov r9,g_comment_prefix_ptr
ELSE
    lea r9,sCommentPrefix
ENDIF
comment_replace:
    call SendMessageW
comment_apply_next:
    dec esi
    jmp comment_apply_loop
comment_apply_done:
    call FocusEditor
    call StatusRefresh
    add rsp,32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
ToggleLineComment ENDP

JoinCurrentLine PROC FRAME
    sub rsp,72
    .allocstack 72
    .endprolog
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov r9d,dword ptr [rsp+48]
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendEditorMessage
    mov dword ptr [rsp+56],eax       ; current line
    inc eax
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    test eax,eax
    js join_line_beep
    mov dword ptr [rsp+64],eax       ; next line start
    mov edx,EM_LINEINDEX
    mov r8d,dword ptr [rsp+56]
    xor r9d,r9d
    call SendEditorMessage
    mov dword ptr [rsp+60],eax       ; current line start
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    add eax,dword ptr [rsp+60]
    mov r8d,eax                      ; current content end
    mov r9d,dword ptr [rsp+64]
    mov edx,EM_SETSEL
    call SendEditorMessage
    mov edx,WM_CLEAR
    call SendEditorCommand
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sSingleSpace
    call SendEditorMessage
    call FocusEditor
    call StatusRefresh
    jmp short join_line_done
join_line_beep:
    mov ecx,30h
    call MessageBeep
join_line_done:
    add rsp,72
    ret
JoinCurrentLine ENDP

DeleteToLineBoundary PROC FRAME         ; ECX = FALSE start, TRUE end
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov ebx,ecx
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov esi,dword ptr [rsp+48]
    mov r9d,esi
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendEditorMessage
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    mov dword ptr [rsp+52],eax       ; current line start
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    add eax,dword ptr [rsp+52]       ; current content end
    test ebx,ebx
    jnz short delete_boundary_end
    mov r8d,dword ptr [rsp+52]
    mov r9d,esi
    jmp short delete_boundary_range_ready
delete_boundary_end:
    mov r8d,esi
    mov r9d,eax
delete_boundary_range_ready:
    cmp r8d,r9d
    je short delete_boundary_beep
    mov edx,EM_SETSEL
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendEditorMessage
    call FocusEditor
    call StatusRefresh
    jmp short delete_boundary_done
delete_boundary_beep:
    mov ecx,30h
    call MessageBeep
delete_boundary_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
DeleteToLineBoundary ENDP

GetCharAtCp PROC FRAME                  ; ECX = RichEdit CP, EAX = UTF-16 unit
    sub rsp,56
    .allocstack 56
    .endprolog
    test ecx,ecx
    js short get_char_empty
    mov dword ptr [rsp+48],ecx
    mov dword ptr [g_textrange+0],ecx
    inc ecx
    mov dword ptr [g_textrange+4],ecx
    lea rax,g_line_probe
    mov qword ptr [g_textrange+8],rax
    mov word ptr [g_line_probe],0
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    test eax,eax
    jle short get_char_empty
    movzx eax,word ptr [g_line_probe]
    jmp short get_char_done
get_char_empty:
    xor eax,eax
get_char_done:
    add rsp,56
    ret
GetCharAtCp ENDP

MatchBrace PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    sub rsp,40
    .allocstack 40
    .endprolog
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov ebx,dword ptr [g_textrange+0]
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov r14d,eax
    xor r13d,r13d                  ; first probe is at caret, second is before it
match_brace_probe:
    mov ecx,ebx
    call GetCharAtCp
    cmp eax,'('
    je short match_open_paren
    cmp eax,'{'
    je short match_open_curly
    cmp eax,'['
    je short match_open_square
    cmp eax,')'
    je short match_close_paren
    cmp eax,'}'
    je short match_close_curly
    cmp eax,']'
    je short match_close_square
    test r13d,r13d
    jnz match_brace_fail
    mov r13d,TRUE
    dec ebx
    js match_brace_fail
    jmp short match_brace_probe
match_open_paren:
    mov esi,'('
    mov edi,')'
    mov r12d,1
    jmp short match_brace_scan_start
match_open_curly:
    mov esi,'{'
    mov edi,'}'
    mov r12d,1
    jmp short match_brace_scan_start
match_open_square:
    mov esi,'['
    mov edi,']'
    mov r12d,1
    jmp short match_brace_scan_start
match_close_paren:
    mov esi,')'
    mov edi,'('
    mov r12d,-1
    jmp short match_brace_scan_start
match_close_curly:
    mov esi,'}'
    mov edi,'{'
    mov r12d,-1
    jmp short match_brace_scan_start
match_close_square:
    mov esi,']'
    mov edi,'['
    mov r12d,-1
match_brace_scan_start:
    mov r13d,1
    add ebx,r12d
match_brace_scan:
    test ebx,ebx
    js short match_brace_fail
    cmp ebx,r14d
    jae short match_brace_fail
    mov ecx,ebx
    call GetCharAtCp
    cmp eax,esi
    jne short match_brace_maybe_close
    inc r13d
    jmp short match_brace_next
match_brace_maybe_close:
    cmp eax,edi
    jne short match_brace_next
    dec r13d
    jz short match_brace_found
match_brace_next:
    add ebx,r12d
    jmp short match_brace_scan
match_brace_found:
    lea eax,[rbx+1]
    mov r8d,ebx
    mov r9d,eax
    mov edx,EM_SETSEL
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    call FocusEditor
    call StatusRefresh
    jmp short match_brace_done
match_brace_fail:
    mov ecx,30h
    call MessageBeep
    xor ecx,ecx
    lea rdx,sNoMatchingBrace
    call StatusSetPart
match_brace_done:
    add rsp,40
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
MatchBrace ENDP

MoveCurrentLine PROC FRAME              ; ECX = -1 up, +1 down
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,48
    .allocstack 48
    .endprolog
    mov dword ptr [rsp+40],ecx       ; direction
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov r9d,dword ptr [g_textrange+0]
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendEditorMessage
    mov r14d,eax                     ; current / first line
    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    mov r13d,eax
    cmp dword ptr [rsp+40],0
    jg short move_line_down_bounds
    test r14d,r14d
    jz move_line_beep
    mov r15d,r14d                    ; second line is current
    dec r14d                         ; first line is previous
    jmp short move_line_query
move_line_down_bounds:
    lea eax,[r14d+1]
    cmp eax,r13d
    jae move_line_beep
    mov r15d,eax                     ; second line is next
move_line_query:
    mov edx,EM_LINEINDEX
    mov r8d,r14d
    xor r9d,r9d
    call SendEditorMessage
    mov ebx,eax                      ; first start
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    mov esi,eax                      ; first content length
    mov edx,EM_LINEINDEX
    mov r8d,r15d
    xor r9d,r9d
    call SendEditorMessage
    mov edi,eax                      ; second start
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    mov r12d,eax                     ; second content length
    mov eax,r15d
    inc eax
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    test eax,eax
    jns short move_line_end_ready
    mov eax,edi
    add eax,r12d                    ; internal CP end of a final second line
move_line_end_ready:
    mov r13d,eax                     ; combined replacement end
    mov dword ptr [rsp+44],FALSE
    mov ecx,edi
    add ecx,r12d
    cmp r13d,ecx
    jle short move_line_trailing_ready
    mov dword ptr [rsp+44],TRUE      ; preserve break after the second line
move_line_trailing_ready:
    mov eax,esi
    add eax,r12d
    add eax,8
    mov r8d,eax
    shl r8,1
    call AllocateBuffer
    mov r14,rax
    test rax,rax
    jz move_line_memory_error

    ; Compose second + CRLF + first (+ CRLF when the range had a tail break).
    mov eax,edi
    add eax,r12d
    mov r8d,edi
    mov r9d,eax
    mov edx,EM_SETSEL
    call SendEditorMessage
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    mov r9,r14
    call SendEditorMessage
    mov dword ptr [rsp+32],eax       ; second line's actual character count
    mov r15d,eax
    mov word ptr [r14+r15*2],13
    mov word ptr [r14+r15*2+2],10
    add r15d,2
    mov eax,ebx
    add eax,esi
    mov r8d,ebx
    mov r9d,eax
    mov edx,EM_SETSEL
    call SendEditorMessage
    lea r9,[r14+r15*2]
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    call SendEditorMessage
    add r15d,eax
    cmp dword ptr [rsp+44],FALSE
    je short move_line_terminate
    mov word ptr [r14+r15*2],13
    mov word ptr [r14+r15*2+2],10
    add r15d,2
move_line_terminate:
    mov word ptr [r14+r15*2],0
    mov r8d,ebx
    mov r9d,r13d
    mov edx,EM_SETSEL
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,r14
    call SendEditorMessage

    mov eax,ebx
    cmp dword ptr [rsp+40],0
    jl short move_line_caret_ready
    add eax,dword ptr [rsp+32]
    inc eax                          ; internal RichEdit newline is one CP
move_line_caret_ready:
    mov r8d,eax
    mov r9d,eax
    mov edx,EM_SETSEL
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    mov r8,r14
    call FreeBuffer
    call FocusEditor
    call StatusRefresh
    jmp short move_line_done
move_line_memory_error:
    call ReportMemoryError
    jmp short move_line_done
move_line_beep:
    mov ecx,30h
    call MessageBeep
move_line_done:
    add rsp,48
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
MoveCurrentLine ENDP

TrimTrailingWhitespace PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,32
    .allocstack 32
    .endprolog
    xor r13d,r13d                   ; removed character count
    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    mov ebx,eax
    dec ebx
trim_line_loop:
    test ebx,ebx
    js trim_lines_done
    mov edx,EM_LINEINDEX
    mov r8d,ebx
    xor r9d,r9d
    call SendEditorMessage
    mov edi,eax
    mov edx,EM_LINELENGTH
    mov r8d,edi
    xor r9d,r9d
    call SendEditorMessage
    mov r12d,eax
    test eax,eax
    jz trim_line_next
    inc eax
    mov r8d,eax
    shl r8,1
    call AllocateBuffer
    mov rsi,rax
    test rax,rax
    jz trim_memory_error
    mov dword ptr [g_textrange+0],edi
    mov eax,r12d
    add eax,edi
    mov dword ptr [g_textrange+4],eax
    mov qword ptr [g_textrange+8],rsi
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov ecx,eax
    mov r12d,eax
trim_scan_tail:
    test ecx,ecx
    jz short trim_delete_range
    movzx edx,word ptr [rsi+rcx*2-2]
    cmp edx,' '
    je short trim_tail_char
    cmp edx,9
    jne short trim_delete_range
trim_tail_char:
    dec ecx
    jmp short trim_scan_tail
trim_delete_range:
    mov eax,r12d
    sub eax,ecx
    jz short trim_free_line
    add r13d,eax
    add ecx,edi
    mov dword ptr [g_textrange+0],ecx
    mov eax,edi
    add eax,r12d
    mov dword ptr [g_textrange+4],eax
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendEditorMessage
trim_free_line:
    mov r8,rsi
    call FreeBuffer
trim_line_next:
    dec ebx
    jmp trim_line_loop
trim_memory_error:
    call ReportMemoryError
trim_lines_done:
    lea rcx,g_status_line
    lea rdx,sTrimmedFmt
    mov r8d,r13d
    call wsprintfW
    xor ecx,ecx
    lea rdx,g_status_line
    call StatusSetPart
    call FocusEditor
    add rsp,32
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
TrimTrailingWhitespace ENDP

DocumentStatistics PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov ebx,eax
    inc eax
    mov r8d,eax
    shl r8,1
    call AllocateBuffer
    mov rsi,rax
    test rax,rax
    jz stats_memory_error
    mov rcx,g_editor
    mov rdx,rsi
    lea r8d,[rbx+1]
    call GetWindowTextW
    xor edi,edi                     ; words
    xor r12d,r12d                   ; inside a word
    xor ecx,ecx
stats_word_loop:
    cmp ecx,ebx
    jae short stats_words_done
    movzx eax,word ptr [rsi+rcx*2]
    cmp eax,' '
    jbe short stats_separator
    test r12d,r12d
    jnz short stats_word_next
    inc edi
    mov r12d,TRUE
    jmp short stats_word_next
stats_separator:
    xor r12d,r12d
stats_word_next:
    inc ecx
    jmp short stats_word_loop
stats_words_done:
    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    mov r13d,eax
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov r14d,dword ptr [g_textrange+4]
    sub r14d,dword ptr [g_textrange+0]
    lea rcx,g_stats_text
    lea rdx,sStatsFmt
    mov r8d,ebx
    mov r9d,edi
    mov dword ptr [rsp+32],r13d
    mov dword ptr [rsp+40],r14d
    call wsprintfW
    mov rcx,g_main
    lea rdx,g_stats_text
    lea r8,sStatsTitle
    mov r9d,MB_OK
    call MessageBoxW
    mov r8,rsi
    call FreeBuffer
    jmp short stats_done
stats_memory_error:
    call ReportMemoryError
stats_done:
    add rsp,56
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
DocumentStatistics ENDP

AutoIndentLine PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp g_auto_indent,FALSE
    je auto_indent_not_handled
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov ebx,dword ptr [g_textrange+0]
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendEditorMessage
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    mov edi,eax
    mov esi,ebx
    sub esi,edi
    cmp esi,255
    jbe short auto_indent_length_ready
    mov esi,255
auto_indent_length_ready:
    mov word ptr [g_indent_source],0
    mov dword ptr [g_textrange+0],edi
    lea eax,[rdi+rsi]
    mov dword ptr [g_textrange+4],eax
    lea rax,g_indent_source
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    lea r10,g_indent_source
    lea r11,g_indent_insert
    mov word ptr [r11+0],13
    mov word ptr [r11+2],10
    mov r12d,2
    xor ecx,ecx
auto_indent_copy_ws:
    cmp ecx,esi
    jae short auto_indent_scan_opener
    movzx eax,word ptr [r10+rcx*2]
    cmp eax,' '
    je short auto_indent_copy_char
    cmp eax,9
    jne short auto_indent_scan_opener
auto_indent_copy_char:
    mov word ptr [r11+r12*2],ax
    inc r12d
    inc ecx
    jmp short auto_indent_copy_ws
auto_indent_scan_opener:
    mov ecx,esi
auto_indent_scan_back:
    test ecx,ecx
    jz short auto_indent_terminate
    dec ecx
    movzx eax,word ptr [r10+rcx*2]
    cmp eax,' '
    jbe short auto_indent_scan_back
    cmp eax,'{'
    je short auto_indent_extra
    cmp eax,'['
    je short auto_indent_extra
    cmp eax,'('
    je short auto_indent_extra
    cmp eax,':'
    jne short auto_indent_terminate
auto_indent_extra:
    mov word ptr [r11+r12*2],9
    inc r12d
auto_indent_terminate:
    mov word ptr [r11+r12*2],0
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_indent_insert
    call SendEditorMessage
    mov eax,TRUE
    jmp short auto_indent_done
auto_indent_not_handled:
    xor eax,eax
auto_indent_done:
    add rsp,40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
AutoIndentLine ENDP

ReloadCurrent PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_path,0
    jne short reload_have_path
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
    xor eax,eax
    jmp short reload_done
reload_have_path:
    cmp g_dirty,FALSE
    je short reload_apply
    lea rdx,sReloadCurrentPrompt
    mov r9d,MB_YESNO or MB_ICONWARNING
    call EditorMessageBox
    cmp eax,IDYES
    jne short reload_cancel
reload_apply:
    lea rcx,g_path
    call LoadPath
    jmp short reload_done
reload_cancel:
    xor eax,eax
reload_done:
    add rsp,40
    ret
ReloadCurrent ENDP

CheckExternalChange PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    cmp g_reload_guard,FALSE
    jne external_done
    cmp word ptr g_path,0
    je external_done
    cmp g_file_time,0
    je external_done
    lea rcx,g_path
    xor edx,edx
    lea r8,g_fad
    call GetFileAttributesExW
    test eax,eax
    jz external_done
    mov eax,dword ptr [g_fad+20]
    mov edx,dword ptr [g_fad+24]
    shl rdx,32
    or rax,rdx
    cmp rax,g_file_time
    je external_done
    mov g_reload_guard,TRUE
    mov g_file_time,rax             ; arm first so the prompt cannot re-fire
    mov ecx,g_tab_active
    lea rdx,g_tab_filetime
    mov qword ptr [rdx+rcx*8],rax
    lea rdx,sReloadPrompt
    mov r9d,MB_YESNO or MB_ICONWARNING
    call EditorMessageBox
    cmp eax,IDYES
    jne external_release
    lea rcx,g_path
    call LoadPath
external_release:
    mov g_reload_guard,FALSE
external_done:
    add rsp,56
    ret
CheckExternalChange ENDP

OpenDroppedFiles PROC FRAME             ; rcx = HDROP (ownership taken)
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog

    mov rbx,rcx
    mov rcx,rbx
    mov edx,0FFFFFFFFh
    xor r8d,r8d
    xor r9d,r9d
    call DragQueryFileW
    mov esi,eax
    xor edi,edi
drop_loop:
    cmp edi,esi
    jae drop_finish
    mov rcx,rbx
    mov edx,edi
    lea r8,g_dialog_path
    mov r9d,260
    call DragQueryFileW
    test eax,eax
    jz drop_next
    ; A pristine untitled tab is reused; anything else opens a new tab.
    cmp word ptr g_path,0
    jne drop_new_tab
    cmp g_dirty,FALSE
    jne drop_new_tab
    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    jz drop_load
drop_new_tab:
    call NewTab
    test eax,eax
    jz drop_finish                  ; tab limit reached; stop the batch
drop_load:
    lea rcx,g_dialog_path
    call LoadPath
drop_next:
    inc edi
    jmp drop_loop
drop_finish:
    mov rcx,rbx
    call DragFinish
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
OpenDroppedFiles ENDP

ApplyFamilyTheme PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp g_theme_function,0
    je family_theme_status
    lea rbx,g_family_ctrls
    mov esi,FAMILY_CTRL_COUNT
family_theme_loop:
    mov rcx,qword ptr [rbx]
    test rcx,rcx
    jz family_theme_next
    cmp g_dark,FALSE
    je family_theme_light
    lea rdx,sDarkTheme
    jmp family_theme_call
family_theme_light:
    lea rdx,sLightTheme
family_theme_call:
    xor r8d,r8d
    mov rax,g_theme_function
    call rax
family_theme_next:
    add rbx,8
    dec esi
    jnz family_theme_loop
family_theme_status:
    ; Status bar background; the text is owner-drawn while dark.
    mov rcx,g_status_bar
    test rcx,rcx
    jz family_theme_editor
    mov edx,CCM_SETBKCOLOR
    xor r8d,r8d
IFDEF FAMILYCODEPAD
    mov r9d,g_clr_bg
ELSE
    mov r9d,DARK_BACKGROUND
    cmp g_dark,FALSE
    jne family_theme_bk
    mov r9d,CLR_DEFAULT
family_theme_bk:
ENDIF
    call SendMessageW
    call StatusRefresh
family_theme_editor:
    ; RichEdit ignores WM_CTLCOLOREDIT; recolor the document text itself.
    ; Note: toggling the theme normalizes custom text colors on purpose.
    cmp g_editor,0
    je family_theme_done
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov dword ptr [g_charformat+4],CFM_COLOR
IFDEF FAMILYCODEPAD
    mov eax,g_clr_fg
    mov dword ptr [g_charformat+20],eax
ELSE
    cmp g_dark,FALSE
    je family_theme_autocolor
    mov dword ptr [g_charformat+20],DARK_FOREGROUND
    jmp family_theme_apply
family_theme_autocolor:
    mov dword ptr [g_charformat+8],CFE_AUTOCOLOR
family_theme_apply:
ENDIF
    mov g_suppress,TRUE
    mov rcx,g_editor
    mov edx,EM_SETCHARFORMAT
    ; Change only RichEdit's default format. Applying SCF_ALL here would
    ; silently destroy per-run colors in an RTF document on a theme toggle.
    xor r8d,r8d
    lea r9,g_charformat
    call SendMessageW
    mov g_suppress,FALSE
family_theme_done:
    mov rcx,g_tab_control
    test rcx,rcx
    jz short family_theme_return
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
family_theme_return:
    add rsp,40
    pop rsi
    pop rbx
    ret
ApplyFamilyTheme ENDP

ApplyFamilyFonts PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog
    lea rbx,g_family_ctrls
    mov esi,FAMILY_CTRL_COUNT
family_font_loop:
    mov rcx,qword ptr [rbx]
    test rcx,rcx
    jz family_font_next
    mov edx,WM_SETFONT
    mov r8,g_font
    mov r9d,TRUE
    call SendMessageW
family_font_next:
    add rbx,8
    dec esi
    jnz family_font_loop
    mov rcx,g_search_editor
    test rcx,rcx
    jz family_font_done
    mov edx,WM_SETFONT
    mov r8,g_font
    mov r9d,TRUE
    call SendMessageW
    mov rcx,g_search_button
    mov edx,WM_SETFONT
    mov r8,g_font
    mov r9d,TRUE
    call SendMessageW
family_font_done:
    mov rcx,g_status_bar
    test rcx,rcx
    jz family_font_return
    mov edx,WM_SETFONT
    mov r8,g_toolbar_font
    mov r9d,TRUE
    call SendMessageW
family_font_return:
    add rsp,40
    pop rsi
    pop rbx
    ret
ApplyFamilyFonts ENDP

FamilyCreateMenus PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog

    call CreateMenu
    lea rbx,g_menu_slots
    mov qword ptr [rbx],rax
    mov g_menu,rax
    mov esi,1
family_menu_popup:
    call CreatePopupMenu
    mov qword ptr [rbx+rsi*8],rax
    inc esi
IFDEF FAMILYCODEPAD
    cmp esi,16
ELSE
    cmp esi,8
ENDIF
    jb family_menu_popup
    mov rax,qword ptr [rbx+8]
    mov g_file_menu,rax
    mov rax,qword ptr [rbx+16]
    mov g_edit_menu,rax
    mov rax,qword ptr [rbx+24]
    mov g_view_menu,rax
    mov rax,qword ptr [rbx+32]
    mov g_font_menu,rax
    mov rax,qword ptr [rbx+40]
    mov g_format_menu,rax
    mov rax,qword ptr [rbx+48]
    mov g_encoding_menu,rax
    mov rax,qword ptr [rbx+56]
    mov g_eol_menu,rax
IFDEF FAMILYCODEPAD
    mov rax,qword ptr [rbx+64]
    mov g_language_menu,rax
    mov rax,qword ptr [rbx+72]
    mov g_code_menu,rax
    mov rax,qword ptr [rbx+80]
    mov g_recent_menu,rax
    mov rax,qword ptr [rbx+88]
    mov g_theme_menu,rax
    mov rax,qword ptr [rbx+96]
    mov g_tools_menu,rax
    mov rax,qword ptr [rbx+104]
    mov g_hash_menu,rax
    mov rax,qword ptr [rbx+112]
    mov g_encode_menu,rax
ENDIF

    lea rbx,MenuRows
    mov esi,MENU_ROW_COUNT
family_menu_row:
    movzx eax,byte ptr [rbx]
    lea rcx,g_menu_slots
    mov rcx,qword ptr [rcx+rax*8]
    movzx edx,word ptr [rbx+4]
    movzx eax,byte ptr [rbx+1]
    cmp al,0FFh
    je family_menu_command
    lea r8,g_menu_slots
    mov r8,qword ptr [r8+rax*8]
    jmp family_menu_append
family_menu_command:
    movzx r8d,word ptr [rbx+2]
family_menu_append:
    movzx r9d,word ptr [rbx+6]
    test edx,MF_SEPARATOR
    jnz family_menu_add_row
    lea rax,UiTextBase
    add r9,rax
family_menu_add_row:
    test edx,MENU_ROW_ASCII
    jz family_menu_wide
    and edx,NOT MENU_ROW_ASCII
    call AppendMenuA
    jmp family_menu_next
family_menu_wide:
    call AppendMenuW
family_menu_next:
    add rbx,MENU_ROW_SIZE
    dec esi
    jnz family_menu_row
    mov rcx,g_main
    mov rdx,g_menu
    call SetMenu
    add rsp,40
    pop rsi
    pop rbx
    ret
FamilyCreateMenus ENDP
ENDIF

IFDEF FATHERPAD
; -----------------------------------------------------------------------------
; FatherPad tab engine
;
; There is deliberately one EDIT control. Only the active document lives in
; that control; inactive documents are immutable UTF-16 snapshots on the
; process heap. A replacement snapshot is allocated before the previous one is
; freed, giving tab switches a strong no-data-loss guarantee on allocation
; failure.
; -----------------------------------------------------------------------------

TabPathAddress PROC
    mov eax,ecx
    imul eax,520                    ; 260 WCHARs per document
    lea rdx,g_tab_paths
    add rax,rdx
    ret
TabPathAddress ENDP

DiscardActiveBuffer PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp g_tab_count,0
    je short discard_done
    mov ecx,g_tab_active
    lea rax,g_tab_buffers
    mov r8,qword ptr [rax+rcx*8]
    mov qword ptr [rax+rcx*8],0
    lea rax,g_tab_lengths
    mov dword ptr [rax+rcx*4],0
    test r8,r8
    jz short discard_done
    call FreeBuffer
discard_done:
    add rsp,40
    ret
DiscardActiveBuffer ENDP

UpdateTabLabel PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp g_tab_count,0
    je short tab_label_done
    lea rdx,g_path
    cmp word ptr [rdx],0
    jne short tab_label_scan_start
    lea r10,sUntitled
    jmp short tab_label_ready
tab_label_scan_start:
    mov r10,rdx
tab_label_scan:
    movzx eax,word ptr [rdx]
    test eax,eax
    jz short tab_label_ready
    cmp ax,05Ch                     ; backslash
    je short tab_label_separator
    cmp ax,'/'
    jne short tab_label_next
tab_label_separator:
    lea r10,[rdx+2]
tab_label_next:
    add rdx,2
    jmp short tab_label_scan
tab_label_ready:
    mov dword ptr [g_tcitem+0],TCIF_TEXT
    mov qword ptr [g_tcitem+16],r10
    mov rcx,g_tab_control
    mov edx,TCM_SETITEMW
    mov r8d,g_tab_active
    lea r9,g_tcitem
    call SendMessageW
tab_label_done:
    add rsp,40
    ret
UpdateTabLabel ENDP

SyncActiveMetadata PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog

    cmp g_tab_count,0
    je sync_meta_done
    mov ebx,g_tab_active
    mov ecx,ebx
    call TabPathAddress
    mov rcx,rax
    lea rdx,g_path
    call lstrcpyW
    lea rax,g_tab_dirty
    mov edx,g_dirty
    mov dword ptr [rax+rbx*4],edx
IFDEF FAMILYPAD
    lea rax,g_tab_encoding
    mov edx,g_encoding
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_eol
    mov edx,g_eol
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_filetime
    mov rdx,g_file_time
    mov qword ptr [rax+rbx*8],rdx
IFDEF FAMILYCODEPAD
    lea rax,g_tab_language
    mov edx,g_language
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_readonly
    mov edx,g_read_only
    mov dword ptr [rax+rbx*4],edx
ENDIF
ENDIF
    call UpdateTabLabel
sync_meta_done:
    add rsp,32
    pop rbx
    ret
SyncActiveMetadata ENDP

CaptureActiveTab PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp g_tab_count,0
    je capture_success
IFDEF GRANDFATHERPAD
    call CaptureRichActiveTab
    jmp capture_done
ENDIF
    mov ebx,g_tab_active
    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    js capture_failure
    mov g_char_count,eax

    ; Allocate first. The old snapshot remains valid if this allocation fails.
    mov r8d,eax
    inc r8
    shl r8,1
    call AllocateBuffer
    mov rsi,rax
    test rax,rax
    jz short capture_failure
    mov rcx,g_editor
    mov rdx,rsi
    mov r8d,g_char_count
    inc r8d
    call GetWindowTextW

    lea rax,g_tab_buffers
    mov r8,qword ptr [rax+rbx*8]
    mov qword ptr [rax+rbx*8],rsi
    lea rax,g_tab_lengths
    mov edx,g_char_count
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_dirty
    mov edx,g_dirty
    mov dword ptr [rax+rbx*4],edx
    test r8,r8
    jz short capture_copy_path
    call FreeBuffer
capture_copy_path:
    mov ecx,ebx
    call TabPathAddress
    mov rcx,rax
    lea rdx,g_path
    call lstrcpyW
capture_success:
    mov eax,TRUE
    jmp short capture_done
capture_failure:
    call ReportMemoryError
    xor eax,eax
capture_done:
    add rsp,40
    pop rsi
    pop rbx
    ret
CaptureActiveTab ENDP

LoadTabState PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog

    mov ebx,ecx
    cmp ebx,g_tab_count
    jae load_tab_failure
    mov g_tab_active,ebx
IFDEF FAMILYCODEPAD
    ; A previous tab may be read-only; temporarily unlock the shared RichEdit
    ; while its replacement snapshot is streamed in.
    mov g_read_only,FALSE
    mov edx,EM_SETREADONLY
    call SendEditorCommand
ENDIF
    lea rax,g_tab_buffers
    mov rdx,qword ptr [rax+rbx*8]
IFDEF GRANDFATHERPAD
    test rdx,rdx
    jz load_tab_rich_empty
    mov qword ptr [g_stream_state+0],rdx
    lea rax,g_tab_lengths
    mov eax,dword ptr [rax+rbx*4]
    mov qword ptr [g_stream_state+8],rax
    mov qword ptr [g_stream_state+16],rax
    mov qword ptr [g_stream_state+24],0
    lea rax,g_stream_state
    mov qword ptr [g_editstream+0],rax
    mov dword ptr [g_editstream+8],0
    lea rax,StreamInCallback
    mov qword ptr [g_editstream+12],rax
    mov g_suppress,TRUE
    mov edx,EM_STREAMIN
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendEditorMessage
    mov g_suppress,FALSE
    cmp dword ptr [g_editstream+8],0
    jne load_tab_failure
    jmp short load_tab_content_ready
load_tab_rich_empty:
    mov g_suppress,TRUE
    mov rcx,g_editor
    lea rdx,sEmpty
    call SetWindowTextW
    mov g_suppress,FALSE
    test eax,eax
    jz load_tab_failure
load_tab_content_ready:
ELSE
    test rdx,rdx
    jnz short load_tab_have_text
    lea rdx,sEmpty
load_tab_have_text:
    mov g_suppress,TRUE
    mov rcx,g_editor
    call SetWindowTextW
    mov g_suppress,FALSE
    test eax,eax
    jz short load_tab_failure
ENDIF

    mov ecx,ebx
    call TabPathAddress
    lea rcx,g_path
    mov rdx,rax
    call lstrcpyW
    lea rax,g_tab_dirty
    mov eax,dword ptr [rax+rbx*4]
    mov g_dirty,eax
IFDEF FAMILYPAD
    lea rax,g_tab_encoding
    mov eax,dword ptr [rax+rbx*4]
    mov g_encoding,eax
    lea rax,g_tab_eol
    mov eax,dword ptr [rax+rbx*4]
    mov g_eol,eax
    lea rax,g_tab_filetime
    mov rax,qword ptr [rax+rbx*8]
    mov g_file_time,rax
IFDEF FAMILYCODEPAD
    lea rax,g_tab_language
    mov eax,dword ptr [rax+rbx*4]
    mov g_language,eax
    call UpdateLanguageUi
    lea rax,g_tab_readonly
    mov eax,dword ptr [rax+rbx*4]
    mov g_read_only,eax
    call ApplyReadOnlyState
ENDIF
    call UpdateEncodingMenu
    call UpdateEolMenu
    call StatusRefresh
ENDIF
    call UpdateTitle
    call UpdateTabLabel
    mov edx,EM_SETSEL
    call SendEditorCommand
IFDEF FAMILYCODEPAD
    call HighlightDocument
ENDIF
    mov eax,TRUE
    jmp short load_tab_done
load_tab_failure:
    xor eax,eax
load_tab_done:
    add rsp,32
    pop rbx
    ret
LoadTabState ENDP

SwitchToTab PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog

    mov ebx,ecx
    mov esi,g_tab_active
    cmp ebx,g_tab_count
    jae short switch_failure
    cmp ebx,esi
    je short switch_success
    call CaptureActiveTab
    test eax,eax
    jz short switch_restore_selection
    mov ecx,ebx
    call LoadTabState
    test eax,eax
    jz short switch_restore_document
switch_success:
IFDEF FAMILYCODEPAD
    ; Bookmarks and numbering are per-document; repaint the gutter now.
    mov rcx,g_gutter
    test rcx,rcx
    jz switch_gutter_done
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
switch_gutter_done:
ENDIF
    mov eax,TRUE
    jmp short switch_done
switch_restore_document:
    mov ecx,esi
    call LoadTabState
switch_restore_selection:
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,esi
    xor r9d,r9d
    call SendMessageW
switch_failure:
    xor eax,eax
switch_done:
    add rsp,40
    pop rsi
    pop rbx
    ret
SwitchToTab ENDP

NewTab PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog

    cmp g_tab_count,MAX_TABS
    jae new_tab_limit
    cmp g_tab_count,0
    je short new_tab_allocate_slot
    call CaptureActiveTab
    test eax,eax
    jz new_tab_failure
new_tab_allocate_slot:
    mov ebx,g_tab_count
    lea rax,g_tab_buffers
    mov qword ptr [rax+rbx*8],0
    lea rax,g_tab_lengths
    mov dword ptr [rax+rbx*4],0
    lea rax,g_tab_dirty
    mov dword ptr [rax+rbx*4],0
IFDEF FAMILYPAD
    lea rax,g_tab_encoding
    mov dword ptr [rax+rbx*4],ENC_UTF8
    lea rax,g_tab_eol
    mov dword ptr [rax+rbx*4],EOL_CRLF
    lea rax,g_tab_filetime
    mov qword ptr [rax+rbx*8],0
IFDEF FAMILYCODEPAD
    lea rax,g_tab_language
    mov dword ptr [rax+rbx*4],LANG_PYTHON
    lea rax,g_tab_readonly
    mov dword ptr [rax+rbx*4],FALSE
    lea rax,g_tab_bookmark_count
    mov dword ptr [rax+rbx*4],0
ENDIF
ENDIF
    mov ecx,ebx
    call TabPathAddress
    mov word ptr [rax],0

    mov dword ptr [g_tcitem+0],TCIF_TEXT
    lea rax,sUntitled
    mov qword ptr [g_tcitem+16],rax
    mov rcx,g_tab_control
    mov edx,TCM_INSERTITEMW
    mov r8d,ebx
    lea r9,g_tcitem
    call SendMessageW
    cmp eax,-1
    je short new_tab_failure
    inc g_tab_count
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov ecx,ebx
    call LoadTabState
IFDEF FAMILYPAD
    call FamilyRelayout
    mov rcx,g_main
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
ENDIF
    jmp short new_tab_done
new_tab_limit:
    lea rdx,sTabLimit
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
new_tab_failure:
    xor eax,eax
new_tab_done:
    add rsp,32
    pop rbx
    ret
NewTab ENDP

IFDEF FAMILYCODEPAD
PreserveClosedTab PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,g_tab_active
    mov r8,g_closed_buffer
    test r8,r8
    jz short preserve_closed_take
    call FreeBuffer
preserve_closed_take:
    lea rax,g_tab_buffers
    mov rdx,qword ptr [rax+rbx*8]
    mov g_closed_buffer,rdx
    mov qword ptr [rax+rbx*8],0
    lea rax,g_tab_lengths
    mov eax,dword ptr [rax+rbx*4]
    mov g_closed_length,eax
    lea rax,g_tab_dirty
    mov eax,dword ptr [rax+rbx*4]
    mov g_closed_dirty,eax
    lea rax,g_tab_encoding
    mov eax,dword ptr [rax+rbx*4]
    mov g_closed_encoding,eax
    lea rax,g_tab_eol
    mov eax,dword ptr [rax+rbx*4]
    mov g_closed_eol,eax
    lea rax,g_tab_filetime
    mov rax,qword ptr [rax+rbx*8]
    mov g_closed_filetime,rax
    lea rax,g_tab_language
    mov eax,dword ptr [rax+rbx*4]
    mov g_closed_language,eax
    lea rax,g_tab_readonly
    mov eax,dword ptr [rax+rbx*4]
    mov g_closed_readonly,eax
    mov ecx,ebx
    call TabPathAddress
    lea rcx,g_closed_path
    mov rdx,rax
    call lstrcpyW
    add rsp,32
    pop rbx
    ret
PreserveClosedTab ENDP

ReopenClosedTab PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    cmp g_closed_buffer,0
    je reopen_closed_missing
    cmp g_tab_count,MAX_TABS
    jae reopen_closed_limit
    call NewTab
    test eax,eax
    jz reopen_closed_done
    mov ebx,g_tab_active
    lea rax,g_tab_buffers
    mov rdx,g_closed_buffer
    mov qword ptr [rax+rbx*8],rdx
    lea rax,g_tab_lengths
    mov edx,g_closed_length
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_dirty
    mov edx,g_closed_dirty
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_encoding
    mov edx,g_closed_encoding
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_eol
    mov edx,g_closed_eol
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_filetime
    mov rdx,g_closed_filetime
    mov qword ptr [rax+rbx*8],rdx
    lea rax,g_tab_language
    mov edx,g_closed_language
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_readonly
    mov edx,g_closed_readonly
    mov dword ptr [rax+rbx*4],edx
    mov ecx,ebx
    call TabPathAddress
    mov rcx,rax
    lea rdx,g_closed_path
    call lstrcpyW
    mov g_closed_buffer,0
    mov g_closed_length,0
    mov word ptr g_closed_path,0
    mov ecx,ebx
    call LoadTabState
    call FocusEditor
    jmp short reopen_closed_done
reopen_closed_limit:
    call NewTab
    jmp short reopen_closed_done
reopen_closed_missing:
    lea rdx,sNoClosedTab
    mov r9d,MB_OK or MB_ICONINFORMATION
    call EditorMessageBox
reopen_closed_done:
    add rsp,32
    pop rbx
    ret
ReopenClosedTab ENDP
ENDIF

CloseCurrentTab PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,64
    .allocstack 64
    .endprolog

    cmp g_tab_count,0
    je close_tab_success
    call MaybeSave
    test eax,eax
    jz close_tab_failure
IFDEF FAMILYCODEPAD
    call CaptureActiveTab
    test eax,eax
    jz close_tab_failure
    call PreserveClosedTab
ENDIF
    mov ebx,g_tab_active
    call DiscardActiveBuffer
    mov rcx,g_tab_control
    mov edx,TCM_DELETEITEM
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW

    mov g_total,ebx
close_tab_shift_loop:
    mov eax,g_tab_count
    dec eax
    cmp g_total,eax
    jae close_tab_shift_done
    mov ecx,g_total
    mov edx,ecx
    inc edx
    lea rax,g_tab_buffers
    mov r8,qword ptr [rax+rdx*8]
    mov qword ptr [rax+rcx*8],r8
    lea rax,g_tab_lengths
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
    lea rax,g_tab_dirty
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
IFDEF FAMILYPAD
    lea rax,g_tab_encoding
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
    lea rax,g_tab_eol
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
    lea rax,g_tab_filetime
    mov r8,qword ptr [rax+rdx*8]
    mov qword ptr [rax+rcx*8],r8
IFDEF FAMILYCODEPAD
    lea rax,g_tab_language
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
    lea rax,g_tab_readonly
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
    lea rax,g_tab_bookmark_count
    mov r8d,dword ptr [rax+rdx*4]
    mov dword ptr [rax+rcx*4],r8d
    ; each bookmark block is MAX_BOOKMARKS dwords = 64 bytes = 8 qwords
    mov eax,ecx
    shl rax,6
    lea rdi,g_tab_bookmarks
    add rdi,rax
    mov eax,edx
    shl rax,6
    lea rsi,g_tab_bookmarks
    add rsi,rax
    mov ecx,8
    cld
    rep movsq
ENDIF
ENDIF

    mov ecx,g_total
    call TabPathAddress
    mov rdi,rax
    mov ecx,g_total
    inc ecx
    call TabPathAddress
    mov rsi,rax
    mov ecx,65                     ; 520 bytes / 8
    cld
    rep movsq
    inc g_total
    jmp close_tab_shift_loop

close_tab_shift_done:
    dec g_tab_count
    mov eax,g_tab_count
    lea rdx,g_tab_buffers
    mov qword ptr [rdx+rax*8],0
    lea rdx,g_tab_lengths
    mov dword ptr [rdx+rax*4],0
    lea rdx,g_tab_dirty
    mov dword ptr [rdx+rax*4],0
IFDEF FAMILYCODEPAD
    lea rdx,g_tab_readonly
    mov dword ptr [rdx+rax*4],0
    lea rdx,g_tab_bookmark_count
    mov dword ptr [rdx+rax*4],0
ENDIF
    mov ecx,eax
    call TabPathAddress
    mov word ptr [rax],0
    cmp g_tab_count,0
    jne short close_tab_select
    call NewTab
    jmp short close_tab_done
close_tab_select:
    mov eax,g_tab_count
    cmp ebx,eax
    jb short close_tab_index_ready
    dec eax
    mov ebx,eax
close_tab_index_ready:
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov ecx,ebx
    call LoadTabState
IFDEF FAMILYPAD
    call FamilyRelayout
    mov rcx,g_main
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
ENDIF
close_tab_success:
    mov eax,TRUE
    jmp short close_tab_done
close_tab_failure:
    xor eax,eax
close_tab_done:
    add rsp,64
    pop rdi
    pop rsi
    pop rbx
    ret
CloseCurrentTab ENDP

MaybeSaveAllTabs PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog

    call CaptureActiveTab
    test eax,eax
    jz short save_all_failure
    xor ebx,ebx
save_all_loop:
    cmp ebx,g_tab_count
    jae short save_all_success
    lea rax,g_tab_dirty
    cmp dword ptr [rax+rbx*4],FALSE
    je short save_all_next
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov ecx,ebx
    call LoadTabState
    call MaybeSave
    test eax,eax
    jz short save_all_failure
save_all_next:
    inc ebx
    jmp short save_all_loop
save_all_success:
    mov eax,TRUE
    jmp short save_all_done
save_all_failure:
    xor eax,eax
save_all_done:
    add rsp,32
    pop rbx
    ret
MaybeSaveAllTabs ENDP

IFDEF FAMILYPAD
SaveAllTabs PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push r12
    .pushreg r12
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,g_tab_active             ; restore this tab before returning
    xor r12d,r12d
    call CaptureActiveTab
    test eax,eax
    jz save_all_tabs_restore
    xor esi,esi
save_all_tabs_loop:
    cmp esi,g_tab_count
    jae short save_all_tabs_success
    lea rax,g_tab_dirty
    cmp dword ptr [rax+rsi*4],FALSE
    je short save_all_tabs_next
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,esi
    xor r9d,r9d
    call SendMessageW
    mov ecx,esi
    call LoadTabState
    call SaveCurrent
    test eax,eax
    jz short save_all_tabs_restore
save_all_tabs_next:
    inc esi
    jmp short save_all_tabs_loop
save_all_tabs_success:
    mov r12d,TRUE
save_all_tabs_restore:
    cmp ebx,g_tab_count
    jae short save_all_tabs_return
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov ecx,ebx
    call LoadTabState
save_all_tabs_return:
    mov eax,r12d
    add rsp,32
    pop r12
    pop rsi
    pop rbx
    ret
SaveAllTabs ENDP

CloseAllTabs PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    call MaybeSaveAllTabs
    test eax,eax
    jz short close_all_tabs_cancel
    mov ebx,g_tab_count
    call FreeAllTabs
close_all_tabs_delete:
    test ebx,ebx
    jz short close_all_tabs_new
    mov rcx,g_tab_control
    mov edx,TCM_DELETEITEM
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    dec ebx
    jmp short close_all_tabs_delete
close_all_tabs_new:
    call NewTab
    jmp short close_all_tabs_done
close_all_tabs_cancel:
    xor eax,eax
close_all_tabs_done:
    add rsp,32
    pop rbx
    ret
CloseAllTabs ENDP
ENDIF

FreeAllTabs PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog

    xor ebx,ebx
free_tabs_loop:
    cmp ebx,g_tab_count
    jae short free_tabs_done
    lea rax,g_tab_buffers
    mov r8,qword ptr [rax+rbx*8]
    test r8,r8
    jz short free_tabs_next
    mov qword ptr [rax+rbx*8],0
    call FreeBuffer
free_tabs_next:
    inc ebx
    jmp short free_tabs_loop
free_tabs_done:
    mov g_tab_count,0
    add rsp,32
    pop rbx
    ret
FreeAllTabs ENDP
ENDIF

IFDEF SEARCHPAD
IFNDEF FAMILYPAD
LayoutTabbedChildren PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog

    mov ebx,ecx                     ; client width
    mov esi,edx                     ; client height
    mov edi,g_tab_height            ; running top edge

    mov rcx,g_tab_control
    xor edx,edx
    xor r8d,r8d
    mov r9d,ebx
    mov eax,g_tab_height
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow

    cmp g_search_visible,FALSE
    je layout_main_editor
    mov eax,g_search_height
    lea r10d,[rax+rax*2]            ; compact button width = 3 * bar height
    mov r11d,ebx
    sub r11d,r10d
    sub r11d,4                      ; button x
    mov dword ptr [rsp+48],r10d
    mov dword ptr [rsp+52],r11d
    mov eax,r11d
    sub eax,8                       ; search edit width
    jns short layout_query_width_ok
    xor eax,eax
layout_query_width_ok:
    mov rcx,g_search_editor
    mov edx,4
    mov r8d,edi
    add r8d,4
    mov r9d,eax
    mov eax,g_search_height
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow

    mov rcx,g_search_button
    mov edx,dword ptr [rsp+52]
    mov r8d,edi
    add r8d,4
    mov r9d,dword ptr [rsp+48]
    mov eax,g_search_height
    sub eax,8
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    add edi,g_search_height

layout_main_editor:
    mov eax,esi
    sub eax,edi
    jns short layout_editor_height_ok
    xor eax,eax
layout_editor_height_ok:
    mov rcx,g_editor
    xor edx,edx
    mov r8d,edi
    mov r9d,ebx
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
LayoutTabbedChildren ENDP

ShowSearchBar PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog

    mov g_search_visible,TRUE
    mov rcx,g_search_editor
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_search_button
    mov edx,SW_SHOW
    call ShowWindow
    mov rcx,g_main
    lea rdx,[rsp+32]
    call GetClientRect
    mov ecx,dword ptr [rsp+40]
    mov edx,dword ptr [rsp+44]
    call LayoutTabbedChildren
    mov rcx,g_search_editor
    call SetFocus
    add rsp,56
    ret
ShowSearchBar ENDP

FindNextMatch PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,80
    .allocstack 80
    .endprolog

    xor esi,esi                     ; query allocation
    xor edi,edi                     ; document allocation
    mov dword ptr [rsp+64],FALSE    ; result
    mov rcx,g_search_editor
    call GetWindowTextLengthW
    test eax,eax
    jle find_show_bar
    mov g_search_query_chars,eax
    mov r8d,eax
    inc r8
    shl r8,1
    call AllocateBuffer
    mov rsi,rax
    test rax,rax
    jz find_done
    mov rcx,g_search_editor
    mov rdx,rsi
    mov r8d,g_search_query_chars
    inc r8d
    call GetWindowTextW

    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    jle find_done
    mov g_search_document_chars,eax
    mov r8d,eax
    inc r8
    shl r8,1
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz find_done
    mov rcx,g_editor
    mov rdx,rdi
    mov r8d,g_search_document_chars
    inc r8d
    call GetWindowTextW

    mov edx,EM_GETSEL
    lea r8,g_selection_start
    lea r9,g_selection_end
    call SendEditorMessage
    mov ebx,g_selection_end
    cmp ebx,g_search_document_chars
    jbe short find_start_valid
    xor ebx,ebx
find_start_valid:
    mov ecx,FIND_FROMSTART
    lea rdx,[rdi+rbx*2]
    mov r8d,g_search_document_chars
    sub r8d,ebx
    mov r9,rsi
    mov eax,g_search_query_chars
    mov qword ptr [rsp+32],rax
    mov qword ptr [rsp+40],TRUE
    call FindStringOrdinal
    cmp eax,-1
    jne short find_after_start
    test ebx,ebx
    jz find_done
    mov ecx,FIND_FROMSTART
    mov rdx,rdi
    mov r8d,ebx
    mov r9,rsi
    mov eax,g_search_query_chars
    mov qword ptr [rsp+32],rax
    mov qword ptr [rsp+40],TRUE
    call FindStringOrdinal
    cmp eax,-1
    je short find_done
    jmp short find_select
find_after_start:
    add eax,ebx
find_select:
    mov g_search_match,eax
    mov rcx,g_editor
    mov edx,EM_SETSEL
    mov r8d,eax
    add eax,g_search_query_chars
    mov r9d,eax
    call SendMessageW
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    call FocusEditor
    mov dword ptr [rsp+64],TRUE
    jmp short find_done
find_show_bar:
    call ShowSearchBar
find_done:
    test rdi,rdi
    jz short find_free_query
    mov r8,rdi
    call FreeBuffer
find_free_query:
    test rsi,rsi
    jz short find_return
    mov r8,rsi
    call FreeBuffer
find_return:
    mov eax,dword ptr [rsp+64]
    add rsp,80
    pop rdi
    pop rsi
    pop rbx
    ret
FindNextMatch ENDP
ENDIF
ENDIF

; -----------------------------------------------------------------------------
; File selection and document lifecycle
; -----------------------------------------------------------------------------

SelectPath PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog

    mov ebx,ecx
    mov dword ptr [g_ofn+0],152
    mov rax,g_main
    mov qword ptr [g_ofn+8],rax
    lea rax,sFilter
    lea rdx,sDefaultExt
    cmp ebx,2                       ; export uses the RTF filter and extension
    jne short select_filter_ready
    lea rax,sRtfExportFilter
    lea rdx,sRtfDefExt
select_filter_ready:
    mov qword ptr [g_ofn+24],rax
    mov qword ptr [g_ofn+104],rdx
    mov dword ptr [g_ofn+44],1
    lea rax,g_dialog_path
    mov qword ptr [g_ofn+48],rax
    mov dword ptr [g_ofn+56],260
    mov eax,OFN_EXPLORER or OFN_PATHMUSTEXIST or OFN_NOCHANGEDIR
    test ebx,ebx
    jz short select_open
    or eax,OFN_OVERWRITEPROMPT
    mov dword ptr [g_ofn+96],eax
    lea rcx,g_ofn
    call GetSaveFileNameW
    jmp short select_done
select_open:
    or eax,OFN_FILEMUSTEXIST
    mov dword ptr [g_ofn+96],eax
    lea rcx,g_ofn
    call GetOpenFileNameW
select_done:
    add rsp,32
    pop rbx
    ret
SelectPath ENDP

IFDEF GRANDFATHERPAD
; EAX=TRUE only for a final, case-insensitive ".rtf" suffix. This leaf routine
; avoids pulling another string helper into the import table.
IsRtfPath PROC
    mov rdx,rcx
rtf_suffix_scan:
    cmp word ptr [rdx],0
    je short rtf_suffix_end
    add rdx,2
    jmp short rtf_suffix_scan
rtf_suffix_end:
    mov rax,rdx
    sub rax,rcx
    cmp rax,8
    jb short rtf_suffix_false
    cmp word ptr [rdx-8],'.'
    jne short rtf_suffix_false
    movzx eax,word ptr [rdx-6]
    or eax,20h
    cmp eax,'r'
    jne short rtf_suffix_false
    movzx eax,word ptr [rdx-4]
    or eax,20h
    cmp eax,'t'
    jne short rtf_suffix_false
    movzx eax,word ptr [rdx-2]
    or eax,20h
    cmp eax,'f'
    jne short rtf_suffix_false
    mov eax,TRUE
    ret
rtf_suffix_false:
    xor eax,eax
    ret
IsRtfPath ENDP
ENDIF

LoadPath PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,80
    .allocstack 80
    .endprolog

    mov rbx,rcx                     ; immutable source path
    mov rsi,INVALID_HANDLE_VALUE
    xor edi,edi                     ; byte buffer
    mov qword ptr [rsp+56],0         ; converted UTF-16 buffer
    mov dword ptr [rsp+64],FALSE     ; show error
    mov dword ptr [rsp+68],FALSE     ; return value

    mov rcx,rbx
    mov edx,GENERIC_READ
    mov r8d,FILE_SHARE_READ
    xor r9d,r9d
    mov qword ptr [rsp+32],OPEN_EXISTING
    mov qword ptr [rsp+40],FILE_ATTRIBUTE_NORMAL or FILE_FLAG_SEQUENTIAL_SCAN
    mov qword ptr [rsp+48],NULL
    call CreateFileW
    mov rsi,rax
    cmp rax,INVALID_HANDLE_VALUE
    je load_fail

    mov rcx,rsi
    lea rdx,g_file_size
    call GetFileSizeEx
    test eax,eax
    jz load_fail
    cmp dword ptr [g_file_size+4],0
    jne load_too_large
    cmp dword ptr g_file_size,10000000h ; 256 MiB hard safety ceiling
    ja load_too_large

    mov r8d,dword ptr g_file_size
    add r8,2
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz load_fail

    mov g_total,0
load_read_loop:
    mov eax,g_total
    cmp eax,dword ptr g_file_size
    jae short load_read_done
    mov rcx,rsi
    lea rdx,[rdi+rax]
    mov r8d,dword ptr g_file_size
    sub r8d,eax
    lea r9,g_io_count
    mov qword ptr [rsp+32],NULL
    call ReadFile
    test eax,eax
    jz load_fail
    cmp g_io_count,0
    je load_fail
    mov eax,g_io_count
    add g_total,eax
    jmp load_read_loop
load_read_done:
    mov rcx,rsi
    call CloseHandle
    mov rsi,INVALID_HANDLE_VALUE

    mov eax,dword ptr g_file_size
    mov word ptr [rdi+rax],0
IFDEF GRANDFATHERPAD
    ; Signature detection wins over the extension so valid RTF content is not
    ; flattened merely because a caller supplied an unconventional file name.
    cmp eax,5
    jb short load_probe_plain_text
    cmp byte ptr [rdi],'{'
    jne short load_probe_plain_text
    cmp byte ptr [rdi+1],'\'
    jne short load_probe_plain_text
    movzx ecx,byte ptr [rdi+2]
    or ecx,20h
    cmp ecx,'r'
    jne short load_probe_plain_text
    movzx ecx,byte ptr [rdi+3]
    or ecx,20h
    cmp ecx,'t'
    jne short load_probe_plain_text
    movzx ecx,byte ptr [rdi+4]
    or ecx,20h
    cmp ecx,'f'
    je load_rtf_stream
load_probe_plain_text:
ENDIF
    cmp eax,2
    jb load_utf8
    movzx ecx,word ptr [rdi]
    cmp ecx,0FEFFh                  ; UTF-16 little-endian BOM bytes FF FE
    je load_utf16_le
    cmp ecx,0FFFEh                  ; UTF-16 big-endian BOM bytes FE FF
    je load_utf16_be
    jmp short load_utf8

load_utf16_le:
    sub eax,2
    test eax,1
    jnz load_fail
    shr eax,1
    mov g_char_count,eax
IFDEF FAMILYPAD
    mov g_encoding,ENC_UTF16_LE
ENDIF
    lea rdx,[rdi+2]
    jmp load_set_text

load_utf16_be:
    sub eax,2
    test eax,1
    jnz load_fail
    lea rdx,[rdi+2]
    mov ecx,eax
    shr eax,1
    mov g_char_count,eax
load_swap_loop:
    test ecx,ecx
    jz short load_swap_done
    movzx eax,word ptr [rdx]
    rol ax,8
    mov word ptr [rdx],ax
    add rdx,2
    sub ecx,2
    jmp load_swap_loop
load_swap_done:
IFDEF FAMILYPAD
    mov g_encoding,ENC_UTF16_BE
ENDIF
    lea rdx,[rdi+2]
    jmp load_set_text

load_utf8:
    mov g_data_ptr,rdi
    mov eax,dword ptr g_file_size
    mov g_data_size,eax
IFDEF FAMILYPAD
    mov g_encoding,ENC_UTF8
ENDIF
    cmp eax,3
    jb short load_multibyte
    cmp byte ptr [rdi],0EFh
    jne short load_multibyte
    cmp byte ptr [rdi+1],0BBh
    jne short load_multibyte
    cmp byte ptr [rdi+2],0BFh
    jne short load_multibyte
    add g_data_ptr,3
    sub g_data_size,3
IFDEF FAMILYPAD
    mov g_encoding,ENC_UTF8_BOM
ENDIF

load_multibyte:
    mov g_codepage,CP_UTF8
    mov g_codeflags,MB_ERR_INVALID_CHARS
    cmp g_data_size,0
    je short load_empty_multibyte
load_measure:
    mov ecx,g_codepage
    mov edx,g_codeflags
    mov r8,g_data_ptr
    mov r9d,g_data_size
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],0
    call MultiByteToWideChar
    test eax,eax
    jnz short load_measured
    cmp g_codepage,CP_UTF8
    jne load_fail
    mov g_codepage,CP_ACP
    mov g_codeflags,0
IFDEF FAMILYPAD
    mov g_encoding,ENC_ANSI
ENDIF
    jmp load_measure
load_empty_multibyte:
    xor eax,eax
load_measured:
    mov g_char_count,eax
    mov r8d,eax
    inc r8
    shl r8,1
    call AllocateBuffer
    mov qword ptr [rsp+56],rax
    test rax,rax
    jz load_fail
    cmp g_data_size,0
    je short load_terminate_wide
    mov ecx,g_codepage
    mov edx,g_codeflags
    mov r8,g_data_ptr
    mov r9d,g_data_size
    mov qword ptr [rsp+32],rax
    mov eax,g_char_count
    mov qword ptr [rsp+40],rax
    call MultiByteToWideChar
    test eax,eax
    jz load_fail
load_terminate_wide:
    mov rdx,qword ptr [rsp+56]
    mov eax,g_char_count
    mov word ptr [rdx+rax*2],0

load_set_text:
    ; Reject embedded NULs: an EDIT would silently truncate binary-like input.
    ; FamilyPad piggybacks line-ending detection onto the same pass.
    mov r10,rdx
    mov ecx,g_char_count
IFDEF FAMILYPAD
    xor r9d,r9d                     ; first line break kind, biased by one
ENDIF
load_validate_text:
    test ecx,ecx
    jz load_text_valid
    movzx eax,word ptr [r10]
    test eax,eax
    jz load_fail
IFDEF FAMILYPAD
    test r9d,r9d
    jnz load_validate_next
    cmp eax,0Ah
    jne load_validate_cr
    mov r9d,EOL_LF+1                ; a bare LF decides Unix
    jmp load_validate_next
load_validate_cr:
    cmp eax,0Dh
    jne load_validate_next
    cmp ecx,1
    je load_validate_cr_only
    cmp word ptr [r10+2],0Ah
    jne load_validate_cr_only
    mov r9d,EOL_CRLF+1
    jmp load_validate_next
load_validate_cr_only:
    mov r9d,EOL_CR+1
load_validate_next:
ENDIF
    add r10,2
    dec ecx
    jmp load_validate_text
load_text_valid:
IFDEF FAMILYPAD
    test r9d,r9d
    jnz load_eol_decided
    mov r9d,EOL_CRLF+1              ; no line breaks: keep the platform default
load_eol_decided:
    dec r9d
    mov g_eol,r9d
ENDIF
    ; RDX is the final UTF-16 pointer. Suppression makes programmatic loads clean.
    mov g_suppress,TRUE
    mov rcx,g_editor
    call SetWindowTextW
    mov g_suppress,FALSE
    test eax,eax
    jz load_fail
    jmp load_document_ready

IFDEF GRANDFATHERPAD
load_rtf_stream:
IFDEF FAMILYPAD
    mov g_encoding,ENC_UTF8         ; RTF is self-describing; keep sane defaults
    mov g_eol,EOL_CRLF
ENDIF
    mov qword ptr [g_stream_state+0],rdi
    mov eax,dword ptr g_file_size
    mov qword ptr [g_stream_state+8],rax
    mov qword ptr [g_stream_state+16],rax
    mov qword ptr [g_stream_state+24],0
    lea rax,g_stream_state
    mov qword ptr [g_editstream+0],rax
    mov dword ptr [g_editstream+8],0
    lea rax,StreamInCallback
    mov qword ptr [g_editstream+12],rax
    mov g_suppress,TRUE
    mov edx,EM_STREAMIN
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendEditorMessage
    mov g_suppress,FALSE
    cmp dword ptr [g_editstream+8],0
    jne load_fail
ENDIF

load_document_ready:
    mov edx,EM_SETSEL
    call SendEditorCommand
    lea rax,g_path
    cmp rbx,rax
    je short load_path_copied
    lea rcx,g_path
    mov rdx,rbx
    call lstrcpyW
load_path_copied:
    mov g_dirty,FALSE
IFDEF FAMILYCODEPAD
    call DetectLanguageFromPath
    lea rcx,g_path
    call MruAdd
ENDIF
    call UpdateTitle
IFDEF FAMILYPAD
    lea rcx,g_path
    xor edx,edx
    lea r8,g_fad
    call GetFileAttributesExW
    test eax,eax
    jnz load_time_have
    mov g_file_time,0
    jmp load_time_done
load_time_have:
    mov eax,dword ptr [g_fad+20]
    mov edx,dword ptr [g_fad+24]
    shl rdx,32
    or rax,rdx
    mov g_file_time,rax
load_time_done:
    call UpdateEncodingMenu
    call UpdateEolMenu
    call StatusRefresh
ENDIF
IFDEF FATHERPAD
    call DiscardActiveBuffer
    call SyncActiveMetadata
ENDIF
    mov dword ptr [rsp+68],TRUE
    jmp load_cleanup

load_too_large:
    mov dword ptr [rsp+64],2
    jmp short load_cleanup
load_fail:
    mov g_suppress,FALSE
    mov dword ptr [rsp+64],TRUE
load_cleanup:
    cmp rsi,INVALID_HANDLE_VALUE
    je short load_free_wide
    mov rcx,rsi
    call CloseHandle
load_free_wide:
    mov r8,qword ptr [rsp+56]
    test r8,r8
    jz short load_free_bytes
    call FreeBuffer
load_free_bytes:
    test rdi,rdi
    jz short load_report
    mov r8,rdi
    call FreeBuffer
load_report:
    cmp dword ptr [rsp+64],0
    je short load_return
    mov rcx,g_main
    cmp dword ptr [rsp+64],2
    jne short load_generic_error
    lea rdx,sTooLarge
    jmp short load_show_error
load_generic_error:
    lea rdx,sOpenError
load_show_error:
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
load_return:
    mov eax,dword ptr [rsp+68]
    add rsp,80
    pop rdi
    pop rsi
    pop rbx
    ret
LoadPath ENDP

INCLUDE SaveTemp.inc

SavePath PROC
    xor edx,edx
    jmp WriteDocument
SavePath ENDP

; RCX = destination. EDX = TRUE to export an RTF copy and keep the editor state.
WriteDocument PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,96
    .allocstack 96
    .endprolog

    mov rbx,rcx                     ; destination path
    mov dword ptr [rsp+84],edx
    xor esi,esi                     ; UTF-16 buffer
    xor edi,edi                     ; UTF-8 buffer
    mov qword ptr [rsp+64],INVALID_HANDLE_VALUE
    mov dword ptr [rsp+72],FALSE    ; result
    mov dword ptr [rsp+76],FALSE    ; report failure
    mov word ptr g_temp_path,0

    test edx,edx
    jnz save_capture_rtf
IFDEF FAMILYCODEPAD
    cmp g_trim_on_save,FALSE
    je short save_no_trim
    cmp g_read_only,FALSE
    jne short save_no_trim
    call TrimTrailingWhitespace
save_no_trim:
ENDIF

IFDEF GRANDFATHERPAD
    mov rcx,rbx
    call IsRtfPath
    test eax,eax
    jnz save_capture_rtf
ENDIF

    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    js save_fail
    mov g_char_count,eax
    mov r8d,eax
    add r8,2                        ; room for a leading BOM and terminating NUL
    shl r8,1
    call AllocateBuffer
    mov rsi,rax
    test rax,rax
    jz save_fail
    mov rcx,g_editor
    lea rdx,[rsi+2]
    mov r8d,g_char_count
    inc r8d
    call GetWindowTextW
    test eax,eax
    jnz short save_have_text
    cmp g_char_count,0
    jne save_fail
save_have_text:
    mov g_char_count,eax

IFDEF FAMILYPAD
    ; Normalize line endings in place first. RichEdit emits CRLF pairs; the
    ; Unix and classic Mac modes drop one character of every pair.
    cmp g_eol,EOL_CRLF
    je family_eol_done
    lea r10,[rsi+2]                 ; read cursor
    mov r11,r10                     ; write cursor
    mov ecx,g_char_count
    xor edx,edx                     ; kept count
family_eol_loop:
    test ecx,ecx
    jz family_eol_finish
    movzx eax,word ptr [r10]
    cmp eax,0Dh
    jne family_eol_store
    cmp ecx,1
    je family_eol_store
    cmp word ptr [r10+2],0Ah
    jne family_eol_store
    cmp g_eol,EOL_LF
    jne family_eol_keep_cr
    add r10,2                       ; drop the CR, keep the LF
    dec ecx
    jmp family_eol_loop
family_eol_keep_cr:
    mov word ptr [r11],0Dh          ; keep the CR, drop the LF
    add r11,2
    inc edx
    add r10,4
    sub ecx,2
    jmp family_eol_loop
family_eol_store:
    mov word ptr [r11],ax
    add r11,2
    inc edx
    add r10,2
    dec ecx
    jmp family_eol_loop
family_eol_finish:
    mov g_char_count,edx
family_eol_done:

    cmp g_encoding,ENC_UTF16_LE
    je family_save_utf16
    cmp g_encoding,ENC_UTF16_BE
    je family_save_utf16
    cmp g_char_count,0
    jne short family_save_multibyte
    cmp g_encoding,ENC_UTF8_BOM
    jne save_encoded
    mov dword ptr [rsi],00BFBBEFh
    mov g_data_size,3
    jmp family_use_wide_buffer
family_save_multibyte:
    cmp g_encoding,ENC_ANSI
    je family_save_ansi

    ; UTF-8, optionally prefixed with a BOM.
    mov ecx,CP_UTF8
    xor edx,edx
    lea r8,[rsi+2]
    mov r9d,g_char_count
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],NULL
    mov qword ptr [rsp+56],NULL
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    mov g_data_size,eax
    xor r8d,r8d
    cmp g_encoding,ENC_UTF8_BOM
    jne family_utf8_alloc
    mov r8d,3
family_utf8_alloc:
    mov dword ptr [rsp+80],r8d      ; BOM byte count
    mov eax,g_data_size
    add r8,rax
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz save_fail
    cmp dword ptr [rsp+80],0
    je family_utf8_convert
    mov byte ptr [rdi+0],0EFh
    mov byte ptr [rdi+1],0BBh
    mov byte ptr [rdi+2],0BFh
family_utf8_convert:
    mov ecx,CP_UTF8
    xor edx,edx
    lea r8,[rsi+2]
    mov r9d,g_char_count
    mov eax,dword ptr [rsp+80]
    lea rax,[rdi+rax]
    mov qword ptr [rsp+32],rax
    mov eax,g_data_size
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],NULL
    mov qword ptr [rsp+56],NULL
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    mov eax,dword ptr [rsp+80]
    add g_data_size,eax
    jmp save_make_temp

family_save_utf16:
    ; RichEdit supplied UTF-16LE. Reuse the capture for either byte order.
    mov ecx,g_char_count
    lea eax,[rcx*2+2]
    mov g_data_size,eax
    mov word ptr [rsi],0FEFFh
    cmp g_encoding,ENC_UTF16_BE
    jne short family_use_wide_buffer
    mov word ptr [rsi],0FFFEh
family_utf16be_swap:
    test ecx,ecx
    jz short family_use_wide_buffer
    rol word ptr [rsi+rcx*2],8
    dec ecx
    jmp short family_utf16be_swap
family_use_wide_buffer:
    mov rdi,rsi
    xor esi,esi                     ; only RDI owns this allocation now
    jmp save_make_temp

family_save_ansi:
    mov dword ptr [rsp+80],0        ; lpUsedDefaultChar target
    mov ecx,CP_ACP
    mov edx,WC_NO_BEST_FIT_CHARS
    lea r8,[rsi+2]
    mov r9d,g_char_count
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],NULL
    lea rax,[rsp+80]
    mov qword ptr [rsp+56],rax
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    mov g_data_size,eax
    cmp dword ptr [rsp+80],0
    je family_ansi_alloc
    ; Lossy conversion: get explicit consent before flattening characters.
    lea rdx,sAnsiLossPrompt
    mov r9d,MB_YESNO or MB_ICONWARNING
    call EditorMessageBox
    cmp eax,IDYES
    jne family_ansi_cancel
family_ansi_alloc:
    mov r8d,g_data_size
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz save_fail
    mov ecx,CP_ACP
    mov edx,WC_NO_BEST_FIT_CHARS
    lea r8,[rsi+2]
    mov r9d,g_char_count
    mov qword ptr [rsp+32],rdi
    mov eax,g_data_size
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],NULL
    mov qword ptr [rsp+56],NULL
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    jmp save_make_temp
family_ansi_cancel:
    jmp save_cleanup                ; user declined: quiet cancel, no error box
ELSE
    cmp g_char_count,0
    je save_encoded
    mov ecx,CP_UTF8
    xor edx,edx
    lea r8,[rsi+2]
    mov r9d,g_char_count
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],NULL
    mov qword ptr [rsp+56],NULL
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    mov g_data_size,eax
    mov r8d,eax
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz save_fail
    mov ecx,CP_UTF8
    xor edx,edx
    lea r8,[rsi+2]
    mov r9d,g_char_count
    mov qword ptr [rsp+32],rdi
    mov eax,g_data_size
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],NULL
    mov qword ptr [rsp+56],NULL
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    jmp save_make_temp
ENDIF
save_encoded:
    mov g_data_size,0
    jmp save_make_temp

IFDEF GRANDFATHERPAD
save_capture_rtf:
    mov qword ptr [g_stream_state+0],0
    mov qword ptr [g_stream_state+8],0
    mov qword ptr [g_stream_state+16],0
    mov qword ptr [g_stream_state+24],0
    lea rax,g_stream_state
    mov qword ptr [g_editstream+0],rax
    mov dword ptr [g_editstream+8],0
    lea rax,StreamOutCallback
    mov qword ptr [g_editstream+12],rax
    mov edx,EM_STREAMOUT
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendEditorMessage
    mov rdi,qword ptr [g_stream_state+0]
    mov qword ptr [g_stream_state+0],0 ; cleanup owns even a partial capture
    test rdi,rdi
    jz save_fail
    cmp dword ptr [g_editstream+8],0
    jne save_fail
    cmp dword ptr [g_stream_state+12],0
    jne save_fail
    mov eax,dword ptr [g_stream_state+8]
    mov g_data_size,eax
ENDIF

save_make_temp:
    mov rcx,rbx
    call CreateSaveTemp
    mov qword ptr [rsp+64],rax
    cmp rax,INVALID_HANDLE_VALUE
    je save_fail

    mov g_total,0
save_write_loop:
    mov eax,g_total
    cmp eax,g_data_size
    jae short save_flush
    mov rcx,qword ptr [rsp+64]
    lea rdx,[rdi+rax]
    mov r8d,g_data_size
    sub r8d,eax
    lea r9,g_io_count
    mov qword ptr [rsp+32],NULL
    call WriteFile
    test eax,eax
    jz save_fail
    cmp g_io_count,0
    je save_fail
    mov eax,g_io_count
    add g_total,eax
    jmp save_write_loop
save_flush:
    mov rcx,qword ptr [rsp+64]
    call FlushFileBuffers
    test eax,eax
    jz save_fail
    mov rcx,qword ptr [rsp+64]
    call CloseHandle
    mov qword ptr [rsp+64],INVALID_HANDLE_VALUE
    test eax,eax
    jz save_fail

IFDEF FAMILYCODEPAD
    ; Notepad++-style backup: duplicate the existing target as name.bak before
    ; the atomic replace. A missing target or failed copy is not fatal.
    cmp dword ptr [rsp+84],FALSE
    jne short save_no_backup
    cmp g_backup_on_save,FALSE
    je short save_no_backup
    lea rcx,g_backup_path
    mov rdx,rbx
    call lstrcpyW
    lea rcx,g_backup_path
    lea rdx,sBakSuffix
    call lstrcatW
    mov rcx,rbx
    lea rdx,g_backup_path
    xor r8d,r8d
    call CopyFileW
save_no_backup:
ENDIF
    lea rcx,g_temp_path
    mov rdx,rbx
    mov r8d,MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH
    call MoveFileExW
    test eax,eax
    jz save_fail

    cmp dword ptr [rsp+84],FALSE
    jne save_succeeded
    lea rax,g_path
    cmp rbx,rax
    je short save_path_done
    lea rcx,g_path
    mov rdx,rbx
    call lstrcpyW
save_path_done:
    mov g_dirty,FALSE
IFDEF FAMILYCODEPAD
    call DetectLanguageFromPath
    lea rcx,g_path
    call MruAdd
ENDIF
    call UpdateTitle
IFDEF FAMILYPAD
    mov rcx,rbx
    xor edx,edx
    lea r8,g_fad
    call GetFileAttributesExW
    test eax,eax
    jz family_save_time_done
    mov eax,dword ptr [g_fad+20]
    mov edx,dword ptr [g_fad+24]
    shl rdx,32
    or rax,rdx
    mov g_file_time,rax
family_save_time_done:
    call StatusRefresh
ENDIF
IFDEF FATHERPAD
    call SyncActiveMetadata
ENDIF
save_succeeded:
    mov dword ptr [rsp+72],TRUE
    jmp short save_cleanup

save_fail:
    mov dword ptr [rsp+76],TRUE
save_cleanup:
    cmp qword ptr [rsp+64],INVALID_HANDLE_VALUE
    je short save_delete_temp
    mov rcx,qword ptr [rsp+64]
    call CloseHandle
save_delete_temp:
    cmp dword ptr [rsp+72],TRUE
    je short save_free_utf8
    cmp word ptr g_temp_path,0
    je short save_free_utf8
    lea rcx,g_temp_path
    call DeleteFileW
save_free_utf8:
    test rdi,rdi
    jz short save_free_wide
    mov r8,rdi
    call FreeBuffer
save_free_wide:
    test rsi,rsi
    jz short save_report
    mov r8,rsi
    call FreeBuffer
save_report:
    cmp dword ptr [rsp+76],FALSE
    je short save_return
    mov rcx,g_main
    lea rdx,sSaveError
    cmp dword ptr [rsp+84],FALSE
    je short save_show_error
    lea rdx,sExportRtfFailed
save_show_error:
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
save_return:
    mov eax,dword ptr [rsp+72]
    add rsp,96
    pop rdi
    pop rsi
    pop rbx
    ret
WriteDocument ENDP

SaveAsDocument PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp word ptr g_path,0
    je short save_as_empty
    lea rcx,g_dialog_path
    lea rdx,g_path
    call lstrcpyW
    jmp short save_as_choose
save_as_empty:
    mov word ptr g_dialog_path,0
save_as_choose:
    mov ecx,TRUE
    call SelectPath
    test eax,eax
    jz short save_as_done
    lea rcx,g_dialog_path
    call SavePath
save_as_done:
    add rsp,40
    ret
SaveAsDocument ENDP

SaveCurrent PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp word ptr g_path,0
    je short save_current_as
    lea rcx,g_path
    call SavePath
    jmp short save_current_done
save_current_as:
    call SaveAsDocument
save_current_done:
    add rsp,40
    ret
SaveCurrent ENDP

MaybeSave PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    cmp g_dirty,FALSE
    jne short maybe_prompt
    mov eax,TRUE
    jmp short maybe_done
maybe_prompt:
    lea rdx,sPrompt
    mov r9d,MB_YESNOCANCEL or MB_ICONWARNING
    call EditorMessageBox
    cmp eax,IDCANCEL
    je short maybe_cancel
    cmp eax,IDYES
    jne short maybe_accept
    call SaveCurrent
    jmp short maybe_done
maybe_accept:
    mov eax,TRUE
    jmp short maybe_done
maybe_cancel:
    xor eax,eax
maybe_done:
    add rsp,40
    ret
MaybeSave ENDP

NewDocument PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    call MaybeSave
    test eax,eax
    jz new_done
    mov g_suppress,TRUE
    mov rcx,g_editor
    lea rdx,sEmpty
    call SetWindowTextW
    mov g_suppress,FALSE
    mov word ptr g_path,0
    mov g_dirty,FALSE
IFDEF FAMILYPAD
    mov g_encoding,ENC_UTF8
    mov g_eol,EOL_CRLF
    mov g_file_time,0
IFDEF FAMILYCODEPAD
    mov ecx,LANG_PYTHON
    call SetLanguageMode
ENDIF
    call UpdateEncodingMenu
    call UpdateEolMenu
    call StatusRefresh
ENDIF
    call UpdateTitle
IFDEF FATHERPAD
    call DiscardActiveBuffer
    call SyncActiveMetadata
ENDIF
    call FocusEditor
new_done:
    add rsp,40
    ret
NewDocument ENDP

OpenDocument PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog

    call MaybeSave
    test eax,eax
    jz short open_done
    mov word ptr g_dialog_path,0
    xor ecx,ecx
    call SelectPath
    test eax,eax
    jz short open_done
    lea rcx,g_dialog_path
    call LoadPath
open_done:
    add rsp,40
    ret
OpenDocument ENDP

LoadCommandLineFile PROC FRAME
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,40
    .allocstack 40
    .endprolog

    call GetCommandLineW
    mov rsi,rax
cmd_skip_leading:
    movzx eax,word ptr [rsi]
    cmp eax,' '
    je short cmd_leading_next
    cmp eax,9
    jne short cmd_skip_program
cmd_leading_next:
    add rsi,2
    jmp short cmd_skip_leading

cmd_skip_program:
    cmp ax,'"'
    jne short cmd_program_plain
    add rsi,2
cmd_program_quoted_loop:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz cmd_done
    add rsi,2
    cmp ax,'"'
    jne short cmd_program_quoted_loop
    jmp short cmd_skip_separator
cmd_program_plain:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short cmd_done
    cmp eax,' '
    jbe short cmd_skip_separator
    add rsi,2
    jmp short cmd_program_plain

cmd_skip_separator:
    movzx eax,word ptr [rsi]
    cmp eax,' '
    je short cmd_separator_next
    cmp eax,9
    jne short cmd_copy_argument
cmd_separator_next:
    add rsi,2
    jmp short cmd_skip_separator

cmd_copy_argument:
    test eax,eax
    jz short cmd_done
    xor r8d,r8d
    cmp ax,'"'
    jne short cmd_copy_start
    mov r8d,TRUE
    add rsi,2
cmd_copy_start:
    lea rdi,g_dialog_path
    mov ecx,259
cmd_copy_loop:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short cmd_copy_end
    test r8d,r8d
    jz short cmd_plain_end_check
    cmp ax,'"'
    je short cmd_copy_end
    jmp short cmd_store
cmd_plain_end_check:
    cmp eax,' '
    jbe short cmd_copy_end
cmd_store:
    mov word ptr [rdi],ax
    add rsi,2
    add rdi,2
    dec ecx
    jnz short cmd_copy_loop
cmd_copy_end:
    mov word ptr [rdi],0
    lea rcx,g_dialog_path
    call LoadPath
cmd_done:
    add rsp,40
    pop rdi
    pop rsi
    ret
LoadCommandLineFile ENDP

IFDEF FAMILYCODEPAD
; -----------------------------------------------------------------------------
; FamilyCodePad language engine, code runner and native syntax colorizer.
; No scripting engine or editor framework is embedded; every token is scanned
; and formatted here through the RichEdit ABI.
; -----------------------------------------------------------------------------

CompareExtension PROC                    ; RCX/RDX = zero-terminated strings
compare_ext_loop:
    movzx eax,word ptr [rcx]
    movzx r8d,word ptr [rdx]
    cmp eax,'A'
    jb short compare_ext_left_ready
    cmp eax,'Z'
    ja short compare_ext_left_ready
    add eax,32
compare_ext_left_ready:
    cmp r8d,'A'
    jb short compare_ext_right_ready
    cmp r8d,'Z'
    ja short compare_ext_right_ready
    add r8d,32
compare_ext_right_ready:
    cmp eax,r8d
    jne short compare_ext_no
    test eax,eax
    jz short compare_ext_yes
    add rcx,2
    add rdx,2
    jmp short compare_ext_loop
compare_ext_yes:
    mov eax,TRUE
    ret
compare_ext_no:
    xor eax,eax
    ret
CompareExtension ENDP

DetectLanguageFromPath PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog
    lea rsi,g_path
    xor ebx,ebx
detect_ext_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short detect_ext_ready
    cmp ax,'.'
    jne short detect_ext_separator
    lea rbx,[rsi+2]
    jmp short detect_ext_next
detect_ext_separator:
    cmp ax,'\'
    je short detect_ext_reset
    cmp ax,'/'
    jne short detect_ext_next
detect_ext_reset:
    xor ebx,ebx
detect_ext_next:
    add rsi,2
    jmp short detect_ext_scan
detect_ext_ready:
    test rbx,rbx
    jz detect_ext_text
    lea rsi,ExtensionTable
detect_ext_lookup:
    movzx edx,word ptr [rsi]
    lea rax,UiTextBase
    add rdx,rax
    mov rcx,rbx
    call CompareExtension
    test eax,eax
    jnz detect_ext_found
    add rsi,4
    lea rax,ExtensionTableEnd
    cmp rsi,rax
    jb detect_ext_lookup
detect_ext_text:
    mov ecx,LANG_TEXT
    jmp detect_ext_apply
detect_ext_found:
    movzx ecx,word ptr [rsi+2]
detect_ext_apply:
    call SetLanguageMode
    add rsp,40
    pop rsi
    pop rbx
    ret
DetectLanguageFromPath ENDP

KeywordMatch PROC                       ; RCX=UTF-16 token, EDX=length
    mov eax,g_language
    cmp eax,LANG_MAX
    ja keyword_no
    lea r11,LangKeywordOffsets
    movzx eax,word ptr [r11+rax*2]
    lea r10,KeywordData
    add r10,rax
keyword_entry_loop:
    movzx r8d,byte ptr [r10]
    test r8d,r8d
    jz keyword_no
    inc r10
    cmp edx,r8d
    jne keyword_entry_next
    xor r9d,r9d
keyword_char_loop:
    movzx eax,word ptr [rcx+r9*2]
    cmp eax,'A'
    jb keyword_compare
    cmp eax,'Z'
    ja keyword_compare
    add eax,'a'-'A'
keyword_compare:
    movzx r11d,byte ptr [r10+r9]
    cmp eax,r11d
    jne keyword_entry_next
    inc r9d
    cmp r9d,r8d
    jb keyword_char_loop
    mov eax,TRUE
    ret
keyword_entry_next:
    add r10,r8
    jmp keyword_entry_loop
keyword_no:
    xor eax,eax
    ret
KeywordMatch ENDP

ApplySyntaxRange PROC FRAME              ; ECX=start, EDX=end, R8D=token class
    sub rsp,56
    .allocstack 56
    .endprolog
    cmp edx,ecx
    jbe syntax_range_done
    mov dword ptr [rsp+40],ecx
    mov dword ptr [rsp+44],edx
    mov dword ptr [rsp+48],r8d
    mov dword ptr [g_textrange+0],ecx
    mov dword ptr [g_textrange+4],edx
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov dword ptr [g_charformat+4],CFM_COLOR
    ; Token colors come from the live theme row, not from fixed palettes.
    mov eax,dword ptr [rsp+48]
    cmp eax,SYNTAX_KEYWORD
    je short syntax_pick_keyword
    cmp eax,SYNTAX_STRING
    je short syntax_pick_string
    cmp eax,SYNTAX_COMMENT
    je short syntax_pick_comment
    cmp eax,SYNTAX_NUMBER
    je short syntax_pick_number
    mov eax,g_clr_tag
    jmp short syntax_color_ready
syntax_pick_keyword:
    mov eax,g_clr_kw
    jmp short syntax_color_ready
syntax_pick_string:
    mov eax,g_clr_str
    jmp short syntax_color_ready
syntax_pick_comment:
    mov eax,g_clr_cmt
    jmp short syntax_color_ready
syntax_pick_number:
    mov eax,g_clr_num
syntax_color_ready:
    mov dword ptr [g_charformat+20],eax
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendEditorMessage
syntax_range_done:
    add rsp,56
    ret
ApplySyntaxRange ENDP

HighlightDocument PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,64
    .allocstack 64
    .endprolog
    cmp g_editor,0
    je syntax_document_done
    ; A plain-language RTF already has authored color runs. Loading or
    ; restoring that tab must not replace them with the code theme.
    cmp g_language,LANG_TEXT
    jne short syntax_check_size
    lea rcx,g_path
    call IsRtfPath
    test eax,eax
    jnz syntax_document_done
syntax_check_size:
    ; RichEdit applies each colored token as a separate formatting run. Skip
    ; that expensive pass for very large sources so file opening stays fast;
    ; all editing, search, navigation and save operations remain available.
    mov rcx,g_editor
    call GetWindowTextLengthW
    cmp eax,MAX_SYNTAX_CHARS
    ja syntax_document_done
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov g_suppress,TRUE
    mov edx,WM_SETREDRAW
    call SendEditorCommand

    ; Normalize the entire code surface before layering token colors.
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov dword ptr [g_charformat+4],CFM_COLOR
    mov eax,g_clr_fg
    mov dword ptr [g_charformat+20],eax
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_ALL
    lea r9,g_charformat
    call SendEditorMessage
    cmp g_language,LANG_TEXT
    je syntax_document_restore

    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    mov r14d,eax
    cmp r14d,6000
    jbe short syntax_line_count_ready
    mov r14d,6000
syntax_line_count_ready:
    xor r15d,r15d
syntax_line_loop:
    cmp r15d,r14d
    jae syntax_document_restore
    mov edx,EM_LINEINDEX
    mov r8d,r15d
    xor r9d,r9d
    call SendEditorMessage
    test eax,eax
    js syntax_document_restore
    mov r12d,eax
    mov edx,EM_LINELENGTH
    mov r8d,r12d
    xor r9d,r9d
    call SendEditorMessage
    mov r13d,eax
    cmp r13d,4094
    jbe short syntax_line_length_ready
    mov r13d,4094
syntax_line_length_ready:
    test r13d,r13d
    jz syntax_next_line
    mov dword ptr [g_textrange+0],r12d
    lea eax,[r12+r13]
    mov dword ptr [g_textrange+4],eax
    lea rax,g_syntax_line
    mov qword ptr [g_textrange+8],rax
    mov word ptr [rax+r13*2],0
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov r13d,eax
    lea rbx,g_syntax_line
    xor edi,edi

syntax_scan_loop:
    cmp edi,r13d
    jae syntax_next_line
    movzx eax,word ptr [rbx+rdi*2]

    ; Single-line comments follow the trait row of the active language: one
    ; marker character, or a two-character sequence such as //, -- or ::.
    mov ecx,g_lc1
    test ecx,ecx
    jz short syntax_probe_web_tag
    cmp eax,ecx
    jne short syntax_probe_web_tag
    mov ecx,g_lc2
    test ecx,ecx
    jz syntax_comment_rest
    lea edx,[rdi+1]
    cmp edx,r13d
    jae short syntax_probe_web_tag
    movzx r8d,word ptr [rbx+rdx*2]
    cmp r8d,ecx
    je syntax_comment_rest

syntax_probe_web_tag:
    test g_lang_flags,LTF_WEB_TAGS
    jz short syntax_probe_markdown
    cmp ax,'<'
    jne short syntax_probe_string
    mov dword ptr [rsp+40],edi
    inc edi
syntax_web_tag_loop:
    cmp edi,r13d
    jae short syntax_web_tag_apply
    cmp word ptr [rbx+rdi*2],'>'
    je short syntax_web_tag_close
    inc edi
    jmp short syntax_web_tag_loop
syntax_web_tag_close:
    inc edi
syntax_web_tag_apply:
    mov ecx,r12d
    add ecx,dword ptr [rsp+40]
    lea edx,[r12+rdi]
    mov r8d,SYNTAX_TAG
    call ApplySyntaxRange
    jmp syntax_scan_loop

syntax_probe_markdown:
    ; Markdown styling: a heading or blockquote marker at the first column
    ; paints the whole line in the tag color.
    test g_lang_flags,LTF_MARKDOWN
    jz short syntax_probe_string
    test edi,edi
    jnz short syntax_probe_string
    cmp ax,'#'
    je short syntax_md_heading
    cmp ax,'>'
    jne short syntax_probe_string
syntax_md_heading:
    mov ecx,r12d
    lea edx,[r12+r13]
    mov r8d,SYNTAX_TAG
    call ApplySyntaxRange
    mov edi,r13d
    jmp syntax_scan_loop

syntax_probe_string:
    cmp ax,'"'
    je short syntax_string_start
    cmp ax,027h
    je short syntax_string_start
    mov ecx,g_extra_quote
    test ecx,ecx
    jz short syntax_probe_number
    cmp eax,ecx
    jne short syntax_probe_number
syntax_string_start:
    mov dword ptr [rsp+40],edi
    mov esi,eax
    inc edi
syntax_string_loop:
    cmp edi,r13d
    jae short syntax_string_apply
    movzx eax,word ptr [rbx+rdi*2]
    cmp ax,'\'
    jne short syntax_string_quote
    add edi,2
    cmp edi,r13d
    jbe short syntax_string_loop
    mov edi,r13d
    jmp short syntax_string_apply
syntax_string_quote:
    inc edi
    cmp eax,esi
    jne short syntax_string_loop
syntax_string_apply:
    mov ecx,r12d
    add ecx,dword ptr [rsp+40]
    lea edx,[r12+rdi]
    mov r8d,SYNTAX_STRING
    call ApplySyntaxRange
    jmp syntax_scan_loop

syntax_probe_number:
    cmp ax,'0'
    jb short syntax_probe_word
    cmp ax,'9'
    ja short syntax_probe_word
    mov dword ptr [rsp+40],edi
    inc edi
syntax_number_loop:
    cmp edi,r13d
    jae short syntax_number_apply
    movzx eax,word ptr [rbx+rdi*2]
    cmp ax,'0'
    jb short syntax_number_alpha
    cmp ax,'9'
    jbe short syntax_number_next
syntax_number_alpha:
    cmp ax,'.'
    je short syntax_number_next
    cmp ax,'_'
    je short syntax_number_next
    cmp ax,'A'
    jb short syntax_number_apply
    cmp ax,'Z'
    jbe short syntax_number_next
    cmp ax,'a'
    jb short syntax_number_apply
    cmp ax,'z'
    ja short syntax_number_apply
syntax_number_next:
    inc edi
    jmp short syntax_number_loop
syntax_number_apply:
    mov ecx,r12d
    add ecx,dword ptr [rsp+40]
    lea edx,[r12+rdi]
    mov r8d,SYNTAX_NUMBER
    call ApplySyntaxRange
    jmp syntax_scan_loop

syntax_probe_word:
    cmp ax,'_'
    je short syntax_word_start
    cmp ax,'A'
    jb syntax_plain_char
    cmp ax,'Z'
    jbe short syntax_word_start
    cmp ax,'a'
    jb syntax_plain_char
    cmp ax,'z'
    ja syntax_plain_char
syntax_word_start:
    mov dword ptr [rsp+40],edi
    inc edi
syntax_word_loop:
    cmp edi,r13d
    jae short syntax_word_ready
    movzx eax,word ptr [rbx+rdi*2]
    cmp ax,'_'
    je short syntax_word_next
    cmp ax,'0'
    jb short syntax_word_alpha
    cmp ax,'9'
    jbe short syntax_word_next
syntax_word_alpha:
    cmp ax,'A'
    jb short syntax_word_ready
    cmp ax,'Z'
    jbe short syntax_word_next
    cmp ax,'a'
    jb short syntax_word_ready
    cmp ax,'z'
    ja short syntax_word_ready
syntax_word_next:
    inc edi
    jmp short syntax_word_loop
syntax_word_ready:
    mov eax,dword ptr [rsp+40]
    lea rcx,[rbx+rax*2]
    mov edx,edi
    sub edx,eax
    call KeywordMatch
    test eax,eax
    jnz short syntax_word_keyword
    ; Non-keyword followed by '(' is styled as a function call/definition.
    mov ecx,edi
syntax_function_space:
    cmp ecx,r13d
    jae syntax_scan_loop
    cmp word ptr [rbx+rcx*2],' '
    jne short syntax_function_probe
    inc ecx
    jmp short syntax_function_space
syntax_function_probe:
    cmp word ptr [rbx+rcx*2],'('
    jne syntax_scan_loop
    mov r8d,SYNTAX_TAG
    jmp short syntax_word_apply
syntax_word_keyword:
    mov r8d,SYNTAX_KEYWORD
syntax_word_apply:
    mov ecx,r12d
    add ecx,dword ptr [rsp+40]
    lea edx,[r12+rdi]
    call ApplySyntaxRange
    jmp syntax_scan_loop

syntax_plain_char:
    inc edi
    jmp syntax_scan_loop

syntax_comment_rest:
    mov ecx,r12d
    add ecx,edi
    lea edx,[r12+r13]
    mov r8d,SYNTAX_COMMENT
    call ApplySyntaxRange
    mov edi,r13d
    jmp syntax_scan_loop

syntax_next_line:
    inc r15d
    jmp syntax_line_loop

syntax_document_restore:
    mov eax,dword ptr [rsp+48]
    mov dword ptr [g_textrange+0],eax
    mov eax,dword ptr [rsp+52]
    mov dword ptr [g_textrange+4],eax
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov edx,WM_SETREDRAW
    mov r8d,TRUE
    xor r9d,r9d
    call SendEditorMessage
    mov g_suppress,FALSE
    mov rcx,g_editor
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    call StatusRefresh
syntax_document_done:
    add rsp,64
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
HighlightDocument ENDP

UpdateLanguageUi PROC FRAME
    sub rsp,168
    .allocstack 168
    .endprolog
    mov eax,g_language
    cmp eax,LANG_MAX
    jbe short language_ui_valid
    mov g_language,LANG_TEXT
    xor eax,eax
language_ui_valid:
    ; Comment markers, scanner flags and string quirks come from LangTraits.
    imul edx,eax,24
    lea rcx,LangTraits
    add rcx,rdx
    movzx edx,word ptr [rcx+6]
    mov g_comment_marker_len,edx
    mov rdx,qword ptr [rcx+16]
    mov g_comment_prefix_ptr,rdx
    movzx edx,word ptr [rcx+0]
    mov g_lc1,edx
    movzx edx,word ptr [rcx+2]
    mov g_lc2,edx
    movzx edx,word ptr [rcx+4]
    mov g_lang_flags,edx
    movzx edx,word ptr [rcx+8]
    mov g_extra_quote,edx
    mov rcx,g_language_menu
    test rcx,rcx
    jz short language_ui_button
    mov edx,ID_LANG_FIRST
    mov r8d,ID_LANG_LAST
    mov r9d,ID_LANG_FIRST
    add r9d,g_language
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
language_ui_button:
    mov rcx,g_code_lang_button
    test rcx,rcx
    jz short language_ui_status
    mov eax,g_language
    lea r8,LangNames
    mov r8,qword ptr [r8+rax*8]
    lea rcx,[rsp+40]
    lea rdx,sLanguageButtonFmt
    call wsprintfW
    mov rcx,g_code_lang_button
    lea rdx,[rsp+40]
    call SetWindowTextW
    mov rcx,g_code_lang_button
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
language_ui_status:
    call StatusRefresh
    add rsp,168
    ret
UpdateLanguageUi ENDP

SetLanguageMode PROC FRAME               ; ECX = LANG_*
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp ecx,LANG_MAX
    jbe short set_language_valid
    xor ecx,ecx
set_language_valid:
    mov g_language,ecx
    cmp g_tab_count,0
    je short set_language_ui
    mov eax,g_tab_active
    lea rdx,g_tab_language
    mov dword ptr [rdx+rax*4],ecx
set_language_ui:
    call UpdateLanguageUi
    call HighlightDocument
    add rsp,40
    ret
SetLanguageMode ENDP

; F6 moves between the editor and toolbar. Within the toolbar, Tab/Shift+Tab
; and the arrow keys reach each visible control; Enter activates its command.
ToolbarKey PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rax,qword ptr [g_msg]
    mov ecx,dword ptr [g_msg+16]
    cmp rax,g_editor
    jne short toolbar_key_find
    cmp ecx,075h                    ; F6
    jne toolbar_key_pass
    cmp g_toolbar_count,0
    je toolbar_key_pass
    xor ebx,ebx
    jmp short toolbar_key_focus
toolbar_key_find:
    xor ebx,ebx
    lea rdx,g_code_run_button
toolbar_key_scan:
    cmp ebx,g_toolbar_count
    jae toolbar_key_pass
    cmp qword ptr [rdx+rbx*8],rax
    je short toolbar_key_found
    inc ebx
    jmp short toolbar_key_scan
toolbar_key_found:
    cmp ecx,075h
    je short toolbar_key_editor
    cmp ecx,VK_ESCAPE
    je short toolbar_key_editor
    cmp ecx,0Dh                     ; Enter
    je short toolbar_key_click
    cmp ecx,025h                    ; Left
    je short toolbar_key_prev
    cmp ecx,027h                    ; Right
    je short toolbar_key_next
    cmp ecx,9                       ; Tab
    jne short toolbar_key_pass
    mov ecx,VK_CONTROL
    call GetKeyState
    test ax,8000h
    jnz short toolbar_key_pass
    mov ecx,10h                     ; Shift
    call GetKeyState
    test ax,8000h
    jz short toolbar_key_next
toolbar_key_prev:
    dec ebx
    jns short toolbar_key_focus
    jmp short toolbar_key_editor
toolbar_key_next:
    inc ebx
    cmp ebx,g_toolbar_count
    jae short toolbar_key_editor
toolbar_key_focus:
    lea rdx,g_code_run_button
    mov rcx,qword ptr [rdx+rbx*8]
    jmp short toolbar_key_set
toolbar_key_editor:
    mov rcx,g_editor
toolbar_key_set:
    call SetFocus
    jmp short toolbar_key_handled
toolbar_key_click:
    mov rcx,rax
    mov edx,00F5h                   ; BM_CLICK
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
toolbar_key_handled:
    mov eax,TRUE
    jmp short toolbar_key_done
toolbar_key_pass:
    xor eax,eax
toolbar_key_done:
    add rsp,32
    pop rbx
    ret
ToolbarKey ENDP

CreateToolbarFont PROC FRAME
    sub rsp,536                     ; shadow space + NONCLIENTMETRICSW
    .allocstack 536
    .endprolog
    mov dword ptr [rsp+32],504
    mov ecx,41                      ; SPI_GETNONCLIENTMETRICS
    mov edx,504
    lea r8,[rsp+32]
    xor r9d,r9d
    call SystemParametersInfoW
    test eax,eax
    jz short toolbar_font_done
    lea rcx,[rsp+32+224]            ; lfMenuFont follows the menu dimensions
    call CreateFontIndirectW
toolbar_font_done:
    add rsp,536
    ret
CreateToolbarFont ENDP

CreateCodeButton PROC FRAME              ; RCX=caption, EDX=id; returns HWND
    push rbx
    .pushreg rbx
    sub rsp,96
    .allocstack 96
    .endprolog
    mov rbx,rcx
    mov dword ptr [rsp+92],edx
    xor ecx,ecx
    lea rdx,sButtonClass
    mov r8,rbx
    mov r9d,WS_CHILD or WS_VISIBLE or 00010000h or BS_OWNERDRAW ; WS_TABSTOP
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,g_main
    mov qword ptr [rsp+64],rax
    mov eax,dword ptr [rsp+92]
    mov qword ptr [rsp+72],rax
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    add rsp,96
    pop rbx
    ret
CreateCodeButton ENDP

InsertCodeSnippet PROC FRAME             ; RCX = UTF-16 snippet
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rbx,rcx
    mov ecx,LANG_PYTHON
    call SetLanguageMode
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rbx
    call SendEditorMessage
    call FocusEditor
    add rsp,32
    pop rbx
    ret
InsertCodeSnippet ENDP

; Smart source-code pairs for (), [], {}, double quotes and single quotes.
; Typing an existing closer advances over it instead of duplicating it.
AutoPairCharacter PROC FRAME             ; ECX = typed UTF-16 character
    push rbx
    .pushreg rbx
    sub rsp,64
    .allocstack 64
    .endprolog
    mov ebx,ecx
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov eax,dword ptr [rsp+40]
    cmp eax,dword ptr [rsp+44]
    jne auto_pair_unhandled

    cmp ebx,')'
    je short auto_pair_probe_closer
    cmp ebx,']'
    je short auto_pair_probe_closer
    cmp ebx,'}'
    je short auto_pair_probe_closer
    cmp ebx,'"'
    je short auto_pair_probe_closer
    cmp ebx,027h
    jne short auto_pair_probe_open
auto_pair_probe_closer:
    mov ecx,dword ptr [rsp+40]
    call GetCharAtCp
    cmp eax,ebx
    jne short auto_pair_probe_open
    inc dword ptr [rsp+40]
    mov eax,dword ptr [rsp+40]
    mov dword ptr [rsp+44],eax
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov eax,TRUE
    jmp auto_pair_done

auto_pair_probe_open:
    lea r10,sPairParen
    cmp ebx,'('
    je short auto_pair_insert
    lea r10,sPairBracket
    cmp ebx,'['
    je short auto_pair_insert
    lea r10,sPairBrace
    cmp ebx,'{'
    je short auto_pair_insert
    lea r10,sPairDouble
    cmp ebx,'"'
    je short auto_pair_insert
    lea r10,sPairSingle
    cmp ebx,027h
    jne short auto_pair_unhandled
auto_pair_insert:
    mov qword ptr [rsp+56],r10
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,qword ptr [rsp+56]
    call SendEditorMessage
    inc dword ptr [rsp+40]
    mov eax,dword ptr [rsp+40]
    mov dword ptr [rsp+44],eax
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov eax,TRUE
    jmp short auto_pair_done
auto_pair_unhandled:
    xor eax,eax
auto_pair_done:
    add rsp,64
    pop rbx
    ret
AutoPairCharacter ENDP

RunCurrentCode PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    call SaveCurrent
    test eax,eax
    jz run_code_done
    cmp word ptr g_path,0
    je run_code_need_path
    mov eax,g_language
    cmp eax,LANG_WEB
    je run_code_web
    cmp eax,LANG_PYTHON
    je short run_code_python
    cmp eax,LANG_CPP
    je short run_code_cpp
    cmp eax,LANG_JS
    je short run_code_js
    cmp eax,LANG_MASM
    je short run_code_masm
    lea rdx,sNoRunner
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
    jmp run_code_done
run_code_python:
    lea rdx,sPythonRunFmt
    jmp short run_code_format
run_code_cpp:
    call StartCompilerWorker
    jmp run_code_done
run_code_js:
    lea rdx,sJsRunFmt
    jmp short run_code_format
run_code_masm:
    lea rdx,sMasmRunFmt
run_code_format:
    lea rcx,g_run_params
    lea r8,g_path
    call wsprintfW
    mov rcx,g_main
    xor edx,edx
    lea r8,sCmdExe
    lea r9,g_run_params
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],SW_SHOWNORMAL
    call ShellExecuteW
    cmp rax,32
    jbe short run_code_failed
    jmp short run_code_done
run_code_web:
    mov rcx,g_main
    xor edx,edx
    lea r8,g_path
    xor r9d,r9d
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],SW_SHOWNORMAL
    call ShellExecuteW
    cmp rax,32
    ja short run_code_done
run_code_failed:
    lea rdx,sRunnerFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
    jmp short run_code_done
run_code_need_path:
    lea rdx,sCodeSavedFirst
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
run_code_done:
    add rsp,56
    ret
RunCurrentCode ENDP

INCLUDE Compiler.inc

OpenCodeTerminal PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    cmp word ptr g_path,0
    je short terminal_use_current
    lea rcx,g_terminal_folder
    lea rdx,g_path
    call lstrcpyW
    lea rsi,g_terminal_folder
    xor ebx,ebx
terminal_folder_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short terminal_folder_ready
    cmp ax,'\'
    je short terminal_remember_separator
    cmp ax,'/'
    jne short terminal_folder_next
terminal_remember_separator:
    mov rbx,rsi
terminal_folder_next:
    add rsi,2
    jmp short terminal_folder_scan
terminal_folder_ready:
    test rbx,rbx
    jz short terminal_use_current
    mov word ptr [rbx],0
    jmp short terminal_format
terminal_use_current:
    mov word ptr [g_terminal_folder],'.'
    mov word ptr [g_terminal_folder+2],0
terminal_format:
    lea rcx,g_run_params
    lea rdx,sTerminalFmt
    lea r8,g_terminal_folder
    call wsprintfW
    mov rcx,g_main
    xor edx,edx
    lea r8,sCmdExe
    lea r9,g_run_params
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],SW_SHOWNORMAL
    call ShellExecuteW
    cmp rax,32
    ja short terminal_done
    lea rdx,sRunnerFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
terminal_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
OpenCodeTerminal ENDP

ApplyReadOnlyState PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    mov edx,EM_SETREADONLY
    mov r8d,g_read_only
    xor r9d,r9d
    call SendEditorMessage
    mov rcx,g_file_menu
    mov edx,ID_READ_ONLY
    mov r8d,MF_BYCOMMAND or MF_UNCHECKED
    cmp g_read_only,FALSE
    je short apply_readonly_menu
    mov r8d,MF_BYCOMMAND or MF_CHECKED
apply_readonly_menu:
    call CheckMenuItem
    add rsp,40
    ret
ApplyReadOnlyState ENDP

ToggleReadOnly PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_read_only,TRUE
    mov eax,g_tab_active
    lea rdx,g_tab_readonly
    mov ecx,g_read_only
    mov dword ptr [rdx+rax*4],ecx
    call ApplyReadOnlyState
    call FocusEditor
    add rsp,40
    ret
ToggleReadOnly ENDP

ActivateTabIndex PROC FRAME              ; ECX = tab index
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,ecx
    cmp ebx,g_tab_count
    jae short activate_tab_failure
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov ecx,ebx
    call SwitchToTab
    jmp short activate_tab_done
activate_tab_failure:
    xor eax,eax
activate_tab_done:
    add rsp,32
    pop rbx
    ret
ActivateTabIndex ENDP

DuplicateCurrentTab PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_tab_count,MAX_TABS
    jae duplicate_tab_use_new
    call CaptureActiveTab
    test eax,eax
    jz duplicate_tab_done
    mov ebx,g_tab_active
    lea rax,g_tab_lengths
    mov edi,dword ptr [rax+rbx*4]
    test edi,edi
    jz duplicate_tab_use_new
    mov dword ptr [rsp+32],edi
    lea rax,g_tab_language
    mov eax,dword ptr [rax+rbx*4]
    mov dword ptr [rsp+40],eax
    lea rax,g_tab_encoding
    mov eax,dword ptr [rax+rbx*4]
    mov dword ptr [rsp+44],eax
    lea rax,g_tab_eol
    mov eax,dword ptr [rax+rbx*4]
    mov dword ptr [rsp+36],eax
    mov r8d,edi
    call AllocateBuffer
    mov rsi,rax
    test rax,rax
    jz duplicate_tab_memory
    lea rax,g_tab_buffers
    mov rax,qword ptr [rax+rbx*8]
    mov rbx,rsi
    mov rcx,rdi
    mov rdi,rbx
    mov rsi,rax
    cld
    rep movsb
    mov rsi,rbx
    call NewTab
    test eax,eax
    jz duplicate_tab_free
    mov ebx,g_tab_active
    lea rax,g_tab_buffers
    mov qword ptr [rax+rbx*8],rsi
    lea rax,g_tab_lengths
    mov edx,dword ptr [rsp+32]
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_dirty
    mov dword ptr [rax+rbx*4],TRUE
    lea rax,g_tab_language
    mov edx,dword ptr [rsp+40]
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_encoding
    mov edx,dword ptr [rsp+44]
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_eol
    mov edx,dword ptr [rsp+36]
    mov dword ptr [rax+rbx*4],edx
    lea rax,g_tab_readonly
    mov dword ptr [rax+rbx*4],FALSE
    mov ecx,ebx
    call LoadTabState
    jmp short duplicate_tab_done
duplicate_tab_use_new:
    call NewTab
    jmp short duplicate_tab_done
duplicate_tab_memory:
    call ReportMemoryError
    jmp short duplicate_tab_done
duplicate_tab_free:
    mov r8,rsi
    call FreeBuffer
duplicate_tab_done:
    call FocusEditor
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
DuplicateCurrentTab ENDP

CloseTabsToRight PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,g_tab_active
close_right_loop:
    mov eax,g_tab_count
    dec eax
    cmp ebx,eax
    jae short close_right_success
    lea ecx,[rbx+1]
    call ActivateTabIndex
    test eax,eax
    jz short close_right_failure
    call CloseCurrentTab
    test eax,eax
    jnz short close_right_loop
close_right_failure:
    mov ecx,ebx
    call ActivateTabIndex
    xor eax,eax
    jmp short close_right_done
close_right_success:
    mov ecx,ebx
    call ActivateTabIndex
    mov eax,TRUE
close_right_done:
    add rsp,32
    pop rbx
    ret
CloseTabsToRight ENDP

CloseTabsToLeft PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,g_tab_active
close_left_loop:
    test ebx,ebx
    jz short close_left_success
    xor ecx,ecx
    call ActivateTabIndex
    test eax,eax
    jz short close_left_failure
    call CloseCurrentTab
    test eax,eax
    jz short close_left_failure
    dec ebx
    jmp short close_left_loop
close_left_failure:
    mov ecx,ebx
    call ActivateTabIndex
    xor eax,eax
    jmp short close_left_done
close_left_success:
    xor ecx,ecx
    call ActivateTabIndex
    mov eax,TRUE
close_left_done:
    add rsp,32
    pop rbx
    ret
CloseTabsToLeft ENDP

CloseOtherTabs PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    call CloseTabsToRight
    test eax,eax
    jz short close_others_done
    call CloseTabsToLeft
close_others_done:
    add rsp,40
    ret
CloseOtherTabs ENDP

CopyWideTextToClipboard PROC FRAME       ; RCX = NUL-terminated UTF-16
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,40
    .allocstack 40
    .endprolog
    mov rsi,rcx
    xor r12d,r12d
clipboard_count_loop:
    cmp word ptr [rsi+r12*2],0
    je short clipboard_count_ready
    inc r12d
    jmp short clipboard_count_loop
clipboard_count_ready:
    mov ecx,GMEM_MOVEABLE
    lea edx,[r12*2+2]
    call GlobalAlloc
    mov rbx,rax
    test rax,rax
    jz clipboard_failure
    mov rcx,rax
    call GlobalLock
    mov rdi,rax
    test rax,rax
    jz clipboard_free_failure
    mov ecx,r12d
    inc ecx
    cld
    rep movsw
    mov rcx,rbx
    call GlobalUnlock
    mov rcx,g_main
    call OpenClipboard
    test eax,eax
    jz clipboard_free_failure
    call EmptyClipboard
    mov ecx,CF_UNICODETEXT
    mov rdx,rbx
    call SetClipboardData
    test rax,rax
    jz short clipboard_close_failure
    call CloseClipboard
    mov eax,TRUE
    jmp short clipboard_done
clipboard_close_failure:
    call CloseClipboard
clipboard_free_failure:
    mov rcx,rbx
    call GlobalFree
clipboard_failure:
    xor eax,eax
clipboard_done:
    add rsp,40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
CopyWideTextToClipboard ENDP

CopyCurrentPath PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_path,0
    je short copy_path_missing
    lea rcx,g_path
    call CopyWideTextToClipboard
    test eax,eax
    jnz short copy_path_done
    lea rdx,sClipboardFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
    jmp short copy_path_done
copy_path_missing:
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
copy_path_done:
    add rsp,40
    ret
CopyCurrentPath ENDP

CopyCurrentPathPart PROC FRAME          ; ECX=0 filename, ECX=1 directory
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog
    mov ebx,ecx
    cmp word ptr g_path,0
    je copy_part_missing
    test ebx,ebx
    jnz short copy_part_directory
    lea rsi,g_path
    mov r8,rsi
copy_filename_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short copy_part_copy_filename
    cmp ax,'\'
    je short copy_filename_remember
    cmp ax,'/'
    jne short copy_filename_next
copy_filename_remember:
    lea r8,[rsi+2]
copy_filename_next:
    add rsi,2
    jmp short copy_filename_scan
copy_part_copy_filename:
    mov rcx,r8
    call CopyWideTextToClipboard
    jmp short copy_part_result

copy_part_directory:
    lea rcx,g_terminal_folder
    lea rdx,g_path
    call lstrcpyW
    lea rsi,g_terminal_folder
    xor r8d,r8d
copy_directory_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short copy_directory_ready
    cmp ax,'\'
    je short copy_directory_remember
    cmp ax,'/'
    jne short copy_directory_next
copy_directory_remember:
    mov r8,rsi
copy_directory_next:
    add rsi,2
    jmp short copy_directory_scan
copy_directory_ready:
    test r8,r8
    jz copy_part_missing
    cmp word ptr [r8-2],':'
    jne short copy_directory_terminate
    mov word ptr [r8+2],0
    jmp short copy_directory_copy
copy_directory_terminate:
    mov word ptr [r8],0
copy_directory_copy:
    lea rcx,g_terminal_folder
    call CopyWideTextToClipboard
copy_part_result:
    test eax,eax
    jnz short copy_part_done
    lea rdx,sClipboardFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
    jmp short copy_part_done
copy_part_missing:
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
copy_part_done:
    add rsp,40
    pop rsi
    pop rbx
    ret
CopyCurrentPathPart ENDP

OpenCurrentPath PROC FRAME               ; ECX=0 folder, ECX=1 default app
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov ebx,ecx
    cmp word ptr g_path,0
    je open_path_missing
    lea r8,g_path
    test ebx,ebx
    jnz short open_path_execute
    lea rcx,g_terminal_folder
    lea rdx,g_path
    call lstrcpyW
    lea rsi,g_terminal_folder
    xor r8d,r8d
open_folder_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short open_folder_ready
    cmp ax,'\'
    je short open_folder_remember
    cmp ax,'/'
    jne short open_folder_next
open_folder_remember:
    mov r8,rsi
open_folder_next:
    add rsi,2
    jmp short open_folder_scan
open_folder_ready:
    test r8,r8
    jz open_path_missing
    cmp word ptr [r8-2],':'
    jne short open_folder_terminate
    mov word ptr [r8+2],0
    jmp short open_folder_pointer
open_folder_terminate:
    mov word ptr [r8],0
open_folder_pointer:
    lea r8,g_terminal_folder
open_path_execute:
    mov rcx,g_main
    xor edx,edx
    xor r9d,r9d
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],SW_SHOWNORMAL
    call ShellExecuteW
    cmp rax,32
    ja short open_path_done
    lea rdx,sOpenPathFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
    jmp short open_path_done
open_path_missing:
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
open_path_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
OpenCurrentPath ENDP

RemoveBlankLines PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_read_only,FALSE
    jne remove_blank_beep
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov ebx,eax
    test eax,eax
    jz remove_blank_done
    mov r8d,eax
    inc r8
    shl r8,1
    mov qword ptr [rsp+40],r8
    call AllocateBuffer
    mov r12,rax
    test rax,rax
    jz remove_blank_memory
    mov rcx,g_editor
    mov rdx,r12
    lea r8d,[rbx+1]
    call GetWindowTextW
    mov r8,qword ptr [rsp+40]
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz remove_blank_free_input
    mov rsi,r12
    mov rdi,r13
remove_blank_line:
    mov r14,rsi
    xor r15d,r15d
remove_blank_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short remove_blank_document_end
    cmp eax,13
    je short remove_blank_newline
    cmp eax,10
    je short remove_blank_newline
    cmp eax,' '
    je short remove_blank_scan_next
    cmp eax,9
    je short remove_blank_scan_next
    mov r15d,TRUE
remove_blank_scan_next:
    add rsi,2
    jmp short remove_blank_scan
remove_blank_newline:
    add rsi,2
    cmp eax,13
    jne short remove_blank_copy_probe
    cmp word ptr [rsi],10
    jne short remove_blank_copy_probe
    add rsi,2
remove_blank_copy_probe:
    test r15d,r15d
    jz short remove_blank_line
    mov rdx,r14
remove_blank_copy_line:
    cmp rdx,rsi
    jae short remove_blank_line
    mov ax,word ptr [rdx]
    mov word ptr [rdi],ax
    add rdx,2
    add rdi,2
    jmp short remove_blank_copy_line
remove_blank_document_end:
    test r15d,r15d
    jz short remove_blank_output_ready
remove_blank_copy_tail:
    cmp r14,rsi
    jae short remove_blank_output_ready
    mov ax,word ptr [r14]
    mov word ptr [rdi],ax
    add r14,2
    add rdi,2
    jmp short remove_blank_copy_tail
remove_blank_output_ready:
    mov word ptr [rdi],0
    mov rax,rdi
    sub rax,r13
    shr rax,1
    cmp eax,ebx
    je short remove_blank_free_output
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,r13
    call SendEditorMessage
    call HighlightDocument
remove_blank_free_output:
    mov r8,r13
    call FreeBuffer
remove_blank_free_input:
    mov r8,r12
    call FreeBuffer
    jmp short remove_blank_done
remove_blank_memory:
    call ReportMemoryError
    jmp short remove_blank_done
remove_blank_beep:
    mov ecx,30h
    call MessageBeep
remove_blank_done:
    call FocusEditor
    add rsp,48
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
RemoveBlankLines ENDP

ConvertTabsToSpaces PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_read_only,FALSE
    jne tabs_spaces_beep
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov ebx,eax
    test eax,eax
    jz tabs_spaces_done
    mov r8d,eax
    inc r8
    shl r8,1
    mov qword ptr [rsp+40],r8
    call AllocateBuffer
    mov r12,rax
    test rax,rax
    jz tabs_spaces_memory
    mov rcx,g_editor
    mov rdx,r12
    lea r8d,[rbx+1]
    call GetWindowTextW
    mov eax,ebx
    inc rax
    shl rax,3
    mov r8,rax
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz tabs_spaces_free_input
    mov rsi,r12
    mov rdi,r13
tabs_spaces_loop:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short tabs_spaces_ready
    add rsi,2
    cmp eax,9
    jne short tabs_spaces_copy
    mov word ptr [rdi+0],' '
    mov word ptr [rdi+2],' '
    mov word ptr [rdi+4],' '
    mov word ptr [rdi+6],' '
    add rdi,8
    jmp short tabs_spaces_loop
tabs_spaces_copy:
    mov word ptr [rdi],ax
    add rdi,2
    jmp short tabs_spaces_loop
tabs_spaces_ready:
    mov word ptr [rdi],0
    mov rax,rdi
    sub rax,r13
    shr rax,1
    cmp eax,ebx
    je short tabs_spaces_free_output
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,r13
    call SendEditorMessage
    call HighlightDocument
tabs_spaces_free_output:
    mov r8,r13
    call FreeBuffer
tabs_spaces_free_input:
    mov r8,r12
    call FreeBuffer
    jmp short tabs_spaces_done
tabs_spaces_memory:
    call ReportMemoryError
    jmp short tabs_spaces_done
tabs_spaces_beep:
    mov ecx,30h
    call MessageBeep
tabs_spaces_done:
    call FocusEditor
    add rsp,48
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
ConvertTabsToSpaces ENDP

SetSyntaxUndoRecording PROC FRAME       ; ECX=FALSE suspend, ECX=TRUE resume
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov dword ptr [rsp+48],ecx
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov edx,EM_GETOLEINTERFACE
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    test eax,eax
    jz short syntax_undo_done
    mov rbx,qword ptr [rsp+32]
    test rbx,rbx
    jz short syntax_undo_done
    mov rax,qword ptr [rbx]
    mov rax,qword ptr [rax]
    mov rcx,rbx
    lea rdx,IID_ITextDocument
    lea r8,[rsp+40]
    call rax
    mov esi,eax
    mov rax,qword ptr [rbx]
    mov rax,qword ptr [rax+16]
    mov rcx,rbx
    call rax
    test esi,esi
    js short syntax_undo_done
    mov rbx,qword ptr [rsp+40]
    test rbx,rbx
    jz short syntax_undo_done
    mov edx,TOM_SUSPEND
    cmp dword ptr [rsp+48],FALSE
    je short syntax_undo_call
    mov edx,TOM_RESUME
syntax_undo_call:
    mov rax,qword ptr [rbx]
    mov rax,qword ptr [rax+176]     ; ITextDocument::Undo (IDispatch + 15 methods)
    mov rcx,rbx
    xor r8d,r8d
    call rax
    mov rax,qword ptr [rbx]
    mov rax,qword ptr [rax+16]
    mov rcx,rbx
    call rax
syntax_undo_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
SetSyntaxUndoRecording ENDP

ReplaceWholeDocumentText PROC FRAME     ; RCX = NUL-terminated UTF-16
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rbx,rcx
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rbx
    call SendEditorMessage
    xor ecx,ecx
    call SetSyntaxUndoRecording
    call HighlightDocument
    mov ecx,TRUE
    call SetSyntaxUndoRecording
    call FocusEditor
    add rsp,32
    pop rbx
    ret
ReplaceWholeDocumentText ENDP

ConvertLeadingSpacesToTabs PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_read_only,FALSE
    jne leading_tabs_beep
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov ebx,eax
    test eax,eax
    jz leading_tabs_done
    mov r8d,eax
    inc r8
    shl r8,1
    mov qword ptr [rsp+40],r8
    call AllocateBuffer
    mov r12,rax
    test rax,rax
    jz leading_tabs_memory
    mov rcx,g_editor
    mov rdx,r12
    lea r8d,[rbx+1]
    call GetWindowTextW
    mov r8,qword ptr [rsp+40]
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz leading_tabs_free_input
    mov rsi,r12
    mov rdi,r13
    mov r11d,TRUE
    xor ebx,ebx
leading_tabs_loop:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short leading_tabs_ready
    test r11d,r11d
    jz short leading_tabs_copy
    cmp eax,' '
    jne short leading_tabs_leading_other
    cmp word ptr [rsi+2],' '
    jne short leading_tabs_copy
    cmp word ptr [rsi+4],' '
    jne short leading_tabs_copy
    cmp word ptr [rsi+6],' '
    jne short leading_tabs_copy
    mov word ptr [rdi],9
    add rsi,8
    add rdi,2
    mov ebx,TRUE
    jmp short leading_tabs_loop
leading_tabs_leading_other:
    cmp eax,9
    je short leading_tabs_copy
    cmp eax,13
    je short leading_tabs_copy
    cmp eax,10
    je short leading_tabs_copy
    xor r11d,r11d
leading_tabs_copy:
    mov word ptr [rdi],ax
    add rsi,2
    add rdi,2
    cmp eax,13
    je short leading_tabs_newline
    cmp eax,10
    jne short leading_tabs_loop
leading_tabs_newline:
    mov r11d,TRUE
    jmp short leading_tabs_loop
leading_tabs_ready:
    mov word ptr [rdi],0
    test ebx,ebx
    jz short leading_tabs_free_output
    mov rcx,r13
    call ReplaceWholeDocumentText
leading_tabs_free_output:
    mov r8,r13
    call FreeBuffer
leading_tabs_free_input:
    mov r8,r12
    call FreeBuffer
    jmp short leading_tabs_done
leading_tabs_memory:
    call ReportMemoryError
    jmp short leading_tabs_done
leading_tabs_beep:
    mov ecx,30h
    call MessageBeep
leading_tabs_done:
    call FocusEditor
    add rsp,48
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
ConvertLeadingSpacesToTabs ENDP

TransformDocumentLines PROC FRAME       ; ECX=0 ascending, 1 descending, 2 unique, 3 reverse
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,80
    .allocstack 80
    .endprolog
    mov dword ptr [rsp+68],ecx
    mov dword ptr [rsp+72],FALSE
    cmp g_read_only,FALSE
    jne transform_lines_beep
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov ebx,eax
    test eax,eax
    jz transform_lines_done

    mov r8d,eax
    inc r8
    shl r8,1
    mov qword ptr [rsp+40],r8
    call AllocateBuffer
    mov r12,rax
    test rax,rax
    jz transform_lines_memory
    mov rcx,g_editor
    mov rdx,r12
    lea r8d,[rbx+1]
    call GetWindowTextW

    mov eax,ebx
    inc rax
    shl rax,4
    mov r8,rax
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz transform_lines_free_input_error

    mov rsi,r12
    mov rdi,r12
    xor r15d,r15d
transform_parse_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short transform_parse_tail
    cmp eax,13
    je short transform_parse_break
    cmp eax,10
    je short transform_parse_break
    add rsi,2
    jmp short transform_parse_scan
transform_parse_break:
    mov edx,r15d
    mov rax,rdx
    shl rax,4
    add rax,r13
    mov qword ptr [rax],rdi
    mov rdx,rsi
    sub rdx,rdi
    shr rdx,1
    mov dword ptr [rax+8],edx
    mov dword ptr [rax+12],0
    inc r15d
    movzx eax,word ptr [rsi]
    add rsi,2
    cmp eax,13
    jne short transform_parse_after_break
    cmp word ptr [rsi],10
    jne short transform_parse_after_break
    add rsi,2
transform_parse_after_break:
    cmp word ptr [rsi],0
    jne short transform_parse_next_line
    mov dword ptr [rsp+72],TRUE
    jmp short transform_parse_done
transform_parse_next_line:
    mov rdi,rsi
    jmp short transform_parse_scan
transform_parse_tail:
    mov edx,r15d
    mov rax,rdx
    shl rax,4
    add rax,r13
    mov qword ptr [rax],rdi
    mov rdx,rsi
    sub rdx,rdi
    shr rdx,1
    mov dword ptr [rax+8],edx
    mov dword ptr [rax+12],0
    inc r15d
transform_parse_done:

    ; Modes 0/1 keep their historical ignore-case ordinal ordering; 5/6 are
    ; the case-sensitive variants, 7 orders by each line's leading integer.
    cmp dword ptr [rsp+68],3
    je transform_reverse_begin
    cmp dword ptr [rsp+68],2
    je transform_unique_begin
    cmp dword ptr [rsp+68],4
    je transform_shuffle_begin
    mov dword ptr [rsp+56],TRUE      ; bIgnoreCase for the ordinal compare
    cmp dword ptr [rsp+68],5
    je short transform_case_sensitive
    cmp dword ptr [rsp+68],6
    jne short transform_dir_pick
transform_case_sensitive:
    mov dword ptr [rsp+56],FALSE
transform_dir_pick:
    mov dword ptr [rsp+60],FALSE     ; TRUE sorts descending
    cmp dword ptr [rsp+68],1
    je short transform_dir_desc
    cmp dword ptr [rsp+68],6
    jne short transform_dir_ready
transform_dir_desc:
    mov dword ptr [rsp+60],TRUE
transform_dir_ready:
    mov dword ptr [rsp+76],1
transform_sort_outer:
    mov eax,dword ptr [rsp+76]
    cmp eax,r15d
    jae transform_rebuild
    mov ecx,eax
    shl rax,4
    lea rsi,[r13+rax]
    mov r14,qword ptr [rsi]
    mov ebx,dword ptr [rsi+8]
    lea edi,[rcx-1]
transform_sort_compare:
    test edi,edi
    js short transform_sort_insert
    mov eax,edi
    shl rax,4
    lea rsi,[r13+rax]
    mov rcx,qword ptr [rsi]
    mov edx,dword ptr [rsi+8]
    mov r8,r14
    mov r9d,ebx
    cmp dword ptr [rsp+68],7
    jne short transform_sort_ordinal
    call CompareLineNumeric
    jmp short transform_sort_verdict
transform_sort_ordinal:
    mov eax,dword ptr [rsp+56]
    mov qword ptr [rsp+32],rax
    call CompareStringOrdinal
transform_sort_verdict:
    cmp dword ptr [rsp+60],FALSE
    jne short transform_sort_desc_test
    cmp eax,3
    jne short transform_sort_insert
    jmp short transform_sort_shift
transform_sort_desc_test:
    cmp eax,1
    jne short transform_sort_insert
transform_sort_shift:
    mov rax,qword ptr [rsi]
    mov rdx,qword ptr [rsi+8]
    mov qword ptr [rsi+16],rax
    mov qword ptr [rsi+24],rdx
    dec edi
    jmp short transform_sort_compare
transform_sort_insert:
    inc edi
    mov eax,edi
    shl rax,4
    lea rsi,[r13+rax]
    mov qword ptr [rsi],r14
    mov dword ptr [rsi+8],ebx
    mov dword ptr [rsi+12],0
    inc dword ptr [rsp+76]
    jmp transform_sort_outer

transform_unique_begin:
    cmp r15d,1
    jbe transform_rebuild
    mov esi,1                       ; source index
    mov edi,1                       ; compacted count
transform_unique_outer:
    cmp esi,r15d
    jae short transform_unique_done
    mov eax,esi
    shl rax,4
    lea rdx,[r13+rax]
    mov r14,qword ptr [rdx]
    mov ebx,dword ptr [rdx+8]
    mov dword ptr [rsp+76],0
transform_unique_compare:
    mov eax,dword ptr [rsp+76]
    cmp eax,edi
    jae short transform_unique_keep
    shl rax,4
    lea rdx,[r13+rax]
    mov rcx,qword ptr [rdx]
    mov edx,dword ptr [rdx+8]
    mov r8,r14
    mov r9d,ebx
    mov qword ptr [rsp+32],FALSE
    call CompareStringOrdinal
    cmp eax,2
    je short transform_unique_skip
    inc dword ptr [rsp+76]
    jmp short transform_unique_compare
transform_unique_keep:
    mov eax,edi
    shl rax,4
    lea rdx,[r13+rax]
    mov qword ptr [rdx],r14
    mov dword ptr [rdx+8],ebx
    mov dword ptr [rdx+12],0
    inc edi
transform_unique_skip:
    inc esi
    jmp short transform_unique_outer
transform_unique_done:
    mov r15d,edi
    jmp transform_rebuild

transform_shuffle_begin:
    ; Fisher-Yates over the line records; RandomRange supplies each pick.
    cmp r15d,1
    jbe transform_rebuild
    mov esi,r15d
    dec esi
transform_shuffle_loop:
    test esi,esi
    jz transform_rebuild
    lea ecx,[rsi+1]
    call RandomRange
    mov edx,eax
    shl rdx,4
    lea rdx,[r13+rdx]
    mov eax,esi
    shl rax,4
    lea rax,[r13+rax]
    mov rcx,qword ptr [rdx]
    mov r8,qword ptr [rdx+8]
    mov r9,qword ptr [rax]
    mov r10,qword ptr [rax+8]
    mov qword ptr [rdx],r9
    mov qword ptr [rdx+8],r10
    mov qword ptr [rax],rcx
    mov qword ptr [rax+8],r8
    dec esi
    jmp transform_shuffle_loop

transform_reverse_begin:
    ; Swap table entries from both ends; the rebuild loop keeps the new order.
    cmp r15d,1
    jbe transform_rebuild
    xor esi,esi
    mov edi,r15d
    dec edi
transform_reverse_swap:
    cmp esi,edi
    jae transform_rebuild
    mov eax,esi
    shl rax,4
    lea rax,[r13+rax]
    mov edx,edi
    shl rdx,4
    lea rdx,[r13+rdx]
    mov rcx,qword ptr [rax]
    mov r8,qword ptr [rax+8]
    mov r9,qword ptr [rdx]
    mov r10,qword ptr [rdx+8]
    mov qword ptr [rax],r9
    mov qword ptr [rax+8],r10
    mov qword ptr [rdx],rcx
    mov qword ptr [rdx+8],r8
    inc esi
    dec edi
    jmp transform_reverse_swap

transform_rebuild:
    mov rcx,g_editor
    call GetWindowTextLengthW
transform_size_ready:
    lea rax,[rax*4+8]
    mov qword ptr [rsp+48],rax
    mov r8,rax
    call AllocateBuffer
    mov r14,rax
    test rax,rax
    jz transform_lines_free_table_error
    mov rdi,r14
    xor ebx,ebx
transform_rebuild_loop:
    cmp ebx,r15d
    jae short transform_rebuild_trailing
    test ebx,ebx
    jz short transform_rebuild_copy
    mov word ptr [rdi],13
    mov word ptr [rdi+2],10
    add rdi,4
transform_rebuild_copy:
    mov eax,ebx
    shl rax,4
    lea rdx,[r13+rax]
    mov rsi,qword ptr [rdx]
    mov ecx,dword ptr [rdx+8]
    cld
    rep movsw
    inc ebx
    jmp short transform_rebuild_loop
transform_rebuild_trailing:
    cmp dword ptr [rsp+72],FALSE
    je short transform_rebuild_finish
    mov word ptr [rdi],13
    mov word ptr [rdi+2],10
    add rdi,4
transform_rebuild_finish:
    mov word ptr [rdi],0
    mov rcx,r14
    call ReplaceWholeDocumentText
    mov r8,r14
    call FreeBuffer
    mov r8,r13
    call FreeBuffer
    mov r8,r12
    call FreeBuffer
    jmp short transform_lines_done

transform_lines_free_table_error:
    mov r8,r13
    call FreeBuffer
transform_lines_free_input_error:
    mov r8,r12
    call FreeBuffer
transform_lines_memory:
    call ReportMemoryError
    jmp short transform_lines_done
transform_lines_beep:
    mov ecx,30h
    call MessageBeep
transform_lines_done:
    call FocusEditor
    add rsp,80
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
TransformDocumentLines ENDP

CaptureSelectionText PROC FRAME         ; RAX=heap text, EDX=character count
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov dword ptr [rsp+40],FALSE
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    mov ebx,dword ptr [rsp+32]
    mov esi,dword ptr [rsp+36]
    cmp ebx,esi
    jne short capture_selection_ready
    mov dword ptr [rsp+40],TRUE
    mov edx,EM_FINDWORDBREAK
    mov r8d,WB_LEFT
    mov r9d,ebx
    call SendEditorMessage
    mov ebx,eax
    mov edx,EM_FINDWORDBREAK
    mov r8d,WB_RIGHT
    mov r9d,esi
    call SendEditorMessage
    mov esi,eax
    cmp esi,ebx
    jle capture_selection_empty
    mov dword ptr [rsp+32],ebx
    mov dword ptr [rsp+36],esi
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
capture_selection_ready:
    sub esi,ebx
    jle capture_selection_empty
    mov eax,esi
    inc rax
    shl rax,1
    mov r8,rax
    call AllocateBuffer
    test rax,rax
    jz capture_selection_memory
    mov rbx,rax
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    mov r9,rbx
    call SendEditorMessage
    cmp dword ptr [rsp+40],FALSE
    je short capture_selection_success
capture_selection_trim_auto:
    test esi,esi
    jz short capture_selection_free_empty
    movzx eax,word ptr [rbx+rsi*2-2]
    cmp eax,128
    jae short capture_selection_trim_ready
    cmp eax,'0'
    jb short capture_selection_trim_drop
    cmp eax,'9'
    jbe short capture_selection_trim_ready
    cmp eax,'A'
    jb short capture_selection_trim_drop
    cmp eax,'Z'
    jbe short capture_selection_trim_ready
    cmp eax,'_'
    je short capture_selection_trim_ready
    cmp eax,'a'
    jb short capture_selection_trim_drop
    cmp eax,'z'
    jbe short capture_selection_trim_ready
capture_selection_trim_drop:
    dec esi
    jmp short capture_selection_trim_auto
capture_selection_trim_ready:
    mov word ptr [rbx+rsi*2],0
    mov eax,dword ptr [rsp+32]
    add eax,esi
    mov dword ptr [rsp+36],eax
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
capture_selection_success:
    mov rax,rbx
    mov edx,esi
    jmp short capture_selection_done
capture_selection_free_empty:
    mov r8,rbx
    call FreeBuffer
    jmp short capture_selection_empty
capture_selection_memory:
    call ReportMemoryError
capture_selection_empty:
    xor eax,eax
    xor edx,edx
capture_selection_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
CaptureSelectionText ENDP

SelectOccurrence PROC FRAME             ; ECX=0 next, ECX=1 previous
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,40
    .allocstack 40
    .endprolog
    mov ebx,ecx
    call CaptureSelectionText
    mov r12,rax
    test rax,rax
    jz select_occurrence_done
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    mov esi,dword ptr [rsp+32]
    mov edi,dword ptr [rsp+36]
    mov qword ptr [g_findtextex+8],r12
    test ebx,ebx
    jnz short select_occurrence_previous
    mov dword ptr [g_findtextex+0],edi
    mov dword ptr [g_findtextex+4],-1
    mov edx,EM_FINDTEXTEXW
    mov r8d,FR_DOWN or FR_MATCHCASE
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    jne select_occurrence_found
    mov dword ptr [g_findtextex+0],0
    mov dword ptr [g_findtextex+4],esi
    mov edx,EM_FINDTEXTEXW
    mov r8d,FR_DOWN or FR_MATCHCASE
    lea r9,g_findtextex
    call SendEditorMessage
    jmp short select_occurrence_test
select_occurrence_previous:
    mov dword ptr [g_findtextex+0],esi
    mov dword ptr [g_findtextex+4],0
    mov edx,EM_FINDTEXTEXW
    mov r8d,FR_MATCHCASE
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    jne short select_occurrence_found
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov dword ptr [g_findtextex+0],eax
    mov dword ptr [g_findtextex+4],edi
    mov edx,EM_FINDTEXTEXW
    mov r8d,FR_MATCHCASE
    lea r9,g_findtextex
    call SendEditorMessage
select_occurrence_test:
    cmp eax,-1
    je short select_occurrence_missing
select_occurrence_found:
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_findtextex+16
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    jmp short select_occurrence_free
select_occurrence_missing:
    mov ecx,30h
    call MessageBeep
select_occurrence_free:
    mov r8,r12
    call FreeBuffer
select_occurrence_done:
    call FocusEditor
    add rsp,40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
SelectOccurrence ENDP

CountSelectedOccurrences PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog
    call CaptureSelectionText
    mov rsi,rax
    test rax,rax
    jz count_occurrences_done
    xor ebx,ebx
    mov dword ptr [g_findtextex+0],0
    mov dword ptr [g_findtextex+4],-1
    mov qword ptr [g_findtextex+8],rsi
count_occurrences_loop:
    mov edx,EM_FINDTEXTEXW
    mov r8d,FR_DOWN or FR_MATCHCASE
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    je short count_occurrences_report
    inc ebx
    mov eax,dword ptr [g_findtextex+20]
    cmp eax,dword ptr [g_findtextex+0]
    ja short count_occurrences_advance
    inc eax
count_occurrences_advance:
    mov dword ptr [g_findtextex+0],eax
    jmp short count_occurrences_loop
count_occurrences_report:
    lea rcx,g_status_line
    lea rdx,sOccurrenceFmt
    mov r8d,ebx
    call wsprintfW
    mov rcx,g_main
    lea rdx,g_status_line
    lea r8,sOccurrencesTitle
    mov r9d,MB_OK or MB_ICONINFORMATION
    call MessageBoxW
    mov r8,rsi
    call FreeBuffer
count_occurrences_done:
    call FocusEditor
    add rsp,40
    pop rsi
    pop rbx
    ret
CountSelectedOccurrences ENDP

; -----------------------------------------------------------------------------
; Notepad++-style workspace extras: line-number gutter, bookmarks, fullscreen,
; recent files, tab context menu and INI-backed persistence.
; -----------------------------------------------------------------------------

; The gutter is a plain child window painted from the RichEdit's own metrics.
; Numbers follow display lines, so they match the document exactly while word
; wrap is off; wrapped continuations receive their own row number.
GutterProc PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,112
    .allocstack 112
    .endprolog

    cmp edx,WM_PAINT
    je gutter_paint
    cmp edx,WM_LBUTTONDOWN
    je gutter_click
    cmp edx,WM_ERASEBKGND
    jne gutter_default
    mov eax,TRUE
    jmp gutter_return
gutter_default:
    call DefWindowProcW
    jmp gutter_return

gutter_click:
    ; The gutter and the editor share the same top edge, so the clicked row
    ; resolves through EM_CHARFROMPOS probed just inside the editor.
    movsx eax,r9w
    mov dword ptr [rsp+48],eax      ; clicked x in gutter coordinates
    mov dword ptr [rsp+40],2
    mov eax,r9d
    sar eax,16
    mov dword ptr [rsp+44],eax
    mov edx,EM_CHARFROMPOS
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov edx,EM_SETSEL
    mov r8d,eax
    mov r9d,eax
    call SendEditorMessage
    ; the slim left margin toggles a bookmark; the number selects the line
    mov ecx,8
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    cmp dword ptr [rsp+48],eax
    jge short gutter_click_select
    call ToggleBookmark
    jmp short gutter_click_after
gutter_click_select:
    call SelectCurrentLine
gutter_click_after:
    call FocusEditor
    call GutterRefresh
    jmp gutter_zero

gutter_paint:
    mov qword ptr [rsp+80],rcx
    mov qword ptr [rsp+96],0        ; previously selected font
    lea rdx,g_paintstruct
    call BeginPaint
    mov qword ptr [rsp+88],rax
    test rax,rax
    jz gutter_zero
    mov rcx,qword ptr [rsp+80]
    lea rdx,[rsp+64]
    call GetClientRect

    ; Background matches the inactive tab surface of the active theme.
    mov rax,g_tab_inactive_brush
    test rax,rax
    jnz gutter_bg_ready
    mov ecx,COLOR_BTNFACE
    call GetSysColorBrush
gutter_bg_ready:
    mov r8,rax
    mov rcx,qword ptr [rsp+88]
    lea rdx,[rsp+64]
    call FillRect

    ; hairline separator between the gutter and the document
    mov eax,dword ptr [rsp+72]
    mov dword ptr [rsp+56],eax
    dec eax
    mov dword ptr [rsp+48],eax
    mov eax,dword ptr [rsp+68]
    mov dword ptr [rsp+52],eax
    mov eax,dword ptr [rsp+76]
    mov dword ptr [rsp+60],eax
    mov rax,g_tab_active_brush
    test rax,rax
    jnz short gutter_border_ready
    mov ecx,COLOR_BTNSHADOW
    call GetSysColorBrush
gutter_border_ready:
    mov r8,rax
    mov rcx,qword ptr [rsp+88]
    lea rdx,[rsp+48]
    call FillRect

    mov rdx,g_font
    test rdx,rdx
    jz gutter_font_kept
    mov rcx,qword ptr [rsp+88]
    call SelectObject
    mov qword ptr [rsp+96],rax
gutter_font_kept:
    mov rcx,qword ptr [rsp+88]
    mov edx,TRANSPARENT_MODE
    call SetBkMode

    mov edx,EM_GETFIRSTVISIBLELINE
    call SendEditorCommand
    mov ebx,eax                     ; current display line
    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    mov esi,eax                     ; display line count
    mov qword ptr [rsp+40],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,dword ptr [rsp+40]
    call SendEditorMessage
    mov r12d,eax                    ; caret display line
    mov edi,dword ptr [rsp+76]      ; client bottom

    ; Row height estimate: point size to pixels plus Consolas line spacing.
    mov ecx,g_font_pt
    lea ecx,[rcx*4+rcx]
    mov edx,g_dpi
    mov r8d,288
    call MulDiv
    mov r13d,eax
    test r13d,r13d
    jnz short gutter_row_ready
    mov r13d,16
gutter_row_ready:
    ; RichEdit reports a phantom trailing line at the same y once the text
    ; ends with a break; rows must advance strictly downward to be drawn.
    mov dword ptr [rsp+104],-2000000

gutter_line_loop:
    cmp ebx,esi
    jae gutter_paint_done
    mov edx,EM_LINEINDEX
    mov r8d,ebx
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,-1
    je gutter_paint_done
    mov r14d,eax                    ; line start cp
    mov edx,EM_POSFROMCHAR
    lea r8,[rsp+40]
    mov r9d,eax
    call SendEditorMessage
    mov eax,dword ptr [rsp+44]      ; row top
    cmp eax,edi
    jge gutter_paint_done
    cmp eax,dword ptr [rsp+104]
    jle gutter_next_line
    mov dword ptr [rsp+104],eax
    mov dword ptr [rsp+48],2
    mov dword ptr [rsp+52],eax
    mov ecx,g_gutter_width
    sub ecx,6
    mov dword ptr [rsp+56],ecx
    add eax,r13d
    mov dword ptr [rsp+60],eax

    mov edx,g_clr_gutter_text
    cmp ebx,r12d
    jne gutter_color_ready
    mov edx,g_clr_accent
gutter_color_ready:
    mov rcx,qword ptr [rsp+88]
    call SetTextColor
    lea rcx,g_gutter_text
    lea rdx,sGutterNumFmt
    lea r8d,[rbx+1]
    call wsprintfW
    mov rcx,qword ptr [rsp+88]
    lea rdx,g_gutter_text
    mov r8d,-1
    lea r9,[rsp+48]
    mov qword ptr [rsp+32],DT_GUTTER_FLAGS
    call DrawTextW

    ; Bookmark marker: an accent bar when a stored position falls on this row.
    mov ecx,g_tab_active
    lea rax,g_tab_bookmark_count
    mov r15d,dword ptr [rax+rcx*4]
    test r15d,r15d
    jz gutter_next_line
    mov edx,EM_LINEINDEX
    lea r8d,[rbx+1]
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,-1
    jne gutter_line_end_ready
    mov eax,7FFFFFFFh
gutter_line_end_ready:
    mov r9d,eax                     ; exclusive row end cp
    mov ecx,g_tab_active
    imul ecx,ecx,MAX_BOOKMARKS*4
    lea rdx,g_tab_bookmarks
    add rdx,rcx
gutter_bookmark_scan:
    mov eax,dword ptr [rdx]
    cmp eax,r14d
    jl gutter_bookmark_next
    cmp eax,r9d
    jge gutter_bookmark_next
    mov ecx,dword ptr [rsp+52]      ; row top
    mov dword ptr [rsp+48],0
    mov dword ptr [rsp+56],4
    lea eax,[rcx+2]
    mov dword ptr [rsp+52],eax
    lea eax,[rcx+r13-2]
    mov dword ptr [rsp+60],eax
    mov r8,g_tab_accent_brush
    test r8,r8
    jz gutter_next_line
    mov rcx,qword ptr [rsp+88]
    lea rdx,[rsp+48]
    call FillRect
    jmp gutter_next_line
gutter_bookmark_next:
    add rdx,4
    dec r15d
    jnz gutter_bookmark_scan

gutter_next_line:
    inc ebx
    jmp gutter_line_loop

gutter_paint_done:
    mov rdx,qword ptr [rsp+96]
    test rdx,rdx
    jz gutter_font_restored
    mov rcx,qword ptr [rsp+88]
    call SelectObject
gutter_font_restored:
    mov rcx,qword ptr [rsp+80]
    lea rdx,g_paintstruct
    call EndPaint
gutter_zero:
    xor eax,eax
gutter_return:
    add rsp,112
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
GutterProc ENDP

; Invalidate the gutter only when the visible window actually moved; a light
; timer plus change notifications keeps scrolling smooth without subclassing.
GutterRefresh PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    cmp g_gutter,0
    je gutter_refresh_done
    cmp g_gutter_visible,FALSE
    je gutter_refresh_done
    mov edx,EM_GETFIRSTVISIBLELINE
    call SendEditorCommand
    mov dword ptr [rsp+40],eax
    mov edx,EM_GETLINECOUNT
    call SendEditorCommand
    mov dword ptr [rsp+44],eax
    mov qword ptr [rsp+48],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendEditorMessage
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,dword ptr [rsp+48]
    call SendEditorMessage
    mov ecx,dword ptr [rsp+40]
    mov edx,dword ptr [rsp+44]
    cmp ecx,g_gutter_first
    jne gutter_refresh_invalidate
    cmp edx,g_gutter_lines
    jne gutter_refresh_invalidate
    cmp eax,g_gutter_caret
    je gutter_refresh_done
gutter_refresh_invalidate:
    mov g_gutter_first,ecx
    mov g_gutter_lines,edx
    mov g_gutter_caret,eax
    mov rcx,g_gutter
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
gutter_refresh_done:
    add rsp,56
    ret
GutterRefresh ENDP

ToggleGutter PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_gutter_visible,TRUE
    mov rcx,g_gutter
    test rcx,rcx
    jz toggle_gutter_menu
    mov edx,SW_SHOW
    cmp g_gutter_visible,FALSE
    jne toggle_gutter_show
    mov edx,SW_HIDE
toggle_gutter_show:
    call ShowWindow
toggle_gutter_menu:
    mov rcx,g_view_menu
    mov edx,ID_GUTTER
    mov r8d,MF_BYCOMMAND
    cmp g_gutter_visible,FALSE
    je toggle_gutter_uncheck
    or r8d,MF_CHECKED
    jmp toggle_gutter_apply
toggle_gutter_uncheck:
    or r8d,MF_UNCHECKED
toggle_gutter_apply:
    call CheckMenuItem
    call FamilyRelayout
    add rsp,40
    ret
ToggleGutter ENDP

; Borderless fullscreen on the window's current monitor; the menu bar is
; parked while active and restored together with the saved frame style.
ToggleFullscreen PROC FRAME
    sub rsp,88
    .allocstack 88
    .endprolog
    cmp g_fullscreen,FALSE
    jne fullscreen_exit

    mov rcx,g_main
    mov edx,GWL_STYLE
    call GetWindowLongPtrW
    mov g_saved_style,rax
    mov rcx,g_main
    lea rdx,g_saved_rect
    call GetWindowRect
    mov rcx,g_main
    mov edx,GWL_STYLE
    mov r8,g_saved_style
    and r8,NOT (WS_CAPTION or WS_THICKFRAME)
    call SetWindowLongPtrW
    mov rcx,g_main
    xor edx,edx
    call SetMenu
    mov rcx,g_main
    mov edx,MONITOR_DEFAULTTONEAREST
    call MonitorFromWindow
    mov dword ptr [g_monitor_info],40
    mov rcx,rax
    lea rdx,g_monitor_info
    call GetMonitorInfoW
    test eax,eax
    jz fullscreen_enter_failed
    mov rcx,g_main
    xor edx,edx                     ; HWND_TOP
    mov r8d,dword ptr [g_monitor_info+4]
    mov r9d,dword ptr [g_monitor_info+8]
    mov eax,dword ptr [g_monitor_info+12]
    sub eax,dword ptr [g_monitor_info+4]
    mov dword ptr [rsp+32],eax
    mov eax,dword ptr [g_monitor_info+16]
    sub eax,dword ptr [g_monitor_info+8]
    mov dword ptr [rsp+40],eax
    mov qword ptr [rsp+48],SWP_FRAMECHANGED
    call SetWindowPos
    mov g_fullscreen,TRUE
    jmp fullscreen_menu_mark
fullscreen_enter_failed:
    ; Monitor query failed: put the frame and the menu back untouched.
    mov rcx,g_main
    mov edx,GWL_STYLE
    mov r8,g_saved_style
    call SetWindowLongPtrW
    mov rcx,g_main
    mov rdx,g_menu
    call SetMenu
    jmp fullscreen_done

fullscreen_exit:
    mov rcx,g_main
    mov edx,GWL_STYLE
    mov r8,g_saved_style
    call SetWindowLongPtrW
    mov rcx,g_main
    mov rdx,g_menu
    call SetMenu
    mov rcx,g_main
    xor edx,edx
    mov r8d,dword ptr [g_saved_rect]
    mov r9d,dword ptr [g_saved_rect+4]
    mov eax,dword ptr [g_saved_rect+8]
    sub eax,dword ptr [g_saved_rect]
    mov dword ptr [rsp+32],eax
    mov eax,dword ptr [g_saved_rect+12]
    sub eax,dword ptr [g_saved_rect+4]
    mov dword ptr [rsp+40],eax
    mov qword ptr [rsp+48],SWP_FRAMECHANGED or SWP_NOZORDER
    call SetWindowPos
    mov g_fullscreen,FALSE

fullscreen_menu_mark:
    mov rcx,g_view_menu
    mov edx,ID_FULLSCREEN
    mov r8d,MF_BYCOMMAND
    cmp g_fullscreen,FALSE
    je fullscreen_uncheck
    or r8d,MF_CHECKED
    jmp fullscreen_apply
fullscreen_uncheck:
    or r8d,MF_UNCHECKED
fullscreen_apply:
    call CheckMenuItem
fullscreen_done:
    add rsp,88
    ret
ToggleFullscreen ENDP

; Bookmarks store the character position of a line start per tab. Positions
; are re-resolved to display lines on use, so they survive unrelated edits and
; are clamped rather than trusted after the text shrinks.
ToggleBookmark PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,40
    .allocstack 40
    .endprolog
    mov qword ptr [rsp+32],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,dword ptr [rsp+32]
    call SendEditorMessage
    mov ebx,eax                     ; caret display line
    mov eax,g_tab_active
    lea rsi,g_tab_bookmark_count
    lea rsi,[rsi+rax*4]
    imul eax,eax,MAX_BOOKMARKS*4
    lea rdi,g_tab_bookmarks
    add rdi,rax
    xor r12d,r12d
toggle_bookmark_scan:
    cmp r12d,dword ptr [rsi]
    jae toggle_bookmark_add
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,dword ptr [rdi+r12*4]
    call SendEditorMessage
    cmp eax,ebx
    je toggle_bookmark_remove
    inc r12d
    jmp toggle_bookmark_scan
toggle_bookmark_remove:
    mov eax,dword ptr [rsi]
    dec eax
    mov dword ptr [rsi],eax
toggle_bookmark_shift:
    cmp r12d,dword ptr [rsi]
    jae toggle_bookmark_refresh
    mov ecx,r12d
    inc ecx
    mov ecx,dword ptr [rdi+rcx*4]
    mov dword ptr [rdi+r12*4],ecx
    inc r12d
    jmp toggle_bookmark_shift
toggle_bookmark_add:
    mov eax,dword ptr [rsi]
    cmp eax,MAX_BOOKMARKS
    jae toggle_bookmark_beep
    mov edx,EM_LINEINDEX
    mov r8d,ebx
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,-1
    je toggle_bookmark_beep
    mov ecx,dword ptr [rsi]
    mov dword ptr [rdi+rcx*4],eax
    inc dword ptr [rsi]
    jmp toggle_bookmark_refresh
toggle_bookmark_beep:
    mov ecx,30h
    call MessageBeep
toggle_bookmark_refresh:
    mov rcx,g_gutter
    test rcx,rcx
    jz toggle_bookmark_done
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
toggle_bookmark_done:
    add rsp,40
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
ToggleBookmark ENDP

GotoBookmark PROC FRAME                 ; ECX = 0 next, 1 previous
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    sub rsp,40
    .allocstack 40
    .endprolog
    mov r14d,ecx
    mov eax,g_tab_active
    lea rcx,g_tab_bookmark_count
    mov esi,dword ptr [rcx+rax*4]
    test esi,esi
    jz goto_bookmark_beep
    imul eax,eax,MAX_BOOKMARKS*4
    lea rdi,g_tab_bookmarks
    add rdi,rax
    mov qword ptr [rsp+32],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    mov ebx,dword ptr [rsp+32]      ; caret cp
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov r13d,eax
    mov r12d,-1                     ; directional best
    mov r10d,-1                     ; wrap-around fallback
    xor r11d,r11d
goto_bookmark_scan:
    cmp r11d,esi
    jae goto_bookmark_pick
    mov eax,dword ptr [rdi+r11*4]
    cmp eax,r13d
    jle goto_bookmark_clamped
    mov eax,r13d
goto_bookmark_clamped:
    test r14d,r14d
    jnz goto_bookmark_prev_case
    cmp r10d,-1
    je goto_bookmark_next_fb
    cmp eax,r10d
    jge goto_bookmark_next_best
goto_bookmark_next_fb:
    mov r10d,eax
goto_bookmark_next_best:
    cmp eax,ebx
    jle goto_bookmark_iter
    cmp r12d,-1
    je goto_bookmark_next_take
    cmp eax,r12d
    jge goto_bookmark_iter
goto_bookmark_next_take:
    mov r12d,eax
    jmp goto_bookmark_iter
goto_bookmark_prev_case:
    cmp r10d,-1
    je goto_bookmark_prev_fb
    cmp eax,r10d
    jle goto_bookmark_prev_best
goto_bookmark_prev_fb:
    mov r10d,eax
goto_bookmark_prev_best:
    cmp eax,ebx
    jge goto_bookmark_iter
    cmp r12d,-1
    je goto_bookmark_prev_take
    cmp eax,r12d
    jle goto_bookmark_iter
goto_bookmark_prev_take:
    mov r12d,eax
goto_bookmark_iter:
    inc r11d
    jmp goto_bookmark_scan
goto_bookmark_pick:
    cmp r12d,-1
    jne goto_bookmark_go
    mov r12d,r10d
    cmp r12d,-1
    je goto_bookmark_beep
goto_bookmark_go:
    mov edx,EM_SETSEL
    mov r8d,r12d
    mov r9d,r12d
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    call FocusEditor
    jmp goto_bookmark_done
goto_bookmark_beep:
    mov ecx,30h
    call MessageBeep
goto_bookmark_done:
    add rsp,40
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
GotoBookmark ENDP

ClearBookmarks PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    mov eax,g_tab_active
    lea rcx,g_tab_bookmark_count
    mov dword ptr [rcx+rax*4],0
    mov rcx,g_gutter
    test rcx,rcx
    jz clear_bookmarks_done
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
clear_bookmarks_done:
    add rsp,40
    ret
ClearBookmarks ENDP

; Recent files and settings live in %APPDATA%\FamilyCodePad.ini; every INI
; helper degrades to a no-op when the environment variable is unavailable.
BuildIniPath PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    lea rcx,sAppDataVar
    lea rdx,g_ini_path
    mov r8d,260
    call GetEnvironmentVariableW
    test eax,eax
    jz build_ini_none
    cmp eax,259
    ja build_ini_none
    lea rcx,g_ini_path
    lea rdx,sIniFileName
    call lstrcatW
    jmp build_ini_done
build_ini_none:
    mov word ptr g_ini_path,0
build_ini_done:
    add rsp,40
    ret
BuildIniPath ENDP

MruSlotAddress PROC                     ; ECX = slot, RAX = slot text address
    mov eax,ecx
    imul eax,520
    lea rdx,g_mru_paths
    add rax,rdx
    ret
MruSlotAddress ENDP

MruLoad PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,64
    .allocstack 64
    .endprolog
    cmp word ptr g_ini_path,0
    je mru_load_done
    mov g_mru_count,0
    xor ebx,ebx
mru_load_loop:
    cmp ebx,MAX_RECENT
    jae mru_load_done
    lea rcx,g_ini_key_text
    lea rdx,sIniRecentKeyFmt
    lea r8d,[rbx+1]
    call wsprintfW
    mov ecx,ebx
    call MruSlotAddress
    mov r9,rax
    lea rcx,sIniRecentSection
    lea rdx,g_ini_key_text
    lea r8,sEmpty
    mov qword ptr [rsp+32],260
    lea rax,g_ini_path
    mov qword ptr [rsp+40],rax
    call GetPrivateProfileStringW
    test eax,eax
    jz mru_load_done
    inc g_mru_count
    inc ebx
    jmp mru_load_loop
mru_load_done:
    add rsp,64
    pop rbx
    ret
MruLoad ENDP

MruSave PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp word ptr g_ini_path,0
    je mru_save_done
    ; Wipe the section, then write the surviving entries in order.
    lea rcx,sIniRecentSection
    xor edx,edx
    xor r8d,r8d
    lea r9,g_ini_path
    call WritePrivateProfileStringW
    xor ebx,ebx
mru_save_loop:
    cmp ebx,g_mru_count
    jae mru_save_done
    lea rcx,g_ini_key_text
    lea rdx,sIniRecentKeyFmt
    lea r8d,[rbx+1]
    call wsprintfW
    mov ecx,ebx
    call MruSlotAddress
    mov r8,rax
    lea rcx,sIniRecentSection
    lea rdx,g_ini_key_text
    lea r9,g_ini_path
    call WritePrivateProfileStringW
    inc ebx
    jmp mru_save_loop
mru_save_done:
    add rsp,48
    pop rbx
    ret
MruSave ENDP

MruRebuildMenu PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_recent_menu,0
    je mru_menu_done
mru_menu_clear:
    mov rcx,g_recent_menu
    call GetMenuItemCount
    test eax,eax
    jle mru_menu_fill
    mov rcx,g_recent_menu
    xor edx,edx
    mov r8d,MF_BYPOSITION
    call DeleteMenu
    jmp mru_menu_clear
mru_menu_fill:
    cmp g_mru_count,0
    jne mru_menu_entries
    mov rcx,g_recent_menu
    mov edx,MF_STRING or MF_GRAYED
    mov r8d,ID_RECENT_FIRST
    lea r9,sRecentEmpty
    call AppendMenuW
    jmp mru_menu_tail
mru_menu_entries:
    xor ebx,ebx
mru_menu_loop:
    cmp ebx,g_mru_count
    jae mru_menu_tail
    mov ecx,ebx
    call MruSlotAddress
    mov r9,rax
    mov rcx,g_recent_menu
    mov edx,MF_STRING
    lea r8d,[rbx+ID_RECENT_FIRST]
    call AppendMenuW
    inc ebx
    jmp mru_menu_loop
mru_menu_tail:
    mov rcx,g_recent_menu
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
    mov rcx,g_recent_menu
    mov edx,MF_STRING
    mov r8d,ID_RECENT_CLEAR
    lea r9,sRecentClear
    call AppendMenuW
mru_menu_done:
    add rsp,48
    pop rbx
    ret
MruRebuildMenu ENDP

MruAdd PROC FRAME                       ; RCX = path to promote to the front
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    mov rsi,rcx
    cmp word ptr [rsi],0
    je mru_add_done
    ; Stage a copy first: the source may live inside the MRU table itself.
    lea rcx,g_mru_scratch
    mov rdx,rsi
    call lstrcpyW
    xor ebx,ebx
mru_add_dupe_scan:
    cmp ebx,g_mru_count
    jae mru_add_dupe_done
    mov ecx,ebx
    call MruSlotAddress
    mov rcx,rax
    mov edx,-1
    lea r8,g_mru_scratch
    mov r9d,-1
    mov qword ptr [rsp+32],TRUE
    call CompareStringOrdinal
    cmp eax,2                       ; CSTR_EQUAL
    je mru_add_remove
    inc ebx
    jmp mru_add_dupe_scan
mru_add_remove:
    mov edi,ebx
mru_add_remove_loop:
    mov eax,g_mru_count
    dec eax
    cmp edi,eax
    jae mru_add_removed
    mov ecx,edi
    inc ecx
    call MruSlotAddress
    mov rbx,rax
    mov ecx,edi
    call MruSlotAddress
    mov rcx,rax
    mov rdx,rbx
    call lstrcpyW
    inc edi
    jmp mru_add_remove_loop
mru_add_removed:
    dec g_mru_count
mru_add_dupe_done:
    mov eax,g_mru_count
    cmp eax,MAX_RECENT
    jb mru_add_room
    mov g_mru_count,MAX_RECENT-1
mru_add_room:
    mov edi,g_mru_count
mru_add_shift_loop:
    test edi,edi
    jz mru_add_store
    mov ecx,edi
    dec ecx
    call MruSlotAddress
    mov rbx,rax
    mov ecx,edi
    call MruSlotAddress
    mov rcx,rax
    mov rdx,rbx
    call lstrcpyW
    dec edi
    jmp mru_add_shift_loop
mru_add_store:
    xor ecx,ecx
    call MruSlotAddress
    mov rcx,rax
    lea rdx,g_mru_scratch
    call lstrcpyW
    inc g_mru_count
    call MruSave
    call MruRebuildMenu
mru_add_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
MruAdd ENDP

OpenRecentFile PROC FRAME               ; ECX = zero-based recent slot
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp ecx,g_mru_count
    jae open_recent_done
    call MruSlotAddress
    lea rcx,g_dialog_path
    mov rdx,rax
    call lstrcpyW
    ; A pristine untitled tab is reused; anything else opens a new tab.
    cmp word ptr g_path,0
    jne open_recent_new_tab
    cmp g_dirty,FALSE
    jne open_recent_new_tab
    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    jz open_recent_load
open_recent_new_tab:
    call NewTab
    test eax,eax
    jz open_recent_done
open_recent_load:
    lea rcx,g_dialog_path
    call LoadPath
open_recent_done:
    add rsp,40
    ret
OpenRecentFile ENDP

WriteIniInt PROC FRAME                  ; RCX = key text, EDX = value
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    mov rbx,rcx
    mov r8d,edx
    lea rcx,g_ini_int_text
    lea rdx,sIniIntFmt
    call wsprintfW
    lea rcx,sIniSettingsSection
    mov rdx,rbx
    lea r8,g_ini_int_text
    lea r9,g_ini_path
    call WritePrivateProfileStringW
    add rsp,48
    pop rbx
    ret
WriteIniInt ENDP

SaveIniSettings PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_ini_path,0
    je save_ini_done
    lea rcx,sIniKeyDark
    mov edx,g_dark
    call WriteIniInt
    lea rcx,sIniKeyTheme
    mov edx,g_theme
    call WriteIniInt
    lea rcx,sIniKeyFont
    mov edx,g_font_pt
    call WriteIniInt
    lea rcx,sIniKeyWrap
    mov edx,g_wrap
    call WriteIniInt
    lea rcx,sIniKeyAutoIndent
    mov edx,g_auto_indent
    call WriteIniInt
    lea rcx,sIniKeyGutter
    mov edx,g_gutter_visible
    call WriteIniInt
    lea rcx,sIniKeyTrim
    mov edx,g_trim_on_save
    call WriteIniInt
    lea rcx,sIniKeyBackup
    mov edx,g_backup_on_save
    call WriteIniInt
    lea rcx,sIniKeyAutoSave
    mov edx,g_auto_save
    call WriteIniInt
    lea rcx,sIniSessionSection
    mov edx,g_session_remember
    call WriteIniInt
save_ini_done:
    add rsp,40
    ret
SaveIniSettings ENDP

; Stored values are re-applied through the same WM_COMMAND toggles the menus
; use, so checkmarks and control state can never drift from the settings.
ApplyIniSettings PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_ini_path,0
    je apply_ini_recent
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyFont
    mov r8d,12
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    cmp eax,10
    jl apply_ini_dark
    cmp eax,32
    jg apply_ini_dark
    cmp eax,g_font_pt
    je apply_ini_dark
    mov g_font_pt,eax
    call UpdateFont
apply_ini_dark:
    ; A stored named theme wins over the legacy Dark boolean.
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyTheme
    xor r8d,r8d
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jz apply_ini_dark_legacy
    cmp eax,THEME_COUNT-1
    ja apply_ini_dark_legacy
    mov r8d,eax
    add r8d,ID_THEME_FIRST
    mov rcx,g_main
    mov edx,WM_COMMAND
    xor r9d,r9d
    call SendMessageW
    jmp apply_ini_wrap
apply_ini_dark_legacy:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyDark
    mov r8d,TRUE
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jnz apply_ini_wrap
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_DARK
    xor r9d,r9d
    call SendMessageW
apply_ini_wrap:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyWrap
    mov r8d,TRUE
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jnz apply_ini_auto_indent
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_WRAP
    xor r9d,r9d
    call SendMessageW
apply_ini_auto_indent:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyAutoIndent
    mov r8d,TRUE
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jnz apply_ini_gutter
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_AUTO_INDENT
    xor r9d,r9d
    call SendMessageW
apply_ini_gutter:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyGutter
    mov r8d,TRUE
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jnz apply_ini_trim
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_GUTTER
    xor r9d,r9d
    call SendMessageW
apply_ini_trim:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyTrim
    xor r8d,r8d
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jz apply_ini_backup
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_TRIM_ON_SAVE
    xor r9d,r9d
    call SendMessageW
apply_ini_backup:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyBackup
    xor r8d,r8d
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jz apply_ini_autosave
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_BACKUP_ON_SAVE
    xor r9d,r9d
    call SendMessageW
apply_ini_autosave:
    lea rcx,sIniSettingsSection
    lea rdx,sIniKeyAutoSave
    xor r8d,r8d
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jz apply_ini_session
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_AUTO_SAVE
    xor r9d,r9d
    call SendMessageW
apply_ini_session:
    lea rcx,sIniSettingsSection
    lea rdx,sIniSessionSection
    mov r8d,TRUE
    lea r9,g_ini_path
    call GetPrivateProfileIntW
    test eax,eax
    jnz apply_ini_recent
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ID_SESSION
    xor r9d,r9d
    call SendMessageW
apply_ini_recent:
    call MruRebuildMenu
    call RestoreSession
    add rsp,40
    ret
ApplyIniSettings ENDP

; Right-clicking a tab focuses it first, then offers the tab-scoped commands
; through the same WM_COMMAND ids the File menu uses.
TabContextMenu PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,96
    .allocstack 96
    .endprolog
    lea rcx,[rsp+56]
    call GetCursorPos
    test eax,eax
    jz tab_context_done
    mov eax,dword ptr [rsp+56]
    mov dword ptr [rsp+64],eax
    mov eax,dword ptr [rsp+60]
    mov dword ptr [rsp+68],eax
    mov rcx,g_tab_control
    lea rdx,[rsp+64]
    call ScreenToClient
    test eax,eax
    jz tab_context_done
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMCOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov esi,eax
    xor ebx,ebx
tab_context_hit_loop:
    cmp ebx,esi
    jae tab_context_done
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMRECT
    mov r8d,ebx
    lea r9,[rsp+72]
    call SendMessageW
    test eax,eax
    jz tab_context_next
    mov eax,dword ptr [rsp+64]
    cmp eax,dword ptr [rsp+72]
    jl tab_context_next
    cmp eax,dword ptr [rsp+80]
    jge tab_context_next
    mov ecx,dword ptr [rsp+68]
    cmp ecx,dword ptr [rsp+76]
    jl tab_context_next
    cmp ecx,dword ptr [rsp+84]
    jge tab_context_next
    jmp tab_context_found
tab_context_next:
    inc ebx
    jmp tab_context_hit_loop
tab_context_found:
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov ecx,ebx
    call SwitchToTab
    test eax,eax
    jz tab_context_done
    call CreatePopupMenu
    mov rdi,rax
    test rax,rax
    jz tab_context_done
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_CLOSE_TAB
    lea r9,sCloseTab
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_CLOSE_OTHERS
    lea r9,sCloseOthers
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_CLOSE_LEFT
    lea r9,sCloseLeft
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_CLOSE_RIGHT
    lea r9,sCloseRight
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_DUP_TAB
    lea r9,sDuplicateTab
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_REOPEN_CLOSED
    lea r9,sReopenClosed
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_SEPARATOR
    xor r8d,r8d
    xor r9d,r9d
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_COPY_PATH
    lea r9,sCopyPath
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_COPY_FILENAME
    lea r9,sCopyFilename
    call AppendMenuW
    mov rcx,rdi
    mov edx,MF_STRING
    mov r8d,ID_OPEN_FOLDER
    lea r9,sOpenFolder
    call AppendMenuW
    mov rcx,rdi
    mov edx,TPM_RIGHTBUTTON
    mov r8d,dword ptr [rsp+56]
    mov r9d,dword ptr [rsp+60]
    mov qword ptr [rsp+32],0
    mov rax,g_main
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],0
    call TrackPopupMenu
    mov rcx,rdi
    call DestroyMenu
tab_context_done:
    add rsp,96
    pop rdi
    pop rsi
    pop rbx
    ret
TabContextMenu ENDP

InsertBlankLine PROC FRAME              ; ECX = 0 below, 1 above
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_read_only,FALSE
    jne insert_line_beep
    mov ebx,ecx                     ; direction
    mov qword ptr [rsp+32],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,dword ptr [rsp+32]
    call SendEditorMessage
    mov esi,eax                     ; caret display line
    mov edx,EM_LINEINDEX
    mov r8d,esi
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,-1
    je insert_line_beep
    mov edi,eax                     ; line start cp
    test ebx,ebx
    jnz insert_line_place           ; above: break goes at the line start
    ; below: the break goes after the line's visible content
    mov edx,EM_LINELENGTH
    mov r8d,edi
    xor r9d,r9d
    call SendEditorMessage
    add edi,eax
insert_line_place:
    mov edx,EM_SETSEL
    mov r8d,edi
    mov r9d,edi
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sCrlfText
    call SendEditorMessage
    ; land the caret on the new blank line
    test ebx,ebx
    jz insert_line_scroll           ; below: already right after the break
    mov edx,EM_SETSEL
    mov r8d,edi
    mov r9d,edi
    call SendEditorMessage
insert_line_scroll:
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    call FocusEditor
    jmp insert_line_done
insert_line_beep:
    mov ecx,30h
    call MessageBeep
insert_line_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
InsertBlankLine ENDP

; Every case-insensitive match of the selection (or the word at the caret)
; receives a background color; Esc or the menu clears the marks again. Only
; CFM_BACKCOLOR is touched, so syntax colors survive both directions.
HighlightOccurrences PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,80
    .allocstack 80
    .endprolog
    mov qword ptr [rsp+56],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+56]
    call SendEditorMessage
    call CaptureSelectionText
    mov rbx,rax                     ; query text (heap)
    test rax,rax
    jz highlight_occ_beep
    call ClearHighlights            ; marks never stack across runs
    mov g_suppress,TRUE
    ; marks are decoration: keep them off the user's undo stack
    xor ecx,ecx
    call SetSyntaxUndoRecording
    mov edx,WM_SETREDRAW
    call SendEditorCommand
    xor edi,edi                     ; scan position
    xor esi,esi                     ; applied count
highlight_occ_loop:
    cmp esi,100000
    jae highlight_occ_finish
    mov dword ptr [g_findtextex+0],edi
    mov dword ptr [g_findtextex+4],-1
    mov qword ptr [g_findtextex+8],rbx
    mov edx,EM_FINDTEXTEXW
    mov r8d,FR_DOWN
    lea r9,g_findtextex
    call SendEditorMessage
    cmp eax,-1
    je highlight_occ_finish
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,[g_findtextex+16]
    call SendEditorMessage
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov dword ptr [g_charformat+4],CFM_BACKCOLOR
    mov eax,g_clr_hl
    mov dword ptr [g_charformat+96],eax
    mov edx,EM_SETCHARFORMAT
    mov r8d,1                       ; SCF_SELECTION
    lea r9,g_charformat
    call SendEditorMessage
    mov eax,dword ptr [g_findtextex+20]
    cmp eax,edi
    jg short highlight_occ_advance
    inc eax                         ; guard against zero-width progress
highlight_occ_advance:
    mov edi,eax
    inc esi
    jmp highlight_occ_loop
highlight_occ_finish:
    test esi,esi
    jz short highlight_occ_flagged
    mov g_highlight_active,TRUE
highlight_occ_flagged:
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,[rsp+56]
    call SendEditorMessage
    mov ecx,TRUE
    call SetSyntaxUndoRecording
    mov edx,WM_SETREDRAW
    mov r8d,TRUE
    xor r9d,r9d
    call SendEditorMessage
    mov g_suppress,FALSE
    mov rcx,g_editor
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    mov r8,rbx
    call FreeBuffer
    jmp highlight_occ_done
highlight_occ_beep:
    mov ecx,30h
    call MessageBeep
highlight_occ_done:
    call FocusEditor
    add rsp,80
    pop rdi
    pop rsi
    pop rbx
    ret
HighlightOccurrences ENDP

ClearHighlights PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp g_highlight_active,FALSE
    je clear_highlight_done
    mov g_suppress,TRUE
    xor ecx,ecx
    call SetSyntaxUndoRecording
    call ClearCharFormat
    mov dword ptr [g_charformat+0],116
    mov dword ptr [g_charformat+4],CFM_BACKCOLOR
    mov dword ptr [g_charformat+8],CFE_AUTOBACKCOLOR
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_ALL
    lea r9,g_charformat
    call SendEditorMessage
    mov ecx,TRUE
    call SetSyntaxUndoRecording
    mov g_suppress,FALSE
    mov g_highlight_active,FALSE
    mov rcx,g_editor
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
clear_highlight_done:
    add rsp,40
    ret
ClearHighlights ENDP

ToggleTrimOnSave PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_trim_on_save,TRUE
    mov rcx,g_view_menu
    mov edx,ID_TRIM_ON_SAVE
    mov r8d,MF_BYCOMMAND
    cmp g_trim_on_save,FALSE
    je short trim_toggle_uncheck
    or r8d,MF_CHECKED
    jmp short trim_toggle_apply
trim_toggle_uncheck:
    or r8d,MF_UNCHECKED
trim_toggle_apply:
    call CheckMenuItem
    add rsp,40
    ret
ToggleTrimOnSave ENDP

ToggleSessionRemember PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_session_remember,TRUE
    mov rcx,g_view_menu
    mov edx,ID_SESSION
    mov r8d,MF_BYCOMMAND
    cmp g_session_remember,FALSE
    je short session_toggle_uncheck
    or r8d,MF_CHECKED
    jmp short session_toggle_apply
session_toggle_uncheck:
    or r8d,MF_UNCHECKED
session_toggle_apply:
    call CheckMenuItem
    add rsp,40
    ret
ToggleSessionRemember ENDP

TabBarHitTest PROC FRAME                ; ECX = packed client x,y; EAX = index or -1
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,72
    .allocstack 72
    .endprolog
    movsx eax,cx
    mov dword ptr [rsp+40],eax
    mov eax,ecx
    sar eax,16
    mov dword ptr [rsp+44],eax
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMCOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov ebx,eax
    xor esi,esi
tab_hit_loop:
    cmp esi,ebx
    jae tab_hit_miss
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMRECT
    mov r8d,esi
    lea r9,[rsp+48]
    call SendMessageW
    test eax,eax
    jz tab_hit_next
    mov eax,dword ptr [rsp+40]
    cmp eax,dword ptr [rsp+48]
    jl tab_hit_next
    cmp eax,dword ptr [rsp+56]
    jge tab_hit_next
    mov ecx,dword ptr [rsp+44]
    cmp ecx,dword ptr [rsp+52]
    jl tab_hit_next
    cmp ecx,dword ptr [rsp+60]
    jge tab_hit_next
    mov eax,esi
    jmp tab_hit_done
tab_hit_next:
    inc esi
    jmp tab_hit_loop
tab_hit_miss:
    mov eax,-1
tab_hit_done:
    add rsp,72
    pop rsi
    pop rbx
    ret
TabBarHitTest ENDP

TabBarMiddleClose PROC FRAME            ; ECX = packed client x,y
    sub rsp,40
    .allocstack 40
    .endprolog
    call TabBarHitTest
    cmp eax,-1
    je middle_close_done
    mov dword ptr [rsp+32],eax
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    mov ecx,dword ptr [rsp+32]
    call SwitchToTab
    test eax,eax
    jz middle_close_done
    call CloseCurrentTab
    mov rcx,g_tab_control
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    call FocusEditor
middle_close_done:
    add rsp,40
    ret
TabBarMiddleClose ENDP

TabBarDoubleClick PROC FRAME            ; ECX = packed client x,y
    sub rsp,40
    .allocstack 40
    .endprolog
    call TabBarHitTest
    cmp eax,-1
    jne dblclick_done               ; clicks on a real tab keep their meaning
    call NewTab
    call FocusEditor
dblclick_done:
    add rsp,40
    ret
TabBarDoubleClick ENDP

; The [Session] INI section stores every open document that has a path. It is
; rewritten at shutdown and replayed on a bare startup, Notepad++ style.
SaveSessionToIni PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp word ptr g_ini_path,0
    je session_save_done
    lea rcx,sIniSessionSection
    xor edx,edx
    xor r8d,r8d
    lea r9,g_ini_path
    call WritePrivateProfileStringW
    cmp g_session_remember,FALSE
    je session_save_done
    xor ebx,ebx                     ; tab index
    mov esi,1                       ; INI key ordinal
session_save_loop:
    cmp ebx,g_tab_count
    jae session_save_done
    cmp ebx,g_tab_active
    jne short session_save_stored
    lea rdi,g_path                  ; the active tab's live path
    jmp short session_save_have
session_save_stored:
    mov ecx,ebx
    call TabPathAddress
    mov rdi,rax
session_save_have:
    cmp word ptr [rdi],0
    je short session_save_next
    lea rcx,g_ini_key_text
    lea rdx,sIniSessionKeyFmt
    mov r8d,esi
    call wsprintfW
    lea rcx,sIniSessionSection
    lea rdx,g_ini_key_text
    mov r8,rdi
    lea r9,g_ini_path
    call WritePrivateProfileStringW
    inc esi
session_save_next:
    inc ebx
    jmp session_save_loop
session_save_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
SaveSessionToIni ENDP

RestoreSession PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,64
    .allocstack 64
    .endprolog
    cmp word ptr g_ini_path,0
    je session_restore_done
    cmp g_session_remember,FALSE
    je session_restore_done
    ; a command-line document wins over the stored session
    cmp word ptr g_path,0
    jne session_restore_done
    cmp g_dirty,FALSE
    jne session_restore_done
    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    jnz session_restore_done
    xor ebx,ebx
session_restore_loop:
    cmp ebx,MAX_TABS
    jae session_restore_done
    lea rcx,g_ini_key_text
    lea rdx,sIniSessionKeyFmt
    lea r8d,[rbx+1]
    call wsprintfW
    lea rcx,sIniSessionSection
    lea rdx,g_ini_key_text
    lea r8,sEmpty
    lea r9,g_dialog_path
    mov qword ptr [rsp+32],260
    lea rax,g_ini_path
    mov qword ptr [rsp+40],rax
    call GetPrivateProfileStringW
    test eax,eax
    jz session_restore_done
    ; a pristine untitled tab is reused; anything else opens a new tab
    cmp word ptr g_path,0
    jne session_restore_new_tab
    cmp g_dirty,FALSE
    jne session_restore_new_tab
    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    jz session_restore_load
session_restore_new_tab:
    call NewTab
    test eax,eax
    jz session_restore_done
session_restore_load:
    lea rcx,g_dialog_path
    call LoadPath
    inc ebx
    jmp session_restore_loop
session_restore_done:
    add rsp,64
    pop rbx
    ret
RestoreSession ENDP

; Prints the active document through the RichEdit renderer with 3/4 inch
; margins. EM_FORMATRANGE paginates; the loop stops on any lack of progress.
PrintDocument PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,64
    .allocstack 64
    .endprolog
    mov rcx,g_editor
    call GetWindowTextLengthW
    test eax,eax
    jz print_beep
    mov dword ptr [rsp+48],eax      ; total characters
    xor eax,eax
    lea rcx,g_printdlg
    mov edx,15
print_zero_dlg:
    mov qword ptr [rcx],rax
    add rcx,8
    dec edx
    jnz print_zero_dlg
    mov dword ptr [g_printdlg+0],120
    mov rax,g_main
    mov qword ptr [g_printdlg+8],rax
    mov dword ptr [g_printdlg+40],PD_RETURNDC or PD_NOSELECTION or PD_NOPAGENUMS or PD_USEDEVMODECOPIES
    mov word ptr [g_printdlg+52],1
    lea rcx,g_printdlg
    call PrintDlgW
    test eax,eax
    jz print_done
    mov rbx,qword ptr [g_printdlg+32]
    test rbx,rbx
    jz print_free_handles
    mov rcx,rbx
    mov edx,LOGPIXELSX
    call GetDeviceCaps
    mov esi,eax
    mov rcx,rbx
    mov edx,LOGPIXELSY
    call GetDeviceCaps
    mov edi,eax
    mov rcx,rbx
    mov edx,HORZRES
    call GetDeviceCaps
    mov ecx,eax
    mov edx,1440
    mov r8d,esi
    call MulDiv
    mov dword ptr [rsp+40],eax      ; page width in twips
    mov rcx,rbx
    mov edx,VERTRES
    call GetDeviceCaps
    mov ecx,eax
    mov edx,1440
    mov r8d,edi
    call MulDiv
    mov dword ptr [rsp+44],eax      ; page height in twips
    mov qword ptr [g_formatrange+0],rbx
    mov qword ptr [g_formatrange+8],rbx
    mov dword ptr [g_formatrange+32],0
    mov dword ptr [g_formatrange+36],0
    mov eax,dword ptr [rsp+40]
    mov dword ptr [g_formatrange+40],eax
    mov eax,dword ptr [rsp+44]
    mov dword ptr [g_formatrange+44],eax
    mov dword ptr [g_docinfo+0],40
    lea rax,sApp
    mov qword ptr [g_docinfo+8],rax
    mov qword ptr [g_docinfo+16],0
    mov qword ptr [g_docinfo+24],0
    mov dword ptr [g_docinfo+32],0
    mov rcx,rbx
    lea rdx,g_docinfo
    call StartDocW
    test eax,eax
    jle print_delete_dc
    mov dword ptr [rsp+52],0        ; current character position
print_page_loop:
    mov rcx,rbx
    call StartPage
    test eax,eax
    jle print_end_doc
    mov dword ptr [g_formatrange+16],1080
    mov dword ptr [g_formatrange+20],1080
    mov eax,dword ptr [rsp+40]
    sub eax,1080
    mov dword ptr [g_formatrange+24],eax
    mov eax,dword ptr [rsp+44]
    sub eax,1080
    mov dword ptr [g_formatrange+28],eax
    mov eax,dword ptr [rsp+52]
    mov dword ptr [g_formatrange+48],eax
    mov dword ptr [g_formatrange+52],-1
    mov edx,EM_FORMATRANGE
    mov r8d,TRUE
    lea r9,g_formatrange
    call SendEditorMessage
    mov esi,eax
    mov rcx,rbx
    call EndPage
    cmp esi,dword ptr [rsp+52]
    jle print_end_doc
    mov dword ptr [rsp+52],esi
    cmp esi,dword ptr [rsp+48]
    jl print_page_loop
print_end_doc:
    mov rcx,rbx
    call EndDoc
    mov edx,EM_FORMATRANGE
    call SendEditorCommand
print_delete_dc:
    mov rcx,rbx
    call DeleteDC
print_free_handles:
    mov rax,qword ptr [g_printdlg+16]
    test rax,rax
    jz short print_free_names
    mov rcx,rax
    call GlobalFree
print_free_names:
    mov rax,qword ptr [g_printdlg+24]
    test rax,rax
    jz short print_done
    mov rcx,rax
    call GlobalFree
    jmp short print_done
print_beep:
    mov ecx,30h
    call MessageBeep
print_done:
    add rsp,64
    pop rdi
    pop rsi
    pop rbx
    ret
PrintDocument ENDP

CompleteIsWordChar PROC                 ; ECX = UTF-16 unit, EAX = 1 for word char
    mov eax,1
    cmp ecx,'_'
    je word_char_done
    cmp ecx,'0'
    jb word_char_no
    cmp ecx,'9'
    jbe word_char_done
    cmp ecx,'A'
    jb word_char_no
    cmp ecx,'Z'
    jbe word_char_done
    cmp ecx,'a'
    jb word_char_no
    cmp ecx,'z'
    jbe word_char_done
    cmp ecx,80h
    jae word_char_done
word_char_no:
    xor eax,eax
word_char_done:
    ret
CompleteIsWordChar ENDP

; Ctrl+Space completion: every word in the document that extends the prefix
; at the caret becomes a popup-menu entry anchored under the caret. A single
; candidate is inserted without the menu.
CompleteWord PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,80
    .allocstack 80
    .endprolog
    xor r13d,r13d
    cmp g_read_only,FALSE
    jne complete_beep
    mov qword ptr [rsp+56],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+56]
    call SendEditorMessage
    mov ebx,dword ptr [rsp+56]      ; caret position
    mov edx,EM_FINDWORDBREAK
    mov r8d,WB_LEFT
    mov r9d,ebx
    call SendEditorMessage
    mov esi,eax                     ; word start cp
    mov edi,ebx
    sub edi,esi                     ; prefix length
    jle complete_beep
    cmp edi,48
    jg complete_beep
    mov dword ptr [g_textrange+0],esi
    mov dword ptr [g_textrange+4],ebx
    lea rax,g_complete_prefix
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    cmp eax,edi
    jne complete_beep
    ; The word-break helper may include the preceding break; skip any
    ; leading non-word characters and move the replacement start with them.
    xor r14d,r14d
complete_lead_scan:
    cmp r14d,edi
    jae complete_beep
    lea rdx,g_complete_prefix
    movzx ecx,word ptr [rdx+r14*2]
    call CompleteIsWordChar
    test eax,eax
    jnz short complete_lead_done
    inc r14d
    jmp complete_lead_scan
complete_lead_done:
    test r14d,r14d
    jz short complete_prefix_ready
    add esi,r14d
    sub edi,r14d
    xor eax,eax
complete_prefix_shift:
    cmp eax,edi
    jae short complete_prefix_shifted
    lea rdx,g_complete_prefix
    mov ecx,r14d
    add ecx,eax
    movzx ecx,word ptr [rdx+rcx*2]
    mov word ptr [rdx+rax*2],cx
    inc eax
    jmp complete_prefix_shift
complete_prefix_shifted:
    lea rdx,g_complete_prefix
    mov word ptr [rdx+rdi*2],0
complete_prefix_ready:
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov r12d,eax
    test eax,eax
    jz complete_beep
    lea r8,[rax*2+2]
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz complete_beep
    mov rcx,g_editor
    mov rdx,rax
    lea r8d,[r12+1]
    call GetWindowTextW
    mov r12d,eax
    mov g_complete_count,0
    xor r14d,r14d
complete_scan:
    cmp r14d,r12d
    jae complete_present
    movzx ecx,word ptr [r13+r14*2]
    call CompleteIsWordChar
    test eax,eax
    jnz short complete_word_start
    inc r14d
    jmp complete_scan
complete_word_start:
    mov r15d,r14d
complete_word_run:
    inc r14d
    cmp r14d,r12d
    jae short complete_word_ended
    movzx ecx,word ptr [r13+r14*2]
    call CompleteIsWordChar
    test eax,eax
    jnz complete_word_run
complete_word_ended:
    mov eax,r14d
    sub eax,r15d
    cmp eax,edi
    jle complete_scan               ; must extend the prefix
    cmp eax,60
    jg complete_scan
    mov dword ptr [rsp+48],eax
    lea rcx,[r13+r15*2]
    mov edx,edi
    lea r8,g_complete_prefix
    mov r9d,edi
    mov qword ptr [rsp+32],TRUE
    call CompareStringOrdinal
    cmp eax,2
    jne complete_scan
    xor ebx,ebx
complete_dupe_scan:
    cmp ebx,g_complete_count
    jae complete_store
    mov eax,ebx
    shl eax,7
    lea rcx,g_complete_words
    add rcx,rax
    mov edx,-1
    lea r8,[r13+r15*2]
    mov r9d,dword ptr [rsp+48]
    mov qword ptr [rsp+32],TRUE
    call CompareStringOrdinal
    cmp eax,2
    je complete_scan
    inc ebx
    jmp complete_dupe_scan
complete_store:
    mov eax,g_complete_count
    cmp eax,MAX_COMPLETIONS
    jae complete_present
    shl eax,7
    lea rcx,g_complete_words
    add rcx,rax
    mov edx,dword ptr [rsp+48]
    lea r8,[r13+r15*2]
    xor eax,eax
complete_copy:
    cmp eax,edx
    jae short complete_copied
    mov r10w,word ptr [r8+rax*2]
    mov word ptr [rcx+rax*2],r10w
    inc eax
    jmp complete_copy
complete_copied:
    mov word ptr [rcx+rax*2],0
    inc g_complete_count
    jmp complete_scan

complete_present:
    cmp g_complete_count,0
    je complete_free_beep
    cmp g_complete_count,1
    jne complete_menu
    xor ecx,ecx
    jmp complete_insert
complete_menu:
    call CreatePopupMenu
    mov qword ptr [rsp+64],rax
    test rax,rax
    jz complete_free
    xor ebx,ebx
complete_menu_fill:
    cmp ebx,g_complete_count
    jae short complete_menu_show
    mov eax,ebx
    shl eax,7
    lea r9,g_complete_words
    add r9,rax
    mov rcx,qword ptr [rsp+64]
    mov edx,MF_STRING
    lea r8d,[rbx+ID_COMPLETE_FIRST]
    call AppendMenuW
    inc ebx
    jmp complete_menu_fill
complete_menu_show:
    mov dword ptr [rsp+48],0
    mov dword ptr [rsp+52],0
    mov edx,EM_POSFROMCHAR
    lea r8,[rsp+48]
    mov r9d,dword ptr [rsp+56]
    call SendEditorMessage
    mov rcx,g_editor
    lea rdx,[rsp+48]
    call ClientToScreen
    mov ecx,g_font_pt
    lea ecx,[rcx*4+rcx]
    mov edx,g_dpi
    mov r8d,288
    call MulDiv
    add dword ptr [rsp+52],eax
    mov r8d,dword ptr [rsp+48]
    mov r9d,dword ptr [rsp+52]
    mov rcx,qword ptr [rsp+64]
    mov edx,TPM_RETURNCMD
    mov qword ptr [rsp+32],0
    mov rax,g_main
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],0
    call TrackPopupMenu
    mov ebx,eax
    mov rcx,qword ptr [rsp+64]
    call DestroyMenu
    cmp ebx,ID_COMPLETE_FIRST
    jb complete_free
    cmp ebx,ID_COMPLETE_LAST
    ja complete_free
    lea ecx,[rbx-ID_COMPLETE_FIRST]
complete_insert:
    shl ecx,7
    lea rax,g_complete_words
    add rax,rcx
    mov qword ptr [rsp+72],rax
    mov edx,EM_SETSEL
    mov r8d,esi
    mov r9d,dword ptr [rsp+56]
    call SendEditorMessage
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,qword ptr [rsp+72]
    call SendEditorMessage
complete_free:
    mov r8,r13
    call FreeBuffer
    jmp complete_done
complete_free_beep:
    mov r8,r13
    call FreeBuffer
complete_beep:
    mov ecx,30h
    call MessageBeep
complete_done:
    call FocusEditor
    add rsp,80
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
CompleteWord ENDP

; -----------------------------------------------------------------------------
; Find in Files: recursively searches the active document's folder for the
; selection (or word at the caret) and writes a clickable report into a new
; tab. F4 on a "path(line): text" row reopens that file at that line.
; -----------------------------------------------------------------------------

FifAppendText PROC FRAME                ; RCX = text, EDX = chars or -1
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    mov rbx,rcx
    mov edi,edx
    cmp edi,-1
    jne short fif_append_have_len
    mov rcx,rbx
    call lstrlenW
    mov edi,eax
fif_append_have_len:
    test edi,edi
    jz fif_append_done
    mov eax,g_fif_len
    add eax,edi
    inc eax
    cmp eax,g_fif_cap
    jbe short fif_append_copy
    mov ecx,g_fif_cap
    shl ecx,1
    cmp ecx,eax
    jae short fif_append_newcap
    mov ecx,eax
    add ecx,4096
fif_append_newcap:
    mov dword ptr [rsp+32],ecx
    mov r9d,ecx
    add r9,r9
    mov rcx,g_heap
    xor edx,edx
    mov r8,g_fif_ptr
    call HeapReAlloc
    test rax,rax
    jz fif_append_done              ; allocation failed: drop this append
    mov g_fif_ptr,rax
    mov eax,dword ptr [rsp+32]
    mov g_fif_cap,eax
fif_append_copy:
    mov r8,g_fif_ptr
    mov eax,g_fif_len
    lea r8,[r8+rax*2]
    xor eax,eax
fif_append_loop:
    cmp eax,edi
    jae short fif_append_tail
    mov cx,word ptr [rbx+rax*2]
    mov word ptr [r8+rax*2],cx
    inc eax
    jmp fif_append_loop
fif_append_tail:
    mov word ptr [r8+rax*2],0
    mov eax,g_fif_len
    add eax,edi
    mov g_fif_len,eax
fif_append_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
FifAppendText ENDP

FifWantFile PROC FRAME                  ; RCX = file name; EAX = 1 when searchable
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rbx,rcx
    xor esi,esi
fif_want_scan:
    movzx eax,word ptr [rbx]
    test eax,eax
    jz short fif_want_scanned
    cmp eax,'.'
    jne short fif_want_next
    lea rsi,[rbx+2]
fif_want_next:
    add rbx,2
    jmp fif_want_scan
fif_want_scanned:
    test rsi,rsi
    jz fif_want_no
    lea rbx,ExtensionTable
fif_want_loop:
    movzx r8d,word ptr [rbx]
    lea rax,UiTextBase
    add r8,rax
    mov rcx,rsi
    mov edx,-1
    mov r9d,-1
    mov qword ptr [rsp+32],TRUE
    call CompareStringOrdinal
    cmp eax,2
    je short fif_want_yes
    add rbx,4
    lea rax,ExtensionTableEnd
    cmp rbx,rax
    jb fif_want_loop
    jmp short fif_want_no
fif_want_yes:
    mov eax,1
    jmp short fif_want_done
fif_want_no:
    xor eax,eax
fif_want_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
FifWantFile ENDP

FifScanFile PROC FRAME                  ; RCX = full path of a candidate file
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,112
    .allocstack 112
    .endprolog
    mov r15,rcx
    xor ebx,ebx
    xor r13d,r13d
    mov rcx,r15
    mov edx,GENERIC_READ
    mov r8d,FILE_SHARE_READ
    xor r9d,r9d
    mov qword ptr [rsp+32],OPEN_EXISTING
    mov qword ptr [rsp+40],FILE_FLAG_SEQUENTIAL_SCAN
    mov qword ptr [rsp+48],0
    call CreateFileW
    cmp rax,INVALID_HANDLE_VALUE
    je fif_file_done
    mov qword ptr [rsp+56],rax
    mov rcx,rax
    lea rdx,[rsp+64]
    call GetFileSizeEx
    test eax,eax
    jz fif_file_close
    mov rax,qword ptr [rsp+64]
    test rax,rax
    jz fif_file_close
    cmp rax,2097152
    ja fif_file_close
    lea r8,[rax+2]
    call AllocateBuffer
    mov rbx,rax
    test rax,rax
    jz fif_file_close
    mov rcx,qword ptr [rsp+56]
    mov rdx,rbx
    mov r8d,dword ptr [rsp+64]
    lea r9,[rsp+72]
    mov qword ptr [rsp+32],0
    call ReadFile
    mov edi,eax
    mov rcx,qword ptr [rsp+56]
    call CloseHandle
    test edi,edi
    jz fif_file_free_bytes
    inc g_fif_scanned
    mov eax,dword ptr [rsp+72]
    mov dword ptr [rsp+64],eax
    mov dword ptr [rsp+84],0
    cmp eax,2
    jb fif_decode_utf8
    cmp word ptr [rbx],0FEFFh
    jne fif_probe_bom8
    lea rsi,[rbx+2]
    mov r12d,eax
    sub r12d,2
    shr r12d,1
    jmp fif_decoded
fif_probe_bom8:
    cmp eax,3
    jb fif_decode_utf8
    cmp byte ptr [rbx],0EFh
    jne fif_decode_utf8
    cmp byte ptr [rbx+1],0BBh
    jne fif_decode_utf8
    cmp byte ptr [rbx+2],0BFh
    jne fif_decode_utf8
    mov dword ptr [rsp+84],3
fif_decode_utf8:
    mov ecx,CP_UTF8
fif_decode_try:
    mov dword ptr [rsp+88],ecx
    mov eax,dword ptr [rsp+84]
    mov r9d,dword ptr [rsp+64]
    sub r9d,eax
    jle fif_file_free_bytes
    xor edx,edx
    lea r8,[rbx+rax]
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    call MultiByteToWideChar
    test eax,eax
    jnz short fif_decode_alloc
    cmp dword ptr [rsp+88],CP_ACP
    je fif_file_free_bytes
    mov ecx,CP_ACP
    jmp fif_decode_try
fif_decode_alloc:
    mov r12d,eax
    lea r8,[rax*2+2]
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz fif_file_free_bytes
    mov ecx,dword ptr [rsp+88]
    xor edx,edx
    mov eax,dword ptr [rsp+84]
    lea r8,[rbx+rax]
    mov r9d,dword ptr [rsp+64]
    sub r9d,dword ptr [rsp+84]
    mov qword ptr [rsp+32],r13
    mov eax,r12d
    mov qword ptr [rsp+40],rax
    call MultiByteToWideChar
    mov rsi,r13
fif_decoded:
    mov dword ptr [rsp+76],1        ; line number
    mov dword ptr [rsp+80],FALSE    ; file already counted
    xor r14d,r14d
fif_line_loop:
    cmp r14d,r12d
    jae fif_file_free
    mov edi,r14d                    ; line start
fif_line_scan:
    cmp r14d,r12d
    jae short fif_line_have
    movzx eax,word ptr [rsi+r14*2]
    cmp eax,13
    je short fif_line_have
    cmp eax,10
    je short fif_line_have
    inc r14d
    jmp fif_line_scan
fif_line_have:
    mov eax,r14d
    sub eax,edi
    mov dword ptr [rsp+92],eax
    jz fif_line_advance
    mov eax,g_fif_hits
    cmp eax,FIF_MAX_HITS
    jae fif_line_advance
    mov ecx,FIND_FROMSTART
    lea rdx,[rsi+rdi*2]
    mov r8d,dword ptr [rsp+92]
    lea r9,g_fif_query
    mov eax,g_fif_qlen
    mov qword ptr [rsp+32],rax
    mov qword ptr [rsp+40],TRUE
    call FindStringOrdinal
    cmp eax,-1
    je fif_line_advance
    inc g_fif_hits
    cmp dword ptr [rsp+80],FALSE
    jne short fif_hit_counted
    mov dword ptr [rsp+80],TRUE
    inc g_fif_files
fif_hit_counted:
    lea rcx,g_fif_line
    lea rdx,sFifLineFmt
    mov r8,r15
    mov r9d,dword ptr [rsp+76]
    call wsprintfW
    lea rcx,g_fif_line
    mov edx,-1
    call FifAppendText
    mov edx,dword ptr [rsp+92]
    cmp edx,240
    jle short fif_hit_capped
    mov edx,240
fif_hit_capped:
    lea rcx,[rsi+rdi*2]
    call FifAppendText
    lea rcx,sCrlfText
    mov edx,2
    call FifAppendText
fif_line_advance:
    cmp r14d,r12d
    jae fif_file_free
    movzx eax,word ptr [rsi+r14*2]
    inc r14d
    cmp eax,13
    jne short fif_line_counted
    cmp r14d,r12d
    jae short fif_line_counted
    cmp word ptr [rsi+r14*2],10
    jne short fif_line_counted
    inc r14d
fif_line_counted:
    inc dword ptr [rsp+76]
    jmp fif_line_loop
fif_file_close:
    mov rcx,qword ptr [rsp+56]
    call CloseHandle
    jmp short fif_file_done
fif_file_free:
    test r13,r13
    jz short fif_file_free_bytes
    mov r8,r13
    call FreeBuffer
fif_file_free_bytes:
    mov r8,rbx
    call FreeBuffer
fif_file_done:
    add rsp,112
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
FifScanFile ENDP

FifScanDir PROC FRAME                   ; RCX = folder (no trailing slash), EDX = depth
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,1712
    .allocstack 1712
    .endprolog
    mov rbx,rcx
    mov esi,edx
    cmp esi,FIF_MAX_DEPTH
    jae fif_dir_done
    lea rcx,[rsp+656]
    mov rdx,rbx
    call lstrcpyW
    lea rcx,[rsp+656]
    lea rdx,sFifStar
    call lstrcatW
    lea rcx,[rsp+656]
    lea rdx,[rsp+64]
    call FindFirstFileW
    cmp rax,INVALID_HANDLE_VALUE
    je fif_dir_done
    mov qword ptr [rsp+40],rax
fif_dir_loop:
    ; dot-prefixed entries (".", "..", ".git", ...) are skipped entirely
    cmp word ptr [rsp+64+44],'.'
    je fif_dir_next
    lea rcx,[rsp+1184]
    mov rdx,rbx
    call lstrcpyW
    lea rcx,[rsp+1184]
    lea rdx,sFifBackslash
    call lstrcatW
    lea rcx,[rsp+1184]
    lea rdx,[rsp+64+44]
    call lstrcatW
    test dword ptr [rsp+64],FILE_ATTRIBUTE_DIRECTORY
    jz short fif_dir_file
    lea rcx,[rsp+1184]
    lea edx,[rsi+1]
    call FifScanDir
    jmp short fif_dir_capacity
fif_dir_file:
    lea rcx,[rsp+64+44]
    call FifWantFile
    test eax,eax
    jz short fif_dir_capacity
    lea rcx,[rsp+1184]
    call FifScanFile
fif_dir_capacity:
    mov eax,g_fif_hits
    cmp eax,FIF_MAX_HITS
    jae fif_dir_close
fif_dir_next:
    mov rcx,qword ptr [rsp+40]
    lea rdx,[rsp+64]
    call FindNextFileW
    test eax,eax
    jnz fif_dir_loop
fif_dir_close:
    mov rcx,qword ptr [rsp+40]
    call FindClose
fif_dir_done:
    add rsp,1712
    pop rdi
    pop rsi
    pop rbx
    ret
FifScanDir ENDP

FindInFiles PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp word ptr g_path,0
    je fif_need_file_msg
    call CaptureSelectionText
    mov rbx,rax
    test rax,rax
    jz fif_entry_beep
    mov esi,edx
    ; The word-break helper may sweep in the preceding line break; strip
    ; whitespace from both ends before treating the text as a query.
    mov rdi,rbx
fif_lead_trim:
    test esi,esi
    jz fif_query_free_beep
    movzx eax,word ptr [rdi]
    cmp eax,' '
    je short fif_lead_step
    cmp eax,9
    je short fif_lead_step
    cmp eax,13
    je short fif_lead_step
    cmp eax,10
    jne short fif_tail_trim
fif_lead_step:
    add rdi,2
    dec esi
    jmp fif_lead_trim
fif_tail_trim:
    mov eax,esi
fif_tail_loop:
    test eax,eax
    jz short fif_tail_done
    movzx ecx,word ptr [rdi+rax*2-2]
    cmp ecx,' '
    je short fif_tail_step
    cmp ecx,9
    je short fif_tail_step
    cmp ecx,13
    je short fif_tail_step
    cmp ecx,10
    jne short fif_tail_done
fif_tail_step:
    dec eax
    jmp fif_tail_loop
fif_tail_done:
    mov esi,eax
    cmp esi,120
    jle short fif_query_capped
    mov esi,120
fif_query_capped:
    xor eax,eax
fif_query_copy:
    cmp eax,esi
    jae short fif_query_done
    mov cx,word ptr [rdi+rax*2]
    lea rdx,g_fif_query
    mov word ptr [rdx+rax*2],cx
    inc eax
    jmp fif_query_copy
fif_query_done:
    lea rcx,g_fif_query
    mov word ptr [rcx+rax*2],0
    mov g_fif_qlen,esi
    mov r8,rbx
    call FreeBuffer
    test esi,esi
    jz fif_entry_beep
    jmp short fif_have_query
fif_query_free_beep:
    mov r8,rbx
    call FreeBuffer
    jmp fif_entry_beep
fif_have_query:
    lea rcx,g_fif_dir
    lea rdx,g_path
    call lstrcpyW
    lea rcx,g_fif_dir
    xor eax,eax
    mov esi,-1
fif_sep_scan:
    movzx edx,word ptr [rcx+rax*2]
    test edx,edx
    jz short fif_sep_scanned
    cmp edx,'\'
    jne short fif_sep_fwd
    mov esi,eax
fif_sep_fwd:
    cmp edx,'/'
    jne short fif_sep_step
    mov esi,eax
fif_sep_step:
    inc eax
    jmp fif_sep_scan
fif_sep_scanned:
    cmp esi,-1
    je fif_entry_beep
    test esi,esi
    jz fif_entry_beep
    lea rcx,g_fif_dir
    mov word ptr [rcx+rsi*2],0
    mov g_fif_len,0
    mov g_fif_hits,0
    mov g_fif_files,0
    mov g_fif_scanned,0
    mov r8d,16384
    call AllocateBuffer
    mov g_fif_ptr,rax
    test rax,rax
    jz fif_entry_beep
    mov g_fif_cap,8192
    lea rcx,sFifHead1
    mov edx,-1
    call FifAppendText
    lea rcx,g_fif_query
    mov edx,-1
    call FifAppendText
    lea rcx,sFifHead2
    mov edx,-1
    call FifAppendText
    lea rcx,g_fif_dir
    mov edx,-1
    call FifAppendText
    lea rcx,sFifDblCrlf
    mov edx,-1
    call FifAppendText
    lea rcx,g_fif_dir
    xor edx,edx
    call FifScanDir
    cmp g_fif_hits,0
    jne short fif_have_hits
    lea rcx,sFifNoMatches
    mov edx,-1
    call FifAppendText
    lea rcx,sCrlfText
    mov edx,2
    call FifAppendText
    jmp short fif_show
fif_have_hits:
    lea rcx,g_fif_line
    lea rdx,sFifSummaryFmt
    mov r8d,g_fif_hits
    mov r9d,g_fif_files
    mov eax,g_fif_scanned
    mov qword ptr [rsp+32],rax
    call wsprintfW
    lea rcx,g_fif_line
    mov edx,-1
    call FifAppendText
fif_show:
    call NewTab
    test eax,eax
    jz fif_release
    mov g_suppress,TRUE
    mov rcx,g_editor
    mov rdx,g_fif_ptr
    call SetWindowTextW
    mov g_suppress,FALSE
    xor ecx,ecx
    call SetLanguageMode
    mov g_dirty,FALSE
    call UpdateTitle
    call StatusRefresh
    call GutterRefresh
    call FocusEditor
fif_release:
    mov r8,g_fif_ptr
    test r8,r8
    jz short fif_entry_done
    call FreeBuffer
    mov g_fif_ptr,0
    jmp short fif_entry_done
fif_need_file_msg:
    lea rdx,sFifNeedsFile
    mov r9d,MB_OK or MB_ICONINFORMATION
    call EditorMessageBox
    jmp short fif_entry_done
fif_entry_beep:
    mov ecx,30h
    call MessageBeep
fif_entry_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
FindInFiles ENDP

OpenResultLine PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    mov qword ptr [rsp+32],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+32]
    call SendEditorMessage
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,dword ptr [rsp+32]
    call SendEditorMessage
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,-1
    je result_beep
    mov ebx,eax
    mov edx,EM_LINELENGTH
    mov r8d,ebx
    xor r9d,r9d
    call SendEditorMessage
    mov esi,eax
    cmp esi,600
    jle short result_len_ok
    mov esi,600
result_len_ok:
    test esi,esi
    jz result_beep
    mov dword ptr [g_textrange+0],ebx
    lea eax,[rbx+rsi]
    mov dword ptr [g_textrange+4],eax
    lea rax,g_fif_line
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    lea rcx,g_fif_line
    mov word ptr [rcx+rsi*2],0
    xor ebx,ebx
result_parse:
    lea rax,g_fif_line
    movzx ecx,word ptr [rax+rbx*2]
    test ecx,ecx
    jz result_beep
    cmp ecx,'('
    je short result_digits
    inc ebx
    jmp result_parse
result_digits:
    xor edi,edi
    lea edx,[rbx+1]
result_digit_loop:
    lea rax,g_fif_line
    movzx ecx,word ptr [rax+rdx*2]
    cmp ecx,'0'
    jb short result_digits_done
    cmp ecx,'9'
    ja short result_digits_done
    imul edi,edi,10
    lea edi,[rdi+rcx-30h]
    inc edx
    cmp edi,1000000
    jle result_digit_loop
    jmp result_next_paren
result_digits_done:
    lea eax,[rbx+1]
    cmp edx,eax
    je short result_next_paren
    lea rax,g_fif_line
    cmp word ptr [rax+rdx*2],')'
    jne short result_next_paren
    cmp word ptr [rax+rdx*2+2],':'
    jne short result_next_paren
    cmp ebx,3
    jae result_found
result_next_paren:
    inc ebx
    jmp result_parse
result_found:
    lea rax,g_fif_line
    mov word ptr [rax+rbx*2],0
    lea rcx,g_dialog_path
    lea rdx,g_fif_line
    call lstrcpyW
    ; a results tab is never pristine, so the file opens in a fresh tab
    call NewTab
    test eax,eax
    jz result_beep
    lea rcx,g_dialog_path
    call LoadPath
    test eax,eax
    jz result_done
    mov eax,edi
    test eax,eax
    jz short result_line_one
    dec eax
result_line_one:
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendEditorMessage
    cmp eax,-1
    jne short result_have_cp
    mov rcx,g_editor
    call GetWindowTextLengthW
result_have_cp:
    mov edx,EM_SETSEL
    mov r8d,eax
    mov r9d,eax
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    call FocusEditor
    jmp short result_done
result_beep:
    mov ecx,30h
    call MessageBeep
result_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
OpenResultLine ENDP
ENDIF

; -----------------------------------------------------------------------------
; Window procedure -- message dispatch is intentionally flat and predictable.
; -----------------------------------------------------------------------------

IFDEF FAMILYCODEPAD
; -----------------------------------------------------------------------------
; Expansion wave 1: pseudo-random engine, extra case transforms, inserts and
; line surgery. All document mutations run through the same RichEdit messages
; the original commands use, so undo grouping and dirty tracking stay intact.
; -----------------------------------------------------------------------------

Random64 PROC FRAME                      ; RAX = next xorshift64* value
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp g_rng_state,0
    jne short rng_step
    ; Lazy seed: the performance counter never legitimately reads zero here.
    lea rcx,[rsp+32]
    call QueryPerformanceCounter
    mov rax,qword ptr [rsp+32]
    or rax,1
    mov g_rng_state,rax
rng_step:
    mov rax,g_rng_state
    mov rdx,rax
    shr rdx,12
    xor rax,rdx
    mov rdx,rax
    shl rdx,25
    xor rax,rdx
    mov rdx,rax
    shr rdx,27
    xor rax,rdx
    mov g_rng_state,rax
    mov rdx,2545F4914F6CDD1Dh
    imul rax,rdx
    add rsp,40
    ret
Random64 ENDP

RandomRange PROC FRAME                   ; ECX = exclusive bound, EAX = pick
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,ecx
    xor eax,eax
    cmp ebx,1
    jbe short random_range_done
    call Random64
    xor edx,edx
    mov ecx,ebx
    div rcx
    mov eax,edx
random_range_done:
    add rsp,32
    pop rbx
    ret
RandomRange ENDP

ParseLeadingNumber PROC                  ; RCX=text, EDX=chars; RAX=value
    ; Lines without a leading integer report the maximum value, so they sink
    ; below every numbered line in an ascending numeric sort.
    xor r8d,r8d
    xor r9d,r9d
pln_skip_ws:
    cmp r8d,edx
    jae pln_none
    movzx eax,word ptr [rcx+r8*2]
    cmp ax,' '
    je short pln_advance
    cmp ax,9
    jne short pln_sign
pln_advance:
    inc r8d
    jmp short pln_skip_ws
pln_sign:
    cmp ax,'-'
    jne short pln_first_digit
    mov r9d,1
    inc r8d
    cmp r8d,edx
    jae pln_none
    movzx eax,word ptr [rcx+r8*2]
pln_first_digit:
    sub eax,'0'
    cmp eax,9
    ja pln_none
    xor r11,r11
pln_digit_loop:
    cmp r8d,edx
    jae short pln_done
    movzx eax,word ptr [rcx+r8*2]
    sub eax,'0'
    cmp eax,9
    ja short pln_done
    imul r11,r11,10
    add r11,rax
    mov rax,000038D7EA4C68000h          ; clamp near 10^15 against overflow
    cmp r11,rax
    jbe short pln_next_digit
    mov r11,rax
pln_next_digit:
    inc r8d
    jmp short pln_digit_loop
pln_done:
    mov rax,r11
    test r9d,r9d
    jz short pln_ret
    neg rax
pln_ret:
    ret
pln_none:
    mov rax,7FFFFFFFFFFFFFFFh
    ret
ParseLeadingNumber ENDP

CompareLineNumeric PROC FRAME            ; args mirror CompareStringOrdinal
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rbx,r8
    mov esi,r9d
    call ParseLeadingNumber
    mov rdi,rax
    mov rcx,rbx
    mov edx,esi
    call ParseLeadingNumber
    mov ecx,2                            ; CSTR_EQUAL
    cmp rdi,rax
    je short numeric_verdict
    mov ecx,1                            ; CSTR_LESS_THAN
    jl short numeric_verdict
    mov ecx,3                            ; CSTR_GREATER_THAN
numeric_verdict:
    mov eax,ecx
    add rsp,32
    pop rdi
    pop rsi
    pop rbx
    ret
CompareLineNumeric ENDP

TransformSelectionCaseEx PROC FRAME      ; ECX = 0 title, 1 invert, 2 sentence
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,32
    .allocstack 32
    .endprolog
    mov ebx,ecx
    cmp g_read_only,FALSE
    jne case_ex_beep
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    mov esi,dword ptr [g_textrange+4]
    sub esi,dword ptr [g_textrange+0]
    jle case_ex_beep
    mov eax,esi
    mov r8,rax
    shl r8,2
    add r8,4
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz case_ex_memory
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    mov r9,rdi
    call SendEditorMessage
    mov esi,eax                          ; actual captured length
    xor ecx,ecx                          ; index
    cmp ebx,1
    je case_ex_invert
    mov r8d,1                            ; sentence: next letter goes up
    cmp ebx,2
    je case_ex_sentence
    xor r8d,r8d                          ; title: previous char was a letter

case_ex_title:
    cmp ecx,esi
    jae case_ex_apply
    movzx eax,word ptr [rdi+rcx*2]
    cmp ax,'A'
    jb short title_low_range
    cmp ax,'Z'
    jbe short title_is_letter
title_low_range:
    cmp ax,'a'
    jb short title_not_letter
    cmp ax,'z'
    ja short title_not_letter
title_is_letter:
    test r8d,r8d
    jnz short title_to_lower
    cmp ax,'a'
    jb short title_first_done
    sub ax,32
    jmp short title_first_done
title_to_lower:
    cmp ax,'a'
    jae short title_first_done
    add ax,32
title_first_done:
    mov word ptr [rdi+rcx*2],ax
    mov r8d,1
    jmp short title_next
title_not_letter:
    xor r8d,r8d
title_next:
    inc ecx
    jmp case_ex_title

case_ex_invert:
    cmp ecx,esi
    jae case_ex_apply
    movzx eax,word ptr [rdi+rcx*2]
    cmp ax,'A'
    jb short invert_next
    cmp ax,'Z'
    jbe short invert_up_to_low
    cmp ax,'a'
    jb short invert_next
    cmp ax,'z'
    ja short invert_next
    sub ax,32
    jmp short invert_store
invert_up_to_low:
    add ax,32
invert_store:
    mov word ptr [rdi+rcx*2],ax
invert_next:
    inc ecx
    jmp case_ex_invert

case_ex_sentence:
    cmp ecx,esi
    jae case_ex_apply
    movzx eax,word ptr [rdi+rcx*2]
    cmp ax,'A'
    jb short sentence_low_range
    cmp ax,'Z'
    jbe short sentence_is_letter
sentence_low_range:
    cmp ax,'a'
    jb short sentence_breaker
    cmp ax,'z'
    ja short sentence_breaker
sentence_is_letter:
    test r8d,r8d
    jz short sentence_to_lower
    cmp ax,'a'
    jb short sentence_store
    sub ax,32
    jmp short sentence_store
sentence_to_lower:
    cmp ax,'a'
    jae short sentence_store
    add ax,32
sentence_store:
    mov word ptr [rdi+rcx*2],ax
    xor r8d,r8d
    jmp short sentence_next
sentence_breaker:
    cmp ax,'.'
    je short sentence_mark
    cmp ax,'!'
    je short sentence_mark
    cmp ax,'?'
    je short sentence_mark
    cmp ax,10
    je short sentence_mark
    cmp ax,13
    jne short sentence_next
sentence_mark:
    mov r8d,1
sentence_next:
    inc ecx
    jmp case_ex_sentence

case_ex_apply:
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rdi
    call SendEditorMessage
    mov r8,rdi
    call FreeBuffer
    call StatusRefresh
    jmp short case_ex_done
case_ex_memory:
    call ReportMemoryError
    jmp short case_ex_done
case_ex_beep:
    mov ecx,30h
    call MessageBeep
case_ex_done:
    add rsp,32
    pop rdi
    pop rsi
    pop rbx
    ret
TransformSelectionCaseEx ENDP

InsertGuid PROC FRAME
    sub rsp,88
    .allocstack 88
    .endprolog
    cmp g_read_only,FALSE
    jne insert_guid_beep
    call Random64
    mov qword ptr [rsp+64],rax
    call Random64
    mov qword ptr [rsp+72],rax
    ; RFC 4122 version 4: 12 bits of version field, 14 bits of variant field.
    mov rax,qword ptr [rsp+64]
    mov r8d,eax                          ; %08X data1
    mov rdx,rax
    shr rdx,32
    movzx r9d,dx                         ; %04X data2
    shr rdx,16
    and edx,0FFFh
    or edx,4000h
    mov dword ptr [rsp+32],edx           ; %04X data3 with version
    mov rax,qword ptr [rsp+72]
    mov edx,eax
    and edx,3FFFh
    or edx,8000h
    mov dword ptr [rsp+40],edx           ; %04X clock-seq with variant
    mov rcx,qword ptr [rsp+72]
    shr rcx,16
    mov dword ptr [rsp+48],ecx           ; %08X node high
    mov rcx,qword ptr [rsp+72]
    shr rcx,48
    mov dword ptr [rsp+56],ecx           ; %04X node low
    lea rcx,g_tool_text
    lea rdx,sGuidFmt
    call wsprintfW
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_tool_text
    call SendEditorMessage
    call FocusEditor
    jmp short insert_guid_done
insert_guid_beep:
    mov ecx,30h
    call MessageBeep
insert_guid_done:
    add rsp,88
    ret
InsertGuid ENDP

InsertFilePathText PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_path,0
    je short insert_path_missing
    cmp g_read_only,FALSE
    jne short insert_path_beep
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_path
    call SendEditorMessage
    call FocusEditor
    jmp short insert_path_done
insert_path_missing:
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONINFORMATION
    call EditorMessageBox
    jmp short insert_path_done
insert_path_beep:
    mov ecx,30h
    call MessageBeep
insert_path_done:
    add rsp,40
    ret
InsertFilePathText ENDP

InsertUnixTimestamp PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_read_only,FALSE
    jne short insert_unix_beep
    lea rcx,[rsp+32]
    call GetSystemTimeAsFileTime
    mov rax,qword ptr [rsp+32]
    mov r8,019DB1DED53E8000h             ; FILETIME of 1970-01-01
    sub rax,r8
    jns short unix_epoch_ok
    xor eax,eax
unix_epoch_ok:
    mov rcx,10000000
    xor edx,edx
    div rcx                              ; RAX = seconds since the epoch
    lea rbx,g_tool_text
    add rbx,80
    mov word ptr [rbx],0
unix_digit_loop:
    xor edx,edx
    mov rcx,10
    div rcx
    add edx,'0'
    sub rbx,2
    mov word ptr [rbx],dx
    test rax,rax
    jnz short unix_digit_loop
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rbx
    call SendEditorMessage
    call FocusEditor
    jmp short insert_unix_done
insert_unix_beep:
    mov ecx,30h
    call MessageBeep
insert_unix_done:
    add rsp,48
    pop rbx
    ret
InsertUnixTimestamp ENDP

CondenseBlankLines PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_read_only,FALSE
    jne condense_beep
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov ebx,eax
    test eax,eax
    jz condense_done
    lea r8,[rax*4+8]                     ; CRLF expansion headroom
    call AllocateBuffer
    mov r12,rax
    test rax,rax
    jz condense_memory
    mov rcx,g_editor
    mov rdx,r12
    lea r8d,[rbx*2+1]
    call GetWindowTextW
    mov ebx,eax
    lea rax,[rbx*4+8]
    mov r8,rax
    call AllocateBuffer
    mov r13,rax
    test rax,rax
    jz condense_free_input
    mov rsi,r12                          ; read cursor
    mov rdi,r13                          ; write cursor
condense_scan:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz condense_finish
    cmp eax,13
    je short condense_break_run
    cmp eax,10
    je short condense_break_run
    mov word ptr [rdi],ax
    add rsi,2
    add rdi,2
    jmp short condense_scan

condense_break_run:
    ; Swallow one break, then any whitespace-only lines that follow it.
    ; Whitespace preceding real text belongs to that next line and is kept.
    xor ebx,ebx                          ; extra blank lines encountered
    add rsi,2
    cmp eax,13
    jne short condense_more_lines
    cmp word ptr [rsi],10
    jne short condense_more_lines
    add rsi,2
condense_more_lines:
    mov r10,rsi                          ; candidate rewind point
condense_ws_skip:
    movzx eax,word ptr [rsi]
    cmp ax,' '
    je short condense_ws_next
    cmp ax,9
    jne short condense_run_probe
condense_ws_next:
    add rsi,2
    jmp short condense_ws_skip
condense_run_probe:
    cmp ax,13
    je short condense_blank_line
    cmp ax,10
    je short condense_blank_line
    mov rsi,r10                          ; keep the next line's indentation
    jmp short condense_emit
condense_blank_line:
    inc ebx
    add rsi,2
    cmp ax,13
    jne short condense_more_lines
    cmp word ptr [rsi],10
    jne short condense_more_lines
    add rsi,2
    jmp short condense_more_lines
condense_emit:
    mov word ptr [rdi],13
    mov word ptr [rdi+2],10
    add rdi,4
    test ebx,ebx
    jz condense_scan
    mov word ptr [rdi],13
    mov word ptr [rdi+2],10
    add rdi,4
    jmp condense_scan

condense_finish:
    mov word ptr [rdi],0
    mov rcx,r13
    call ReplaceWholeDocumentText
    mov r8,r13
    call FreeBuffer
condense_free_input:
    mov r8,r12
    call FreeBuffer
    call StatusRefresh
    jmp short condense_done
condense_memory:
    call ReportMemoryError
    jmp short condense_done
condense_beep:
    mov ecx,30h
    call MessageBeep
condense_done:
    call FocusEditor
    add rsp,48
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
CondenseBlankLines ENDP

; -----------------------------------------------------------------------------
; Expansion wave 2: theme engine. A theme switch copies one ThemeTable row
; into the g_clr_* block, rebuilds the four shared brushes and lets the
; existing ApplyTheme machinery restyle every surface.
; -----------------------------------------------------------------------------

SelectTheme PROC FRAME                   ; ECX = theme index
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp ecx,THEME_COUNT-1
    jbe short select_theme_valid
    xor ecx,ecx
select_theme_valid:
    mov g_theme,ecx
    mov eax,ecx
    shl eax,6
    lea rbx,ThemeTable
    add rbx,rax
    mov eax,dword ptr [rbx+0]
    mov g_dark,eax
    mov eax,dword ptr [rbx+4]
    mov g_clr_bg,eax
    mov eax,dword ptr [rbx+8]
    mov g_clr_fg,eax
    mov eax,dword ptr [rbx+12]
    mov g_clr_gutter_text,eax
    mov eax,dword ptr [rbx+16]
    mov g_clr_tab_active,eax
    mov eax,dword ptr [rbx+20]
    mov g_clr_tab_inactive,eax
    mov eax,dword ptr [rbx+24]
    mov g_clr_accent,eax
    mov eax,dword ptr [rbx+28]
    mov g_clr_kw,eax
    mov eax,dword ptr [rbx+32]
    mov g_clr_str,eax
    mov eax,dword ptr [rbx+36]
    mov g_clr_cmt,eax
    mov eax,dword ptr [rbx+40]
    mov g_clr_num,eax
    mov eax,dword ptr [rbx+44]
    mov g_clr_tag,eax
    mov eax,dword ptr [rbx+48]
    mov g_clr_hl,eax

    ; Rebuild the four brushes every painter shares.
    mov rax,g_dark_brush
    test rax,rax
    jz short select_theme_bg
    mov rcx,rax
    call DeleteObject
select_theme_bg:
    mov ecx,g_clr_bg
    call CreateSolidBrush
    mov g_dark_brush,rax
    mov rax,g_tab_active_brush
    test rax,rax
    jz short select_theme_tab_active
    mov rcx,rax
    call DeleteObject
select_theme_tab_active:
    mov ecx,g_clr_tab_active
    call CreateSolidBrush
    mov g_tab_active_brush,rax
    mov rax,g_tab_inactive_brush
    test rax,rax
    jz short select_theme_tab_inactive
    mov rcx,rax
    call DeleteObject
select_theme_tab_inactive:
    mov ecx,g_clr_tab_inactive
    call CreateSolidBrush
    mov g_tab_inactive_brush,rax
    mov rax,g_tab_accent_brush
    test rax,rax
    jz short select_theme_accent
    mov rcx,rax
    call DeleteObject
select_theme_accent:
    mov ecx,g_clr_accent
    call CreateSolidBrush
    mov g_tab_accent_brush,rax

    mov rcx,g_theme_menu
    test rcx,rcx
    jz short select_theme_applied
    mov edx,ID_THEME_FIRST
    mov r8d,ID_THEME_LAST
    mov r9d,ID_THEME_FIRST
    add r9d,g_theme
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
select_theme_applied:
    call ApplyTheme
    call HighlightDocument
    mov rcx,g_gutter
    test rcx,rcx
    jz short select_theme_done
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
select_theme_done:
    add rsp,48
    pop rbx
    ret
SelectTheme ENDP

CopyCurrentLine PROC FRAME               ; ECX = 0 caret to copy, 1 caret stays
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov ebx,ecx
    call GetCurrentLineBounds            ; EAX start, EDX next, R8D content end
    mov esi,edx
    sub esi,eax                          ; caret shift for the lower copy
    cmp edx,r8d
    jne short copy_line_delta_ready
    mov esi,r8d
    sub esi,eax
    add esi,2                            ; the duplicate gains its own CRLF
copy_line_delta_ready:
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    call DuplicateCurrentLine
    mov eax,dword ptr [rsp+40]
    test ebx,ebx
    jnz short copy_line_seek
    add eax,esi
copy_line_seek:
    mov edx,EM_SETSEL
    mov r8d,eax
    mov r9d,eax
    call SendEditorMessage
    mov edx,EM_SCROLLCARET
    call SendEditorCommand
    call StatusRefresh
    add rsp,56
    pop rsi
    pop rbx
    ret
CopyCurrentLine ENDP

; -----------------------------------------------------------------------------
; Expansion wave 4: developer tools -- hashes and text encoders.
;
; Hashes read the selection, or the whole document when nothing is selected,
; encode it as UTF-8 and report the digest as lowercase hex on the clipboard.
; Encoders transform the current selection in place through EM_REPLACESEL.
; Every hash is a pure bitwise implementation with no lookup tables beyond the
; published round constants, so the binary stays free of external crypto code.
; -----------------------------------------------------------------------------

; RAX = heap UTF-8 bytes (caller frees), EDX = byte count. RAX=0 on failure.
Utf16ToUtf8Heap PROC FRAME               ; RCX = UTF-16, EDX = char count
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,72                           ; keep (8*pushes+alloc) % 16 == 8
    .allocstack 72
    .endprolog
    mov rsi,rcx                          ; source UTF-16
    mov edi,edx                          ; char count
    ; First pass measures the UTF-8 byte length.
    mov ecx,CP_UTF8
    xor edx,edx
    mov r8,rsi
    mov r9d,edi
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    call WideCharToMultiByte
    mov ebx,eax                          ; utf-8 byte count (0 for empty scope)
    lea r8d,[rbx+1]
    mov rcx,g_heap
    mov edx,HEAP_ZERO_MEMORY
    call HeapAlloc
    mov r12,rax
    test rax,rax
    jz utf8_done                         ; RAX already zero
    test ebx,ebx
    jz utf8_ok                           ; empty scope: zeroed 1-byte buffer
    mov ecx,CP_UTF8
    xor edx,edx
    mov r8,rsi
    mov r9d,edi
    mov qword ptr [rsp+32],r12
    mov qword ptr [rsp+40],rbx
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    call WideCharToMultiByte
utf8_ok:
    mov rax,r12
    mov edx,ebx
utf8_done:
    add rsp,72
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Utf16ToUtf8Heap ENDP

; RAX = heap UTF-8 bytes (caller frees), EDX = byte count of the current scope
; (the selection, or the whole document when nothing is selected). RAX=0 when
; the scope is empty or the allocation fails.
AcquireScopeUtf8 PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,64
    .allocstack 64
    .endprolog
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov ebx,dword ptr [rsp+40]           ; start
    mov esi,dword ptr [rsp+44]           ; end
    cmp ebx,esi
    jne short scope_have_range
    xor ebx,ebx
    mov rcx,g_editor
    call GetWindowTextLengthW
    mov esi,eax
scope_have_range:
    mov edi,esi
    sub edi,ebx                          ; scope char count
    jle scope_empty
    lea r8d,[rdi*2+2]
    call AllocateBuffer
    test rax,rax
    jz scope_empty
    mov qword ptr [rsp+56],rax
    mov dword ptr [g_textrange+0],ebx
    mov dword ptr [g_textrange+4],esi
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    ; EM_GETTEXTRANGE returns the chars actually copied; RichEdit reports a
    ; select-all cpMax one past the end, so trust the copy count, not the range.
    mov edi,eax
    mov rcx,qword ptr [rsp+56]
    mov edx,edi
    call Utf16ToUtf8Heap
    mov rsi,rax                          ; utf-8 result
    mov edi,edx
    mov r8,qword ptr [rsp+56]
    call FreeBuffer
    mov rax,rsi
    mov edx,edi
    jmp short scope_done
scope_empty:
    xor eax,eax
    xor edx,edx
scope_done:
    add rsp,64
    pop rdi
    pop rsi
    pop rbx
    ret
AcquireScopeUtf8 ENDP

; Write EDX lowercase hex characters for R8 bytes into the RCX WCHAR buffer,
; NUL terminating. RCX=dst, RDX=src bytes, R8D=byte count.
WriteHexLower PROC
    push rbx
    lea r11,sHexDigits
    xor r9d,r9d                          ; source index
    xor r10d,r10d                        ; dest index
hex_lower_loop:
    cmp r9d,r8d
    jae short hex_lower_done
    movzx eax,byte ptr [rdx+r9]
    mov ebx,eax
    shr ebx,4
    movzx ebx,byte ptr [r11+rbx]
    mov word ptr [rcx+r10*2],bx
    inc r10d
    and eax,0Fh
    movzx eax,byte ptr [r11+rax]
    mov word ptr [rcx+r10*2],ax
    inc r10d
    inc r9d
    jmp short hex_lower_loop
hex_lower_done:
    mov word ptr [rcx+r10*2],0
    pop rbx
    ret
WriteHexLower ENDP

; RAX = CRC-32 (IEEE 802.3) of R8D bytes at RCX; table-free reflected form.
Crc32Bytes PROC                          ; RCX = bytes, EDX = count
    mov r8d,edx
    mov eax,0FFFFFFFFh
    xor r9d,r9d
crc32_byte_loop:
    cmp r9d,r8d
    jae short crc32_done
    movzx r10d,byte ptr [rcx+r9]
    xor eax,r10d
    mov r11d,8
crc32_bit_loop:
    test eax,1
    jz short crc32_shift
    shr eax,1
    xor eax,0EDB88320h
    jmp short crc32_bit_next
crc32_shift:
    shr eax,1
crc32_bit_next:
    dec r11d
    jnz short crc32_bit_loop
    inc r9d
    jmp short crc32_byte_loop
crc32_done:
    not eax
    ret
Crc32Bytes ENDP

; MD5 digest of R8D bytes at RCX written as 16 bytes to RDX. Returns EAX=TRUE.
; The message is padded on a heap copy: 0x80, zero fill, then the 64-bit
; little-endian bit length.
Md5Compute PROC FRAME                    ; RCX = bytes, EDX = count, R8 = out16
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,96
    .allocstack 96
    .endprolog
    mov qword ptr [rsp+48],rcx           ; source bytes
    mov dword ptr [rsp+56],edx           ; byte count
    mov qword ptr [rsp+64],r8            ; output pointer
    ; padded length = ((count + 8) / 64 + 1) * 64
    mov eax,edx
    add eax,8
    shr eax,6
    inc eax
    shl eax,6
    mov dword ptr [rsp+60],eax           ; padded byte length
    mov r8d,eax
    mov rcx,g_heap
    mov edx,HEAP_ZERO_MEMORY
    call HeapAlloc
    mov r13,rax
    test rax,rax
    jz md5_fail
    ; copy source and append the 0x80 marker
    mov rdi,rax
    mov rsi,qword ptr [rsp+48]
    mov ecx,dword ptr [rsp+56]
    cld
    rep movsb
    mov byte ptr [rdi],80h
    ; 64-bit little-endian bit length at the end
    mov eax,dword ptr [rsp+56]
    xor edx,edx
    mov r10,rax
    shl r10,3                            ; bit length fits 35 bits for our sizes
    mov eax,dword ptr [rsp+60]
    lea rcx,[r13+rax-8]
    mov qword ptr [rcx],r10
    ; initial MD5 state
    mov dword ptr [rsp+32],067452301h    ; A
    mov dword ptr [rsp+36],0EFCDAB89h    ; B
    mov dword ptr [rsp+40],098BADCFEh    ; C
    mov dword ptr [rsp+44],010325476h    ; D
    xor r14d,r14d                        ; block offset
md5_block_loop:
    mov eax,dword ptr [rsp+60]
    cmp r14d,eax
    jae md5_finish
    lea r15,[r13+r14]                    ; current 64-byte block
    ; working copies a,b,c,d in r8d..r11d
    mov r8d,dword ptr [rsp+32]
    mov r9d,dword ptr [rsp+36]
    mov r10d,dword ptr [rsp+40]
    mov r11d,dword ptr [rsp+44]
    xor ebx,ebx                          ; round index 0..63
md5_round_loop:
    ; F and message index g depend on the round quarter
    cmp ebx,16
    jae short md5_q2
    ; F = (b & c) | (~b & d)
    mov eax,r9d
    and eax,r10d
    mov ecx,r9d
    not ecx
    and ecx,r11d
    or eax,ecx
    mov esi,ebx                          ; g = i
    jmp short md5_have_f
md5_q2:
    cmp ebx,32
    jae short md5_q3
    ; F = (d & b) | (~d & c)
    mov eax,r11d
    and eax,r9d
    mov ecx,r11d
    not ecx
    and ecx,r10d
    or eax,ecx
    lea esi,[rbx*4+rbx]                  ; g = (5i + 1) & 15
    inc esi
    and esi,15
    jmp short md5_have_f
md5_q3:
    cmp ebx,48
    jae short md5_q4
    ; F = b ^ c ^ d
    mov eax,r9d
    xor eax,r10d
    xor eax,r11d
    lea esi,[rbx*2+rbx]                  ; g = (3i + 5) & 15
    add esi,5
    and esi,15
    jmp short md5_have_f
md5_q4:
    ; F = c ^ (b | ~d)
    mov eax,r11d
    not eax
    or eax,r9d
    xor eax,r10d
    lea esi,[rbx*8]                      ; g = (7i) & 15
    sub esi,ebx
    and esi,15
md5_have_f:
    ; F += a + K[i] + M[g]
    add eax,r8d
    lea rcx,Md5KTable
    add eax,dword ptr [rcx+rbx*4]
    mov ecx,dword ptr [r15+rsi*4]
    add eax,ecx
    ; a=d; d=c; c=b
    mov r8d,r11d
    mov r11d,r10d
    mov r10d,r9d
    ; b = b + rol(F, s[i])
    lea rcx,Md5ShiftTable
    movzx ecx,byte ptr [rcx+rbx]
    rol eax,cl
    add eax,r9d
    mov r9d,eax
    inc ebx
    cmp ebx,64
    jb md5_round_loop
    ; fold the block result back into the running state
    mov eax,dword ptr [rsp+32]
    add eax,r8d
    mov dword ptr [rsp+32],eax
    mov eax,dword ptr [rsp+36]
    add eax,r9d
    mov dword ptr [rsp+36],eax
    mov eax,dword ptr [rsp+40]
    add eax,r10d
    mov dword ptr [rsp+40],eax
    mov eax,dword ptr [rsp+44]
    add eax,r11d
    mov dword ptr [rsp+44],eax
    add r14d,64
    jmp md5_block_loop
md5_finish:
    ; digest = A,B,C,D each little-endian (native store already LE)
    mov rdi,qword ptr [rsp+64]
    mov eax,dword ptr [rsp+32]
    mov dword ptr [rdi+0],eax
    mov eax,dword ptr [rsp+36]
    mov dword ptr [rdi+4],eax
    mov eax,dword ptr [rsp+40]
    mov dword ptr [rdi+8],eax
    mov eax,dword ptr [rsp+44]
    mov dword ptr [rdi+12],eax
    mov r8,r13
    call FreeBuffer
    mov eax,TRUE
    jmp short md5_done
md5_fail:
    xor eax,eax
md5_done:
    add rsp,96
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Md5Compute ENDP

; SHA-256 digest of R8D bytes at RCX written as 32 big-endian bytes to RDX.
; Padding uses a big-endian 64-bit length; the schedule and rounds follow
; FIPS 180-4 with in-register rotations.
Sha256Compute PROC FRAME                 ; RCX = bytes, EDX = count, R8 = out32
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,432
    .allocstack 432
    .endprolog
    ; Stack layout above the 32-byte shadow area:
    ;   [rsp+64  .. +319] W[0..63]
    ;   [rsp+320 .. +351] H0..H7
    ;   [rsp+352 .. +383] a..h
    ;   [rsp+400] source, [rsp+408] out, [rsp+416] padded len, [rsp+424] block
    mov qword ptr [rsp+400],rcx
    mov qword ptr [rsp+408],r8
    ; padded length = ((count + 8) / 64 + 1) * 64
    mov eax,edx
    add eax,8
    shr eax,6
    inc eax
    shl eax,6
    mov dword ptr [rsp+416],eax
    mov dword ptr [rsp+420],edx          ; original byte count
    mov r8d,eax
    mov rcx,g_heap
    mov edx,HEAP_ZERO_MEMORY
    call HeapAlloc
    mov r13,rax
    test rax,rax
    jz sha_fail
    mov rdi,rax
    mov rsi,qword ptr [rsp+400]
    mov ecx,dword ptr [rsp+420]
    cld
    rep movsb
    mov byte ptr [rdi],80h
    ; big-endian 64-bit bit length in the final eight bytes
    mov eax,dword ptr [rsp+420]
    mov r10,rax
    shl r10,3
    bswap r10
    mov eax,dword ptr [rsp+416]
    lea rcx,[r13+rax-8]
    mov qword ptr [rcx],r10
    ; H = initial constants
    lea rsi,Sha256HInit
    lea rdi,[rsp+320]
    mov ecx,8
    rep movsd
    xor r14d,r14d                        ; block offset
sha_block_loop:
    mov eax,dword ptr [rsp+416]
    cmp r14d,eax
    jae sha_finish
    lea r15,[r13+r14]                    ; current block
    ; W[0..15] = big-endian dwords of the block
    xor ebx,ebx
sha_load_loop:
    mov eax,dword ptr [r15+rbx*4]
    bswap eax
    mov dword ptr [rsp+64+rbx*4],eax
    inc ebx
    cmp ebx,16
    jb sha_load_loop
    ; W[16..63] from the message schedule
    mov ebx,16
sha_sched_loop:
    ; s0 = ror(W[t-15],7) ^ ror(W[t-15],18) ^ (W[t-15] >> 3)
    mov eax,dword ptr [rsp+64+rbx*4-60]
    mov ecx,eax
    ror ecx,7
    mov edx,eax
    ror edx,18
    xor ecx,edx
    shr eax,3
    xor ecx,eax
    mov r8d,ecx                          ; s0
    ; s1 = ror(W[t-2],17) ^ ror(W[t-2],19) ^ (W[t-2] >> 10)
    mov eax,dword ptr [rsp+64+rbx*4-8]
    mov ecx,eax
    ror ecx,17
    mov edx,eax
    ror edx,19
    xor ecx,edx
    shr eax,10
    xor ecx,eax                          ; s1
    add ecx,r8d
    add ecx,dword ptr [rsp+64+rbx*4-64]  ; + W[t-16]
    add ecx,dword ptr [rsp+64+rbx*4-28]  ; + W[t-7]
    mov dword ptr [rsp+64+rbx*4],ecx
    inc ebx
    cmp ebx,64
    jb sha_sched_loop
    ; a..h = H0..H7
    lea rsi,[rsp+320]
    lea rdi,[rsp+352]
    mov ecx,8
    rep movsd
    xor ebx,ebx                          ; round index
sha_round_loop:
    ; S1 = ror(e,6) ^ ror(e,11) ^ ror(e,25)
    mov eax,dword ptr [rsp+352+16]       ; e
    mov ecx,eax
    ror ecx,6
    mov edx,eax
    ror edx,11
    xor ecx,edx
    mov edx,eax
    ror edx,25
    xor ecx,edx
    mov r8d,ecx                          ; S1
    ; ch = (e & f) ^ (~e & g)
    mov eax,dword ptr [rsp+352+16]       ; e
    mov ecx,dword ptr [rsp+352+20]       ; f
    and ecx,eax
    mov edx,eax
    not edx
    mov esi,dword ptr [rsp+352+24]       ; g
    and edx,esi
    xor ecx,edx                          ; ch
    ; T1 = h + S1 + ch + K[t] + W[t]
    mov eax,dword ptr [rsp+352+28]       ; h
    add eax,r8d
    add eax,ecx
    lea rdx,Sha256KTable
    add eax,dword ptr [rdx+rbx*4]
    add eax,dword ptr [rsp+64+rbx*4]
    mov r9d,eax                          ; T1
    ; S0 = ror(a,2) ^ ror(a,13) ^ ror(a,22)
    mov eax,dword ptr [rsp+352+0]        ; a
    mov ecx,eax
    ror ecx,2
    mov edx,eax
    ror edx,13
    xor ecx,edx
    mov edx,eax
    ror edx,22
    xor ecx,edx
    mov r8d,ecx                          ; S0
    ; maj = (a & b) ^ (a & c) ^ (b & c)
    mov eax,dword ptr [rsp+352+0]        ; a
    mov ecx,dword ptr [rsp+352+4]        ; b
    mov edx,dword ptr [rsp+352+8]        ; c
    mov esi,eax
    and esi,ecx
    mov edi,eax
    and edi,edx
    xor esi,edi
    and ecx,edx
    xor esi,ecx                          ; maj
    add r8d,esi                          ; T2 = S0 + maj
    ; h=g; g=f; f=e; e=d+T1; d=c; c=b; b=a; a=T1+T2
    mov eax,dword ptr [rsp+352+24]       ; g
    mov dword ptr [rsp+352+28],eax       ; h = g
    mov eax,dword ptr [rsp+352+20]       ; f
    mov dword ptr [rsp+352+24],eax       ; g = f
    mov eax,dword ptr [rsp+352+16]       ; e
    mov dword ptr [rsp+352+20],eax       ; f = e
    mov eax,dword ptr [rsp+352+12]       ; d
    add eax,r9d
    mov dword ptr [rsp+352+16],eax       ; e = d + T1
    mov eax,dword ptr [rsp+352+8]        ; c
    mov dword ptr [rsp+352+12],eax       ; d = c
    mov eax,dword ptr [rsp+352+4]        ; b
    mov dword ptr [rsp+352+8],eax        ; c = b
    mov eax,dword ptr [rsp+352+0]        ; a
    mov dword ptr [rsp+352+4],eax        ; b = a
    mov eax,r9d
    add eax,r8d
    mov dword ptr [rsp+352+0],eax        ; a = T1 + T2
    inc ebx
    cmp ebx,64
    jb sha_round_loop
    ; H[i] += working[i]
    xor ebx,ebx
sha_fold_loop:
    mov eax,dword ptr [rsp+320+rbx*4]
    add eax,dword ptr [rsp+352+rbx*4]
    mov dword ptr [rsp+320+rbx*4],eax
    inc ebx
    cmp ebx,8
    jb sha_fold_loop
    add r14d,64
    jmp sha_block_loop
sha_finish:
    ; write H0..H7 big-endian
    mov rdi,qword ptr [rsp+408]
    xor ebx,ebx
sha_store_loop:
    mov eax,dword ptr [rsp+320+rbx*4]
    bswap eax
    mov dword ptr [rdi+rbx*4],eax
    inc ebx
    cmp ebx,8
    jb sha_store_loop
    mov r8,r13
    call FreeBuffer
    mov eax,TRUE
    jmp short sha_done
sha_fail:
    xor eax,eax
sha_done:
    add rsp,432
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Sha256Compute ENDP

; Shared tail for the three hash commands: copy the hex to the clipboard and
; report it. RCX = title string.
PresentHash PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rbx,rcx
    lea rcx,g_hash_text
    call CopyWideTextToClipboard
    mov rcx,g_main
    lea rdx,g_hash_text
    mov r8,rbx
    mov r9d,MB_OK or MB_ICONINFORMATION
    call MessageBoxW
    add rsp,32
    pop rbx
    ret
PresentHash ENDP

HashSelection PROC FRAME                 ; ECX = 0 SHA-256, 1 MD5, 2 CRC-32
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,40
    .allocstack 40
    .endprolog
    mov ebx,ecx
    call AcquireScopeUtf8
    test rax,rax
    jz hash_empty
    mov rsi,rax                          ; utf-8 bytes
    mov dword ptr [rsp+32],edx           ; byte count
    cmp ebx,2
    je hash_do_crc32
    cmp ebx,1
    je hash_do_md5
    ; SHA-256
    mov rcx,rsi
    mov edx,dword ptr [rsp+32]
    lea r8,g_hash_digest
    call Sha256Compute
    lea rcx,g_hash_text
    lea rdx,g_hash_digest
    mov r8d,32
    call WriteHexLower
    lea rcx,sHashTitleSha256
    jmp short hash_present
hash_do_md5:
    mov rcx,rsi
    mov edx,dword ptr [rsp+32]
    lea r8,g_hash_digest
    call Md5Compute
    lea rcx,g_hash_text
    lea rdx,g_hash_digest
    mov r8d,16
    call WriteHexLower
    lea rcx,sHashTitleMd5
    jmp short hash_present
hash_do_crc32:
    mov rcx,rsi
    mov edx,dword ptr [rsp+32]
    call Crc32Bytes
    mov dword ptr [g_hash_digest+0],eax
    bswap eax                            ; CRC hex is conventionally MSB first
    mov dword ptr [g_hash_digest+0],eax
    lea rcx,g_hash_text
    lea rdx,g_hash_digest
    mov r8d,4
    call WriteHexLower
    lea rcx,sHashTitleCrc32
hash_present:
    call PresentHash
    mov r8,rsi
    call FreeBuffer
    jmp short hash_done
hash_empty:
    lea rdx,sHashEmpty
    mov r9d,MB_OK or MB_ICONWARNING
    call EditorMessageBox
hash_done:
    add rsp,40
    pop rsi
    pop rbx
    ret
HashSelection ENDP

; RAX = heap UTF-16 selection text (caller frees), EDX = char count. RAX=0
; when the selection is empty (the caller reports it).
GetSelectionUtf16 PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,56
    .allocstack 56
    .endprolog
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendEditorMessage
    mov ebx,dword ptr [rsp+40]
    mov esi,dword ptr [rsp+44]
    sub esi,ebx
    jle sel16_empty
    lea r8d,[rsi*2+2]
    call AllocateBuffer
    test rax,rax
    jz sel16_empty
    mov qword ptr [rsp+48],rax
    mov dword ptr [g_textrange+0],ebx
    mov eax,ebx
    add eax,esi
    mov dword ptr [g_textrange+4],eax
    mov rax,qword ptr [rsp+48]
    mov qword ptr [g_textrange+8],rax
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendEditorMessage
    ; Use the count RichEdit actually copied; a select-all cpMax reads one past
    ; the end, and converting that phantom NUL would corrupt encoder output.
    mov edx,eax
    mov rax,qword ptr [rsp+48]
    jmp short sel16_done
sel16_empty:
    xor eax,eax
    xor edx,edx
sel16_done:
    add rsp,56
    pop rsi
    pop rbx
    ret
GetSelectionUtf16 ENDP

; Replace the current selection with a NUL-terminated UTF-8 byte string by
; widening it back to UTF-16 first. RCX = utf-8 bytes, EDX = byte count.
ReplaceSelWithUtf8 PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,64
    .allocstack 64
    .endprolog
    mov rsi,rcx
    mov edi,edx
    mov ecx,CP_UTF8
    xor edx,edx
    mov r8,rsi
    mov r9d,edi
    xor eax,eax
    mov qword ptr [rsp+32],rax
    mov qword ptr [rsp+40],rax
    call MultiByteToWideChar
    mov ebx,eax
    lea r8d,[rbx*2+2]
    mov rcx,g_heap
    mov edx,HEAP_ZERO_MEMORY
    call HeapAlloc
    test rax,rax
    jz replace_utf8_done
    mov qword ptr [rsp+56],rax
    test ebx,ebx
    jz replace_utf8_apply
    mov ecx,CP_UTF8
    xor edx,edx
    mov r8,rsi
    mov r9d,edi
    mov r10,qword ptr [rsp+56]
    mov qword ptr [rsp+32],r10
    mov qword ptr [rsp+40],rbx
    call MultiByteToWideChar
replace_utf8_apply:
    mov rcx,qword ptr [rsp+56]
    mov word ptr [rcx+rbx*2],0
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,qword ptr [rsp+56]
    call SendEditorMessage
    mov r8,qword ptr [rsp+56]
    call FreeBuffer
replace_utf8_done:
    add rsp,64
    pop rdi
    pop rsi
    pop rbx
    ret
ReplaceSelWithUtf8 ENDP

; Base64-encode the selection (UTF-8 bytes) and replace it with the result.
Base64Encode PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    sub rsp,56                           ; keep (8*pushes+alloc) % 16 == 8
    .allocstack 56
    .endprolog
    call GetSelectionUtf16
    test rax,rax
    jz b64_enc_none
    mov qword ptr [rsp+32],rax           ; utf-16 selection
    mov rcx,rax
    call Utf16ToUtf8Heap
    mov rsi,rax                          ; utf-8 bytes
    mov r12d,edx                         ; byte count
    mov r8,qword ptr [rsp+32]
    call FreeBuffer
    test rsi,rsi
    jz b64_enc_none
    ; output WCHARs = ((n + 2) / 3) * 4
    mov eax,r12d
    add eax,2
    xor edx,edx
    mov ecx,3
    div ecx
    shl eax,2
    mov r13d,eax                         ; output char count
    lea r8d,[rax*2+2]
    call AllocateBuffer
    mov rdi,rax                          ; output WCHAR buffer
    test rax,rax
    jz b64_enc_free_src
    xor ebx,ebx                          ; input index
    xor r14d,r14d                        ; output index
b64_enc_loop:
    cmp ebx,r12d
    jae b64_enc_pad
    ; gather up to three bytes into a 24-bit group
    movzx eax,byte ptr [rsi+rbx]
    shl eax,16
    mov r8d,1                            ; bytes consumed marker (1,2,3)
    lea ecx,[rbx+1]
    cmp ecx,r12d
    jae short b64_enc_have_group
    movzx edx,byte ptr [rsi+rcx]
    shl edx,8
    or eax,edx
    mov r8d,2
    lea ecx,[rbx+2]
    cmp ecx,r12d
    jae short b64_enc_have_group
    movzx edx,byte ptr [rsi+rcx]
    or eax,edx
    mov r8d,3
b64_enc_have_group:
    ; four 6-bit indices, high group first
    mov r9d,eax
    shr r9d,18
    and r9d,3Fh
    lea r10,Base64Alphabet
    movzx r9d,byte ptr [r10+r9]
    mov word ptr [rdi+r14*2],r9w
    inc r14d
    mov r9d,eax
    shr r9d,12
    and r9d,3Fh
    movzx r9d,byte ptr [r10+r9]
    mov word ptr [rdi+r14*2],r9w
    inc r14d
    ; third character or '=' pad
    cmp r8d,2
    jb short b64_enc_pad2
    mov r9d,eax
    shr r9d,6
    and r9d,3Fh
    movzx r9d,byte ptr [r10+r9]
    mov word ptr [rdi+r14*2],r9w
    inc r14d
    cmp r8d,3
    jb short b64_enc_pad1
    mov r9d,eax
    and r9d,3Fh
    movzx r9d,byte ptr [r10+r9]
    mov word ptr [rdi+r14*2],r9w
    inc r14d
    add ebx,3
    jmp b64_enc_loop
b64_enc_pad2:
    mov word ptr [rdi+r14*2],'='
    inc r14d
b64_enc_pad1:
    mov word ptr [rdi+r14*2],'='
    inc r14d
    add ebx,3
    jmp b64_enc_loop
b64_enc_pad:
    mov word ptr [rdi+r14*2],0
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rdi
    call SendEditorMessage
    mov r8,rdi
    call FreeBuffer
b64_enc_free_src:
    mov r8,rsi
    call FreeBuffer
    jmp short b64_enc_done
b64_enc_none:
    call ReportNoSelection
b64_enc_done:
    add rsp,56
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Base64Encode ENDP

; EAX = 6-bit value for a Base64 character in ECX, or -1 to skip, -2 for pad.
Base64Value PROC
    cmp ecx,'A'
    jb short b64v_digit
    cmp ecx,'Z'
    ja short b64v_lower
    lea eax,[rcx-'A']
    ret
b64v_lower:
    cmp ecx,'a'
    jb short b64v_digit
    cmp ecx,'z'
    ja short b64v_digit
    lea eax,[rcx-'a'+26]
    ret
b64v_digit:
    cmp ecx,'0'
    jb short b64v_symbol
    cmp ecx,'9'
    ja short b64v_symbol
    lea eax,[rcx-'0'+52]
    ret
b64v_symbol:
    cmp ecx,'+'
    jne short b64v_slash
    mov eax,62
    ret
b64v_slash:
    cmp ecx,'/'
    jne short b64v_pad
    mov eax,63
    ret
b64v_pad:
    cmp ecx,'='
    jne short b64v_skip
    mov eax,-2
    ret
b64v_skip:
    mov eax,-1
    ret
Base64Value ENDP

; Base64-decode the selection and replace it with the decoded UTF-8 text.
Base64Decode PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    push r15
    .pushreg r15
    sub rsp,48
    .allocstack 48
    .endprolog
    call GetSelectionUtf16
    test rax,rax
    jz b64_dec_none
    mov rsi,rax                          ; utf-16 selection
    mov r12d,edx                         ; char count
    ; worst case output bytes = chars (3 per 4 chars, plus slack)
    lea r8d,[r12+4]
    mov rcx,g_heap
    mov edx,HEAP_ZERO_MEMORY
    call HeapAlloc
    mov rdi,rax                          ; output byte buffer
    test rax,rax
    jz b64_dec_free_src
    xor ebx,ebx                          ; input index
    xor r13d,r13d                        ; output byte index
    xor r14d,r14d                        ; 24-bit accumulator
    xor r15d,r15d                        ; 6-bit groups gathered (0..3)
b64_dec_loop:
    cmp ebx,r12d
    jae short b64_dec_finish
    movzx ecx,word ptr [rsi+rbx*2]
    inc ebx
    call Base64Value
    cmp eax,-2
    je short b64_dec_finish              ; padding ends the stream
    cmp eax,-1
    je short b64_dec_loop                ; skip whitespace / stray chars
    shl r14d,6
    or r14d,eax
    inc r15d
    cmp r15d,4
    jb short b64_dec_loop
    ; emit three bytes from the full quad
    mov eax,r14d
    shr eax,16
    mov byte ptr [rdi+r13],al
    inc r13d
    mov eax,r14d
    shr eax,8
    mov byte ptr [rdi+r13],al
    inc r13d
    mov byte ptr [rdi+r13],r14b
    inc r13d
    xor r14d,r14d
    xor r15d,r15d
    jmp short b64_dec_loop
b64_dec_finish:
    ; flush a trailing partial group (2 or 3 sextets)
    cmp r15d,2
    jb short b64_dec_emit
    cmp r15d,2
    jne short b64_dec_three
    mov eax,r14d
    shr eax,4
    mov byte ptr [rdi+r13],al
    inc r13d
    jmp short b64_dec_emit
b64_dec_three:
    mov eax,r14d
    shr eax,10
    mov byte ptr [rdi+r13],al
    inc r13d
    mov eax,r14d
    shr eax,2
    mov byte ptr [rdi+r13],al
    inc r13d
b64_dec_emit:
    mov byte ptr [rdi+r13],0
    mov rcx,rdi
    mov edx,r13d
    call ReplaceSelWithUtf8
    mov r8,rdi
    call FreeBuffer
b64_dec_free_src:
    mov r8,rsi
    call FreeBuffer
    jmp short b64_dec_done
b64_dec_none:
    call ReportNoSelection
b64_dec_done:
    add rsp,48
    pop r15
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
Base64Decode ENDP

; URL percent-encode the selection (UTF-8), keeping RFC 3986 unreserved bytes.
UrlEncode PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    push r14
    .pushreg r14
    sub rsp,56                           ; keep (8*pushes+alloc) % 16 == 8
    .allocstack 56
    .endprolog
    call GetSelectionUtf16
    test rax,rax
    jz url_enc_none
    mov qword ptr [rsp+32],rax
    mov rcx,rax
    call Utf16ToUtf8Heap
    mov rsi,rax
    mov r12d,edx
    mov r8,qword ptr [rsp+32]
    call FreeBuffer
    test rsi,rsi
    jz url_enc_none
    ; worst case three WCHARs per byte
    lea eax,[r12+r12*2]
    lea r8d,[rax*2+2]
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz url_enc_free_src
    xor ebx,ebx
    xor r14d,r14d                         ; output index
url_enc_loop:
    cmp ebx,r12d
    jae url_enc_apply
    movzx eax,byte ptr [rsi+rbx]
    ; unreserved: A-Z a-z 0-9 - _ . ~
    cmp eax,'A'
    jb short url_enc_check_digit
    cmp eax,'Z'
    jbe short url_enc_literal
    cmp eax,'a'
    jb short url_enc_check_symbol
    cmp eax,'z'
    jbe short url_enc_literal
    jmp short url_enc_percent
url_enc_check_digit:
    cmp eax,'0'
    jb short url_enc_check_dash
    cmp eax,'9'
    jbe short url_enc_literal
    jmp short url_enc_percent
url_enc_check_dash:
    cmp eax,'-'
    je short url_enc_literal
    cmp eax,'.'
    je short url_enc_literal
    jmp short url_enc_percent
url_enc_check_symbol:
    cmp eax,'_'
    je short url_enc_literal
    cmp eax,'~'
    je short url_enc_literal
url_enc_percent:
    mov word ptr [rdi+r14*2],'%'
    inc r14d
    mov r8d,eax
    shr r8d,4
    lea r9,sHexDigitsUpper
    movzx r8d,byte ptr [r9+r8]
    mov word ptr [rdi+r14*2],r8w
    inc r14d
    mov r8d,eax
    and r8d,0Fh
    movzx r8d,byte ptr [r9+r8]
    mov word ptr [rdi+r14*2],r8w
    inc r14d
    inc ebx
    jmp url_enc_loop
url_enc_literal:
    mov word ptr [rdi+r14*2],ax
    inc r14d
    inc ebx
    jmp url_enc_loop
url_enc_apply:
    mov word ptr [rdi+r14*2],0
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rdi
    call SendEditorMessage
    mov r8,rdi
    call FreeBuffer
url_enc_free_src:
    mov r8,rsi
    call FreeBuffer
    jmp short url_enc_done
url_enc_none:
    call ReportNoSelection
url_enc_done:
    add rsp,56
    pop r14
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
UrlEncode ENDP

; EAX = hex value of the WCHAR in ECX, or -1 when it is not a hex digit.
HexValue PROC
    cmp ecx,'0'
    jb short hexv_bad
    cmp ecx,'9'
    ja short hexv_upper
    lea eax,[rcx-'0']
    ret
hexv_upper:
    cmp ecx,'A'
    jb short hexv_bad
    cmp ecx,'F'
    ja short hexv_lower
    lea eax,[rcx-'A'+10]
    ret
hexv_lower:
    cmp ecx,'a'
    jb short hexv_bad
    cmp ecx,'f'
    ja short hexv_bad
    lea eax,[rcx-'a'+10]
    ret
hexv_bad:
    mov eax,-1
    ret
HexValue ENDP

; URL percent-decode the selection back into UTF-8 text.
UrlDecode PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,48
    .allocstack 48
    .endprolog
    call GetSelectionUtf16
    test rax,rax
    jz url_dec_none
    mov rsi,rax
    mov r12d,edx
    lea r8d,[r12+2]
    mov rcx,g_heap
    mov edx,HEAP_ZERO_MEMORY
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz url_dec_free_src
    xor ebx,ebx
    xor r13d,r13d
url_dec_loop:
    cmp ebx,r12d
    jae url_dec_apply
    movzx ecx,word ptr [rsi+rbx*2]
    cmp ecx,'%'
    jne short url_dec_plus
    ; need two hex digits after the percent
    lea eax,[rbx+2]
    cmp eax,r12d
    jae url_dec_literal
    movzx ecx,word ptr [rsi+rbx*2+2]
    call HexValue
    cmp eax,-1
    je url_dec_literal
    mov r8d,eax
    movzx ecx,word ptr [rsi+rbx*2+4]
    call HexValue
    cmp eax,-1
    je url_dec_literal
    shl r8d,4
    or r8d,eax
    mov byte ptr [rdi+r13],r8b
    inc r13d
    add ebx,3
    jmp short url_dec_loop
url_dec_plus:
    cmp ecx,'+'
    jne short url_dec_store_char
    mov ecx,' '
url_dec_store_char:
    ; a plain char below 0x80 is stored directly; wider chars go through UTF-8
    cmp ecx,80h
    jae short url_dec_wide
    mov byte ptr [rdi+r13],cl
    inc r13d
    inc ebx
    jmp short url_dec_loop
url_dec_wide:
    ; encode this single UTF-16 unit as UTF-8 (BMP, up to three bytes)
    cmp ecx,800h
    jae short url_dec_wide3
    mov eax,ecx
    shr eax,6
    or eax,0C0h
    mov byte ptr [rdi+r13],al
    inc r13d
    mov eax,ecx
    and eax,3Fh
    or eax,80h
    mov byte ptr [rdi+r13],al
    inc r13d
    inc ebx
    jmp url_dec_loop
url_dec_wide3:
    mov eax,ecx
    shr eax,12
    or eax,0E0h
    mov byte ptr [rdi+r13],al
    inc r13d
    mov eax,ecx
    shr eax,6
    and eax,3Fh
    or eax,80h
    mov byte ptr [rdi+r13],al
    inc r13d
    mov eax,ecx
    and eax,3Fh
    or eax,80h
    mov byte ptr [rdi+r13],al
    inc r13d
    inc ebx
    jmp url_dec_loop
url_dec_literal:
    mov byte ptr [rdi+r13],'%'
    inc r13d
    inc ebx
    jmp url_dec_loop
url_dec_apply:
    mov byte ptr [rdi+r13],0
    mov rcx,rdi
    mov edx,r13d
    call ReplaceSelWithUtf8
    mov r8,rdi
    call FreeBuffer
url_dec_free_src:
    mov r8,rsi
    call FreeBuffer
    jmp short url_dec_done
url_dec_none:
    call ReportNoSelection
url_dec_done:
    add rsp,48
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
UrlDecode ENDP

; HTML-entity-encode the selection in place: & < > " ' become named or numeric
; entities. Operates directly on UTF-16 so no byte conversion is needed.
HtmlEncode PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    push r13
    .pushreg r13
    sub rsp,48
    .allocstack 48
    .endprolog
    call GetSelectionUtf16
    test rax,rax
    jz html_enc_none
    mov rsi,rax
    mov r12d,edx
    ; each source char can expand to at most six entities characters
    imul eax,r12d,6
    lea r8d,[rax*2+2]
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz html_enc_free_src
    xor ebx,ebx
    xor r13d,r13d
html_enc_loop:
    cmp ebx,r12d
    jae short html_enc_apply
    movzx ecx,word ptr [rsi+rbx*2]
    cmp ecx,'&'
    je short html_enc_amp
    cmp ecx,'<'
    je short html_enc_lt
    cmp ecx,'>'
    je short html_enc_gt
    cmp ecx,'"'
    je short html_enc_quot
    cmp ecx,027h
    je short html_enc_apos
    mov word ptr [rdi+r13*2],cx
    inc r13d
    inc ebx
    jmp short html_enc_loop
html_enc_amp:
    lea rax,sEntAmp
    jmp short html_enc_copy
html_enc_lt:
    lea rax,sEntLt
    jmp short html_enc_copy
html_enc_gt:
    lea rax,sEntGt
    jmp short html_enc_copy
html_enc_quot:
    lea rax,sEntQuot
    jmp short html_enc_copy
html_enc_apos:
    lea rax,sEntApos
html_enc_copy:
    ; append the NUL-terminated entity at RAX
    xor r8d,r8d
html_enc_copy_loop:
    movzx ecx,word ptr [rax+r8*2]
    test ecx,ecx
    jz short html_enc_copy_done
    mov word ptr [rdi+r13*2],cx
    inc r13d
    inc r8d
    jmp short html_enc_copy_loop
html_enc_copy_done:
    inc ebx
    jmp short html_enc_loop
html_enc_apply:
    mov word ptr [rdi+r13*2],0
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rdi
    call SendEditorMessage
    mov r8,rdi
    call FreeBuffer
html_enc_free_src:
    mov r8,rsi
    call FreeBuffer
    jmp short html_enc_done
html_enc_none:
    call ReportNoSelection
html_enc_done:
    add rsp,48
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
HtmlEncode ENDP

ReportNoSelection PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    lea rdx,sEncodeNoSelection
    mov r9d,MB_OK or MB_ICONINFORMATION
    call EditorMessageBox
    add rsp,40
    ret
ReportNoSelection ENDP

; -----------------------------------------------------------------------------
; Expansion wave 5: file conveniences -- rename, recycle, RTF export, a second
; window, auto-save and the backup toggle. Reversible actions run immediately;
; the recycle bin move asks first because it removes the file from disk.
; -----------------------------------------------------------------------------

RenameCurrentFile PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_path,0
    je rename_need_file
    lea rcx,g_dialog_path
    lea rdx,g_path
    call lstrcpyW
    mov ecx,TRUE
    call SelectPath                      ; save-style dialog picks the new name
    test eax,eax
    jz rename_done
    lea rcx,g_path
    lea rdx,g_dialog_path
    call MoveFileExW                     ; wParam flags default to 0 = no replace
    test eax,eax
    jz rename_failed
    lea rcx,g_path
    lea rdx,g_dialog_path
    call lstrcpyW
    call DetectLanguageFromPath
    lea rcx,g_path
    call MruAdd
    call UpdateTitle
    call SyncActiveMetadata
    call UpdateTabLabel
    jmp rename_done
rename_failed:
    lea rdx,sRenameFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
    jmp rename_done
rename_need_file:
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONINFORMATION
    call EditorMessageBox
rename_done:
    add rsp,40
    ret
RenameCurrentFile ENDP

RecycleCurrentFile PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    cmp word ptr g_path,0
    je recycle_need_file
    lea rdx,sRecyclePrompt
    mov r9d,MB_YESNO or MB_ICONWARNING
    call EditorMessageBox
    cmp eax,IDYES
    jne recycle_done
    ; pFrom must be double-NUL terminated; copy the path then add a second NUL.
    lea rcx,g_recycle_path
    lea rdx,g_path
    call lstrcpyW
    lea rcx,g_recycle_path
    call lstrlenW
    lea rcx,g_recycle_path
    mov word ptr [rcx+rax*2+2],0
    ; zero and fill the SHFILEOPSTRUCTW
    lea rbx,g_shfileop
    xor eax,eax
    mov qword ptr [rbx+0],rax
    mov qword ptr [rbx+8],rax
    mov qword ptr [rbx+16],rax
    mov qword ptr [rbx+24],rax
    mov qword ptr [rbx+32],rax
    mov qword ptr [rbx+40],rax
    mov qword ptr [rbx+48],rax
    mov qword ptr [rbx+56],rax
    mov rax,g_main
    mov qword ptr [rbx+0],rax            ; hwnd
    mov dword ptr [rbx+8],FO_DELETE      ; wFunc
    lea rax,g_recycle_path
    mov qword ptr [rbx+16],rax           ; pFrom
    mov word ptr [rbx+32],FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_SILENT or FOF_NOERRORUI
    lea rcx,g_shfileop
    call SHFileOperationW
    test eax,eax
    jnz recycle_failed
    ; The file is gone; keep the text but detach the document from the path.
    mov word ptr g_path,0
    mov g_dirty,TRUE
    mov eax,g_tab_active
    lea rdx,g_tab_dirty
    mov dword ptr [rdx+rax*4],TRUE
    call UpdateTitle
    call UpdateTabLabel
    jmp recycle_done
recycle_failed:
    lea rdx,sRecycleFailed
    mov r9d,MB_OK or MB_ICONERROR
    call EditorMessageBox
    jmp recycle_done
recycle_need_file:
    lea rdx,sNoFilePath
    mov r9d,MB_OK or MB_ICONINFORMATION
    call EditorMessageBox
recycle_done:
    add rsp,32
    pop rbx
    ret
RecycleCurrentFile ENDP

ExportRtf PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    mov word ptr g_dialog_path,0
    mov ecx,2                       ; choose an RTF export destination
    call SelectPath
    test eax,eax
    jz short export_rtf_done
    lea rcx,g_dialog_path
    mov edx,TRUE
    call WriteDocument
export_rtf_done:
    add rsp,40
    ret
ExportRtf ENDP

OpenNewWindow PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    xor ecx,ecx
    lea rdx,g_module_path
    mov r8d,260
    call GetModuleFileNameW
    test eax,eax
    jz new_window_done
    mov rcx,g_main
    xor edx,edx
    lea r8,g_module_path
    xor r9d,r9d
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],SW_SHOWNORMAL
    call ShellExecuteW
new_window_done:
    add rsp,56
    ret
OpenNewWindow ENDP

; Save the active document if auto-save is armed and there is something to
; write. Runs on the minute timer and stays completely silent on success.
AutoSaveTick PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp g_auto_save,FALSE
    je auto_save_done
    cmp g_dirty,FALSE
    je auto_save_done
    cmp g_read_only,FALSE
    jne auto_save_done
    cmp word ptr g_path,0
    je auto_save_done
    lea rcx,g_path
    call SavePath
auto_save_done:
    add rsp,40
    ret
AutoSaveTick ENDP

ToggleBackupOnSave PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_backup_on_save,TRUE
    mov rcx,g_file_menu
    mov edx,ID_BACKUP_ON_SAVE
    mov r8d,MF_BYCOMMAND
    cmp g_backup_on_save,FALSE
    je short backup_uncheck
    or r8d,MF_CHECKED
    jmp short backup_check
backup_uncheck:
    or r8d,MF_UNCHECKED
backup_check:
    call CheckMenuItem
    add rsp,40
    ret
ToggleBackupOnSave ENDP

ToggleAutoSave PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    xor g_auto_save,TRUE
    mov rcx,g_file_menu
    mov edx,ID_AUTO_SAVE
    mov r8d,MF_BYCOMMAND
    cmp g_auto_save,FALSE
    je short autosave_uncheck
    or r8d,MF_CHECKED
    jmp short autosave_check
autosave_uncheck:
    or r8d,MF_UNCHECKED
autosave_check:
    call CheckMenuItem
    add rsp,40
    ret
ToggleAutoSave ENDP

; -----------------------------------------------------------------------------
; Expansion wave 6: command palette. A borderless popup with a query field and
; a filtered list over the whole command surface -- Ctrl+Shift+P, type to
; filter, Enter to run. The chosen command is delivered as an ordinary
; WM_COMMAND, so every palette entry reuses an existing handler.
; -----------------------------------------------------------------------------

; RCX=caption (including any category and shortcut), RDX=query. Every
; whitespace-separated term must occur, in any order and ignoring case.
PaletteMatches PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    mov rbx,rcx
    mov rsi,rdx
pmatch_next:
    movzx eax,word ptr [rsi]
    test eax,eax
    jz short pmatch_yes
    cmp eax,' '
    je short pmatch_space
    cmp eax,9
    jne short pmatch_start
pmatch_space:
    add rsi,2
    jmp short pmatch_next
pmatch_start:
    mov rdi,rsi
pmatch_end:
    add rsi,2
    movzx eax,word ptr [rsi]
    cmp eax,' '
    je short pmatch_find
    cmp eax,9
    je short pmatch_find
    test eax,eax
    jnz short pmatch_end
pmatch_find:
    mov rax,rsi
    sub rax,rdi
    shr eax,1
    mov [rsp+32],rax
    mov qword ptr [rsp+40],TRUE
    mov ecx,FIND_FROMSTART
    mov rdx,rbx
    mov r8d,-1
    mov r9,rdi
    call FindStringOrdinal
    test eax,eax
    jns short pmatch_next
    xor eax,eax
    jmp short pmatch_done
pmatch_yes:
    mov eax,TRUE
pmatch_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
PaletteMatches ENDP

PALETTE_ROW_CHARS EQU 256
PALETTE_FRAME EQU 48 + 2*PALETTE_ROW_CHARS

PaletteRefilter PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,PALETTE_FRAME
    .allocstack PALETTE_FRAME
    .endprolog
    cmp g_palette_list,0
    je refilter_return
    mov rcx,g_palette_edit
    lea rdx,g_palette_query
    mov r8d,LENGTHOF g_palette_query
    call GetWindowTextW
    mov rcx,g_palette_list
    mov edx,WM_SETREDRAW
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_palette_list
    mov edx,LB_RESETCONTENT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW

    lea rsi,MenuRows
refilter_loop:
    ; Popup and separator rows have no action ID.
    cmp word ptr [rsi+2],0
    je refilter_next
    cmp word ptr [rsi+2],ID_COMMAND_PALETTE
    je refilter_next
    movzx ebx,byte ptr [rsi]
    lea rax,PaletteGroups
    movzx eax,word ptr [rax+rbx*2]
    lea rdx,UiTextBase
    add rdx,rax
    lea rdi,[rsp+48]
refilter_group:
    mov ax,word ptr [rdx]
    test ax,ax
    jz short refilter_caption
    mov word ptr [rdi],ax
    add rdi,2
    add rdx,2
    jmp short refilter_group
refilter_caption:
    mov dword ptr [rdi],0020003Ah     ; ": "
    add rdi,4
    lea rcx,g_menu_slots
    mov rcx,[rcx+rbx*8]
    movzx edx,word ptr [rsi+2]
    mov r8,rdi
    lea r9,[rsp+PALETTE_FRAME]
    sub r9,rdi
    shr r9d,1
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call GetMenuStringW
    test eax,eax
    jz refilter_next

    ; The menus separate shortcut text with spaces. Expose a tab stop to
    ; the renderer and keep the whole label in the accessible list item.
refilter_scan:
    cmp word ptr [rdi],0
    je short refilter_match
    cmp dword ptr [rdi],00200020h
    je short refilter_shortcut
    add rdi,2
    jmp short refilter_scan
refilter_shortcut:
    mov rdx,rdi
refilter_spaces:
    add rdx,2
    cmp word ptr [rdx],' '
    je short refilter_spaces
    mov word ptr [rdi],9
refilter_suffix:
    add rdi,2
    mov ax,word ptr [rdx]
    mov word ptr [rdi],ax
    add rdx,2
    test ax,ax
    jnz short refilter_suffix
refilter_match:
    lea rcx,[rsp+48]
    lea rdx,g_palette_query
    call PaletteMatches
    test eax,eax
    jz short refilter_next
    mov rcx,g_palette_list
    mov edx,LB_ADDSTRING
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    test eax,eax
    js short refilter_next
    mov ebx,eax
    mov rcx,g_palette_list
    mov edx,LB_SETITEMDATA
    mov r8d,ebx
    movzx r9d,word ptr [rsi+2]
    call SendMessageW
    test eax,eax
    jns short refilter_next
    mov rcx,g_palette_list
    mov edx,LB_DELETESTRING
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
refilter_next:
    add rsi,MENU_ROW_SIZE
    lea rax,PaletteMenuRowsEnd
    cmp rsi,rax
    jb refilter_loop

    mov rcx,g_palette_list
    mov edx,LB_GETCOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov g_palette_count,eax
    mov rcx,g_palette_list
    mov edx,LB_SETCURSEL
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_palette_list
    mov edx,WM_SETREDRAW
    mov r8d,TRUE
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_palette_list
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    call PaletteUpdateStatus
refilter_return:
    add rsp,PALETTE_FRAME
    pop rdi
    pop rsi
    pop rbx
    ret
PaletteRefilter ENDP

PaletteExecute PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rcx,g_palette_list
    mov edx,LB_GETCURSEL
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    test eax,eax
    js pexec_done
    ; The list owns the ID for this exact row, including after filtering.
    mov r8d,eax
    mov rcx,g_palette_list
    mov edx,LB_GETITEMDATA
    xor r9d,r9d
    call SendMessageW
    test eax,eax
    jle short pexec_done
    mov ebx,eax
    mov rcx,g_palette_wnd
    call DestroyWindow
    mov rcx,g_main
    mov edx,WM_COMMAND
    mov r8d,ebx
    xor r9d,r9d
    call PostMessageW
pexec_done:
    add rsp,32
    pop rbx
    ret
PaletteExecute ENDP

; Both controls handle Enter, Escape and Tab. Keep normal edit behavior for
; caret movement, and let the native list compute page sizes and endpoints.
PaletteListProc PROC
    mov rax,g_palette_list_proc
    jmp PaletteInputProc
PaletteListProc ENDP

PaletteEditProc PROC
    cmp edx,WM_PAINT
    je PalettePaintEdit
    cmp edx,0318h                       ; WM_PRINTCLIENT
    je PalettePaintEdit
    cmp edx,0317h                       ; WM_PRINT
    je PalettePaintEdit
    mov rax,g_palette_edit_proc
    jmp PaletteInputProc
PaletteEditProc ENDP

PaletteInputProc PROC FRAME
    sub rsp,88
    .allocstack 88
    .endprolog
    mov [rsp+72],rax                    ; valid during child window teardown
    mov [rsp+40],rcx
    mov [rsp+48],edx
    mov [rsp+56],r8
    mov [rsp+64],r9
    cmp edx,WM_CHAR
    je pinput_char
    cmp edx,WM_KEYDOWN
    jne pinput_default
    cmp r8d,VK_ESCAPE
    je pinput_close
    cmp r8d,VK_RETURN
    je pinput_enter
    cmp r8d,9
    je pinput_tab
    cmp rcx,g_palette_edit
    jne pinput_default
    cmp r8d,VK_UP
    je short pinput_list_key
    cmp r8d,VK_DOWN
    je short pinput_list_key
    cmp r8d,VK_PRIOR
    je short pinput_list_key
    cmp r8d,VK_NEXT
    jne pinput_default
pinput_list_key:
    mov rcx,g_palette_list
    call SendMessageW
    jmp pinput_zero
pinput_close:
    mov rcx,g_palette_wnd
    call DestroyWindow
    jmp pinput_zero
pinput_enter:
    call PaletteExecute
    jmp pinput_zero
pinput_tab:
    cmp rcx,g_palette_edit
    mov rcx,g_palette_edit
    jne short pinput_focus
    mov rcx,g_palette_list
pinput_focus:
    call SetFocus
    jmp pinput_zero
pinput_char:
    cmp r8d,VK_RETURN
    je pinput_zero
    cmp r8d,VK_ESCAPE
    je pinput_zero
    cmp r8d,9
    je pinput_zero
    cmp r8d,1                         ; Ctrl+A selects the query from either control
    je short pinput_select_all
    cmp rcx,g_palette_list
    jne short pinput_default
    cmp r8d,8                         ; Backspace or text typed after clicking a row
    je short pinput_type
    cmp r8d,32
    jb short pinput_default
pinput_type:
    mov rcx,g_palette_edit
    call SetFocus
    mov rcx,g_palette_edit
    mov edx,WM_CHAR
    mov r8,[rsp+56]
    mov r9,[rsp+64]
    call SendMessageW
    jmp short pinput_zero
pinput_select_all:
    mov rcx,g_palette_edit
    call SetFocus
    mov rcx,g_palette_edit
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendMessageW
    jmp short pinput_zero
pinput_default:
    mov rdx,[rsp+40]
    mov rcx,[rsp+72]
    mov r8d,[rsp+48]
    mov r9,[rsp+56]
    mov rax,[rsp+64]
    mov [rsp+32],rax
    call CallWindowProcW
    add rsp,88
    ret
pinput_zero:
    xor eax,eax
    add rsp,88
    ret
PaletteInputProc ENDP

PaletteProc PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    mov qword ptr [rsp+40],rcx
    cmp edx,WM_SIZE
    je pproc_size
    cmp edx,0024h                       ; WM_GETMINMAXINFO
    je pproc_minimum
    cmp edx,WM_DRAWITEM
    je pproc_draw_item
    cmp edx,WM_ERASEBKGND
    je pproc_background
    cmp edx,0138h                       ; WM_CTLCOLORSTATIC
    je pproc_ctlcolor
    cmp edx,WM_COMMAND
    je pproc_command
    cmp edx,WM_CTLCOLOREDIT
    je pproc_ctlcolor
    cmp edx,WM_CTLCOLORLISTBOX
    je pproc_ctlcolor
    cmp edx,WM_DESTROY
    je pproc_destroy
    call DefWindowProcW
    add rsp,56
    ret
pproc_size:
    call PaletteLayout
    jmp pproc_zero
pproc_minimum:
    mov eax,g_palette_unit
    test eax,eax
    jz pproc_zero
    imul ecx,eax,33                    ; 264 DIP wide, 176 DIP high
    imul eax,22
    mov dword ptr [r9+24],ecx
    mov dword ptr [r9+28],eax
    jmp pproc_zero
pproc_draw_item:
    cmp r8d,PALETTE_LIST_ID
    jne pproc_zero
    mov rcx,r9
    call PaletteDrawRow
    jmp short pproc_one
pproc_background:
    mov rdx,r8
    call PalettePaintSurface
pproc_one:
    mov eax,TRUE
    add rsp,56
    ret
pproc_command:
    mov eax,r8d
    shr eax,16
    mov r10d,r8d
    and r10d,0FFFFh
    cmp r10d,PALETTE_EDIT_ID
    jne short pproc_cmd_list
    cmp eax,EN_CHANGE
    jne pproc_zero
    call PaletteRefilter
    jmp pproc_zero
pproc_cmd_list:
    cmp r10d,PALETTE_LIST_ID
    jne pproc_zero
    cmp eax,LBN_DBLCLK
    jne pproc_zero
    call PaletteExecute
    jmp pproc_zero
pproc_ctlcolor:
    mov qword ptr [rsp+48],r8
    cmp r9,g_palette_label
    jne short pproc_color_source
    mov edx,WM_CTLCOLOREDIT
pproc_color_source:
    mov dword ptr [rsp+32],edx
    mov rcx,r8
    mov edx,g_clr_fg
    call SetTextColor
    mov rcx,qword ptr [rsp+48]
    mov edx,g_clr_bg
    cmp dword ptr [rsp+32],WM_CTLCOLOREDIT
    jne short pproc_background_color
    mov edx,g_clr_tab_inactive
pproc_background_color:
    call SetBkColor
    mov rax,g_dark_brush
    cmp dword ptr [rsp+32],WM_CTLCOLOREDIT
    jne short pproc_color_done
    mov rax,g_tab_inactive_brush
pproc_color_done:
    add rsp,56
    ret
pproc_destroy:
    mov g_palette_wnd,0
    mov g_palette_edit,0
    mov g_palette_list,0
    mov g_palette_label,0
    mov g_palette_status,0
    mov g_palette_keys,0
    mov g_palette_empty,0
    call FocusEditor
pproc_zero:
    xor eax,eax
    add rsp,56
    ret
PaletteProc ENDP

; -----------------------------------------------------------------------------
; Expansion wave 7: clipboard ring. A format listener records the last ten
; distinct clipboard texts; Ctrl+Shift+V offers them as a popup under the
; caret and pastes the chosen one. Ring slot 0 is always the newest.
; -----------------------------------------------------------------------------

ClipboardCapture PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    mov rcx,g_main
    call OpenClipboard
    test eax,eax
    jz capture_done
    mov ecx,CF_UNICODETEXT
    call GetClipboardData
    mov qword ptr [rsp+40],rax            ; clipboard handle
    test rax,rax
    jz capture_close
    mov rcx,rax
    call GlobalLock
    mov rsi,rax
    test rax,rax
    jz capture_close
    xor ebx,ebx
capture_len:
    cmp word ptr [rsi+rbx*2],0
    je short capture_len_done
    inc ebx
    cmp ebx,CLIP_MAX_CHARS-1
    jb capture_len
capture_len_done:
    test ebx,ebx
    jz capture_unlock
    lea r8d,[rbx*2+2]
    call AllocateBuffer
    mov rdi,rax
    test rax,rax
    jz capture_unlock
    xor ecx,ecx
capture_copy:
    cmp ecx,ebx
    jae short capture_copied
    mov ax,word ptr [rsi+rcx*2]
    mov word ptr [rdi+rcx*2],ax
    inc ecx
    jmp capture_copy
capture_copied:
    mov word ptr [rdi+rbx*2],0
    ; drop it if identical to the current newest slot
    mov rax,qword ptr [g_clip_ring+0]
    test rax,rax
    jz capture_store
    mov rcx,rdi
    mov edx,-1
    mov r8,rax
    mov r9d,-1
    mov qword ptr [rsp+32],FALSE
    call CompareStringOrdinal
    cmp eax,CSTR_EQUAL
    jne capture_store
    mov r8,rdi
    call FreeBuffer
    jmp capture_unlock
capture_store:
    ; free the oldest entry if the ring is full, then shift down
    mov rax,qword ptr [g_clip_ring+(CLIP_RING_MAX-1)*8]
    test rax,rax
    jz short capture_shift
    mov r8,rax
    call FreeBuffer
capture_shift:
    mov ecx,CLIP_RING_MAX-1
capture_shift_loop:
    test ecx,ecx
    jz short capture_set_head
    lea rax,g_clip_ring
    mov rdx,qword ptr [rax+rcx*8-8]
    mov qword ptr [rax+rcx*8],rdx
    dec ecx
    jmp capture_shift_loop
capture_set_head:
    mov qword ptr [g_clip_ring+0],rdi
    cmp g_clip_count,CLIP_RING_MAX
    jae capture_unlock
    inc g_clip_count
capture_unlock:
    mov rcx,qword ptr [rsp+40]
    call GlobalUnlock
capture_close:
    call CloseClipboard
capture_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
ClipboardCapture ENDP

; Build a single-line, length-capped preview of the ring entry at RCX into
; g_clip_preview, mapping control characters to spaces.
BuildClipPreview PROC
    mov r8,rcx
    lea r9,g_clip_preview
    xor r10d,r10d
clip_prev_loop:
    cmp r10d,CLIP_PREVIEW_CHARS
    jae short clip_prev_more
    movzx eax,word ptr [r8+r10*2]
    test eax,eax
    jz short clip_prev_end
    cmp eax,' '
    jae short clip_prev_store
    mov eax,' '
clip_prev_store:
    mov word ptr [r9+r10*2],ax
    inc r10d
    jmp clip_prev_loop
clip_prev_more:
    ; source continues past the cap -> append an ellipsis
    cmp word ptr [r8+r10*2],0
    je short clip_prev_end
    mov word ptr [r9+r10*2],'.'
    mov word ptr [r9+r10*2+2],'.'
    mov word ptr [r9+r10*2+4],'.'
    add r10d,3
clip_prev_end:
    mov word ptr [r9+r10*2],0
    ret
BuildClipPreview ENDP

ShowClipboardRing PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,80
    .allocstack 80
    .endprolog
    cmp g_read_only,FALSE
    jne clip_ring_beep
    cmp g_clip_count,0
    je clip_ring_beep
IFDEF FCP_HASH_TEST
    ; Test hook: paste the newest slot directly so a headless driver can verify
    ; capture without navigating a modal popup menu.
    mov rsi,qword ptr [g_clip_ring+0]
    test rsi,rsi
    jz clip_ring_done
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rsi
    call SendEditorMessage
    jmp clip_ring_done
ENDIF
    call CreatePopupMenu
    mov rdi,rax                           ; menu handle in a saved register
    test rax,rax
    jz clip_ring_done
    xor ebx,ebx
clip_ring_fill:
    cmp ebx,g_clip_count
    jae clip_ring_show
    lea rax,g_clip_ring
    mov rcx,qword ptr [rax+rbx*8]
    test rcx,rcx
    jz clip_ring_next
    call BuildClipPreview
    mov rcx,rdi
    mov edx,MF_STRING
    lea r8d,[rbx+ID_CLIP_FIRST]
    lea r9,g_clip_preview
    call AppendMenuW
clip_ring_next:
    inc ebx
    jmp clip_ring_fill
clip_ring_show:
    ; anchor the popup just under the caret; POINT at [rsp+56], CHARRANGE [rsp+64]
    mov dword ptr [rsp+56],0
    mov dword ptr [rsp+60],0
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+64]
    call SendEditorMessage
    mov edx,EM_POSFROMCHAR
    lea r8,[rsp+56]
    mov r9d,dword ptr [rsp+64]
    call SendEditorMessage
    mov rcx,g_editor
    lea rdx,[rsp+56]
    call ClientToScreen
    mov ecx,g_font_pt
    lea ecx,[rcx*4+rcx]
    mov edx,g_dpi
    mov r8d,288
    call MulDiv
    add dword ptr [rsp+60],eax
    mov r8d,dword ptr [rsp+56]
    mov r9d,dword ptr [rsp+60]
    mov rcx,rdi
    mov edx,TPM_RETURNCMD
    mov qword ptr [rsp+32],0
    mov rax,g_main
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],0
    call TrackPopupMenu
    mov ebx,eax
    mov rcx,rdi
    call DestroyMenu
    cmp ebx,ID_CLIP_FIRST
    jb clip_ring_done
    cmp ebx,ID_CLIP_LAST
    ja clip_ring_done
    sub ebx,ID_CLIP_FIRST
    cmp ebx,g_clip_count
    jae clip_ring_done
    lea rax,g_clip_ring
    mov rsi,qword ptr [rax+rbx*8]
    test rsi,rsi
    jz clip_ring_done
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rsi
    call SendEditorMessage
    jmp clip_ring_done
clip_ring_beep:
    mov ecx,30h
    call MessageBeep
clip_ring_done:
    call FocusEditor
    add rsp,80
    pop rdi
    pop rsi
    pop rbx
    ret
ShowClipboardRing ENDP

FreeClipboardRing PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    xor ebx,ebx
free_clip_loop:
    cmp ebx,CLIP_RING_MAX
    jae free_clip_done
    lea rdx,g_clip_ring
    mov rax,qword ptr [rdx+rbx*8]
    test rax,rax
    jz short free_clip_next
    mov r8,rax
    call FreeBuffer
    lea rdx,g_clip_ring
    mov qword ptr [rdx+rbx*8],0
free_clip_next:
    inc ebx
    jmp free_clip_loop
free_clip_done:
    add rsp,32
    pop rbx
    ret
FreeClipboardRing ENDP

INCLUDE PaletteUI.inc
ENDIF

; The signed argument 8000h identifies a local branch within WndProc.
COMMAND_BRANCH EQU 8000h
COMMAND_ROW_SIZE EQU 8
CALL_COMMAND MACRO idv:REQ, target:REQ, argument:VARARG
    LOCAL row_start
row_start LABEL BYTE
    dw idv
    IFB <argument>
        dw idv
    ELSE
        dw argument
    ENDIF
    dd target-row_start
ENDM

BRANCH_COMMAND MACRO idv:REQ, target:REQ
    CALL_COMMAND idv,target,COMMAND_BRANCH
ENDM

WndProc PROC FRAME
    sub rsp,104
    .allocstack 104
    .endprolog

    mov qword ptr [rsp+96],rcx      ; stable HWND local
    cmp edx,WM_CREATE
    je wnd_create
    cmp edx,WM_SIZE
    je wnd_size
    cmp edx,WM_SETFOCUS
    je wnd_focus
    cmp edx,WM_COMMAND
    je wnd_command
IFDEF FATHERPAD
    cmp edx,WM_NOTIFY
    je wnd_notify
ENDIF
IFDEF FAMILYPAD
    cmp edx,WM_ACTIVATE
    je wnd_activate
    cmp edx,WM_DROPFILES
    je wnd_dropfiles
    cmp edx,WM_DRAWITEM
    je wnd_drawitem
IFDEF FAMILYCODEPAD
    cmp edx,WM_TIMER
    je wnd_timer
    cmp edx,WM_CLIPBOARDUPDATE
    je wnd_clipboard_update
ENDIF
ENDIF
    cmp edx,WM_CTLCOLOREDIT
    je wnd_color_edit
    cmp edx,WM_ERASEBKGND
    je wnd_erase
    cmp edx,WM_CLOSE
    je wnd_close
    cmp edx,WM_DESTROY
    je wnd_destroy
    call DefWindowProcW
    jmp wnd_return

wnd_create:
    mov rax,qword ptr [rsp+96]
    mov g_main,rax
IFDEF FAMILYPAD
    call FamilyCreateMenus
ELSE
    call CreateMenus
ENDIF
    mov ecx,DARK_BACKGROUND
    call CreateSolidBrush
    mov g_dark_brush,rax
IFDEF FAMILYPAD
    mov ecx,DARK_TAB_ACTIVE
    call CreateSolidBrush
    mov g_tab_active_brush,rax
    mov ecx,DARK_TAB_INACTIVE
    call CreateSolidBrush
    mov g_tab_inactive_brush,rax
    mov ecx,TAB_ACCENT_COLOR
    call CreateSolidBrush
    mov g_tab_accent_brush,rax
IFDEF FAMILYCODEPAD
    call CreateToolbarFont
    mov g_toolbar_font,rax
ENDIF
ENDIF

IFDEF FATHERPAD
    xor ecx,ecx
    lea rdx,sTabClass
    lea r8,sEmpty
    mov r9d,WS_CHILD or WS_VISIBLE or WS_CLIPSIBLINGS or TCS_FIXEDWIDTH or TCS_OWNERDRAWFIXED
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],TAB_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_tab_control,rax
    test rax,rax
    jz wnd_create_fail
ENDIF

    mov ecx,WS_EX_CLIENTEDGE
    lea rdx,sEditClass
    lea r8,sEmpty
IFDEF FATHERPAD
    mov r9d,WS_CHILD or WS_VISIBLE or WS_CLIPSIBLINGS or WS_HSCROLL or WS_VSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_AUTOHSCROLL or ES_NOHIDESEL
ELSE
    mov r9d,WS_CHILD or WS_VISIBLE or WS_HSCROLL or WS_VSCROLL or ES_MULTILINE or ES_AUTOVSCROLL or ES_AUTOHSCROLL or ES_NOHIDESEL
ENDIF
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],EDIT_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_editor,rax
    test rax,rax
    jz wnd_create_fail
    mov rcx,rax
    mov edx,EM_SETLIMITTEXT
    mov r8d,0FFFFFFEh
    xor r9d,r9d
    call SendMessageW
IFDEF SEARCHPAD
    mov ecx,WS_EX_CLIENTEDGE
    lea rdx,sEditClass
    lea r8,sEmpty
    mov r9d,WS_CHILD or ES_AUTOHSCROLL
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],SEARCH_EDIT_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_search_editor,rax
    test rax,rax
    jz wnd_create_fail
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sFindNext
    mov r9d,WS_CHILD
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],SEARCH_BUTTON_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_search_button,rax
    test rax,rax
    jz wnd_create_fail
ENDIF
IFDEF FAMILYPAD
    ; Replace bar: query field reuses the search editor; these are its row.
    mov ecx,WS_EX_CLIENTEDGE
    lea rdx,sPlainEdit
    lea r8,sEmpty
    mov r9d,WS_CHILD or ES_AUTOHSCROLL
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],REPLACE_EDIT_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_replace_editor,rax
    test rax,rax
    jz wnd_create_fail
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sReplaceBtn
    mov r9d,WS_CHILD
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],REPLACE_BUTTON_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_replace_button,rax
    test rax,rax
    jz wnd_create_fail
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sReplaceAllBtn
    mov r9d,WS_CHILD
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],REPLACE_ALL_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_replace_all_button,rax
    test rax,rax
    jz wnd_create_fail
    ; Go-to-line bar
    mov ecx,WS_EX_CLIENTEDGE
    lea rdx,sPlainEdit
    lea r8,sEmpty
    mov r9d,WS_CHILD or ES_AUTOHSCROLL or ES_NUMBER
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],GOTO_EDIT_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_goto_editor,rax
    test rax,rax
    jz wnd_create_fail
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sGoBtn
    mov r9d,WS_CHILD
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],GOTO_BUTTON_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_goto_button,rax
    test rax,rax
    jz wnd_create_fail
    ; Match-case and whole-word toggles
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sCaseBtn
    mov r9d,WS_CHILD or BS_AUTOCHECKBOX or BS_PUSHLIKE
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],CASE_BUTTON_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_case_button,rax
    test rax,rax
    jz wnd_create_fail
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sWordBtn
    mov r9d,WS_CHILD or BS_AUTOCHECKBOX or BS_PUSHLIKE
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],WORD_BUTTON_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_word_button,rax
    test rax,rax
    jz wnd_create_fail
    ; The dedicated + button creates tabs; close glyphs are drawn inside tabs.
    xor ecx,ecx
    lea rdx,sButtonClass
    lea r8,sTabPlus
    mov r9d,WS_CHILD or WS_VISIBLE or BS_OWNERDRAW
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],TAB_PLUS_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_tab_plus_button,rax
    test rax,rax
    jz wnd_create_fail
IFDEF FAMILYCODEPAD
    lea rcx,sRunButton
    mov edx,CODE_RUN_BUTTON_ID
    call CreateCodeButton
    mov g_code_run_button,rax
    test rax,rax
    jz wnd_create_fail
    lea rcx,sLangPython
    mov edx,CODE_LANG_BUTTON_ID
    call CreateCodeButton
    mov g_code_lang_button,rax
    test rax,rax
    jz wnd_create_fail
    lea rcx,sCommandsButton
    mov edx,CODE_COMMANDS_BUTTON_ID
    call CreateCodeButton
    mov g_code_commands_button,rax
    test rax,rax
    jz wnd_create_fail
    lea rcx,sTerminalButton
    mov edx,CODE_TERMINAL_BUTTON_ID
    call CreateCodeButton
    mov g_code_terminal_button,rax
    test rax,rax
    jz wnd_create_fail
ENDIF
    ; Status bar
    xor ecx,ecx
    lea rdx,sStatusClass
    lea r8,sEmpty
    mov r9d,WS_CHILD or WS_VISIBLE or WS_CLIPSIBLINGS or SBARS_SIZEGRIP
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],STATUS_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_status_bar,rax
    test rax,rax
    jz wnd_create_fail
IFDEF FAMILYCODEPAD
    ; Line-number gutter strip beside the editor.
    xor ecx,ecx
    lea rdx,sGutterClass
    lea r8,sEmpty
    mov r9d,WS_CHILD or WS_VISIBLE or WS_CLIPSIBLINGS
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,qword ptr [rsp+96]
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],GUTTER_ID
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_gutter,rax
    test rax,rax
    jz wnd_create_fail
    ; A low-frequency watcher repaints the gutter after scrolls the parent
    ; never hears about; edits and caret moves refresh it immediately.
    mov rcx,qword ptr [rsp+96]
    mov edx,GUTTER_TIMER_ID
    mov r8d,150
    xor r9d,r9d
    call SetTimer
    ; Once-a-minute auto-save heartbeat; the handler no-ops unless armed.
    mov rcx,qword ptr [rsp+96]
    mov edx,AUTOSAVE_TIMER_ID
    mov r8d,60000
    xor r9d,r9d
    call SetTimer
    ; Watch the clipboard so Ctrl+Shift+V can offer a history ring.
    mov rcx,qword ptr [rsp+96]
    call AddClipboardFormatListener
ENDIF
    ; RichEdit wiring: notifications and default word wrap.
    mov edx,EM_SETEVENTMASK
    xor r8d,r8d
    mov r9d,ENM_CHANGE or ENM_SELCHANGE or ENM_DROPFILES
    call SendEditorMessage
    mov edx,EM_SETTARGETDEVICE
    call SendEditorCommand
    mov rcx,qword ptr [rsp+96]
    mov edx,TRUE
    call DragAcceptFiles
ENDIF
    call UpdateFont
IFDEF SEARCHPAD
    mov rcx,g_search_editor
    mov edx,WM_SETFONT
    mov r8,g_font
    mov r9d,TRUE
    call SendMessageW
    mov rcx,g_search_button
    mov edx,WM_SETFONT
    mov r8,g_font
    mov r9d,TRUE
    call SendMessageW
ENDIF
    call ApplyTheme
IFDEF FATHERPAD
    call NewTab
ENDIF
    call UpdateTitle
IFDEF FAMILYPAD
    call UpdateEncodingMenu
    call UpdateEolMenu
IFDEF FAMILYCODEPAD
    call UpdateLanguageUi
ENDIF
    call StatusRefresh
ENDIF
    jmp wnd_zero
wnd_create_fail:
    mov rax,-1
    jmp wnd_return

wnd_size:
    ; SetMenu can synchronously re-enter us with WM_SIZE during WM_CREATE.
    ; Child HWNDs are not valid until the create transaction has completed.
    cmp g_editor,0
    je wnd_zero
    mov eax,r9d
    mov r10d,eax
    and r10d,0FFFFh
    shr eax,16
IFDEF FATHERPAD
IFDEF SEARCHPAD
    mov ecx,r10d
    mov edx,eax
    call LayoutTabbedChildren
ELSE
    mov dword ptr [rsp+72],r10d
    mov dword ptr [rsp+76],eax
    mov rcx,g_tab_control
    xor edx,edx
    xor r8d,r8d
    mov r9d,r10d
    mov eax,g_tab_height
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    mov rcx,g_editor
    xor edx,edx
    mov r8d,g_tab_height
    mov r9d,dword ptr [rsp+72]
    mov eax,dword ptr [rsp+76]
    sub eax,g_tab_height
    jns short wnd_size_height_ready
    xor eax,eax
wnd_size_height_ready:
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
ENDIF
ELSE
    mov rcx,g_editor
    xor edx,edx
    xor r8d,r8d
    mov r9d,r10d
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
ENDIF
    jmp wnd_zero

wnd_focus:
    call FocusEditor
    jmp wnd_zero

wnd_erase:
    mov qword ptr [rsp+72],r8
    mov rcx,qword ptr [rsp+96]
    lea rdx,[rsp+40]
    call GetClientRect
IFDEF FAMILYCODEPAD
    ; The theme brush always exists once WM_CREATE has run.
    mov rax,g_dark_brush
    test rax,rax
    jnz short wnd_erase_fill
ELSE
    cmp g_dark,FALSE
    je short wnd_erase_light
    mov rax,g_dark_brush
    test rax,rax
    jnz short wnd_erase_fill
wnd_erase_light:
ENDIF
    mov ecx,COLOR_WINDOW
    call GetSysColorBrush
wnd_erase_fill:
    mov r8,rax
    mov rcx,qword ptr [rsp+72]
    lea rdx,[rsp+40]
    call FillRect
    jmp wnd_true

IFDEF FAMILYPAD
wnd_activate:
    ; LOWORD(wParam) is WA_INACTIVE (zero) while deactivating. Only inspect
    ; the backing file after focus returns to avoid prompting on every switch.
    test r8w,r8w
    jz wnd_zero
    call CheckExternalChange
    jmp wnd_zero

IFDEF FAMILYCODEPAD
wnd_timer:
    cmp r8d,GUTTER_TIMER_ID
    je short wnd_timer_gutter
    cmp r8d,AUTOSAVE_TIMER_ID
    jne wnd_zero
    call AutoSaveTick
    jmp wnd_zero
wnd_timer_gutter:
    call GutterRefresh
    jmp wnd_zero

wnd_clipboard_update:
    call ClipboardCapture
    jmp wnd_zero
ENDIF

wnd_dropfiles:
    ; OpenDroppedFiles owns the HDROP and always releases it with DragFinish.
    mov rcx,r8
    call OpenDroppedFiles
    jmp wnd_zero

wnd_drawitem:
    ; DRAWITEMSTRUCT offsets below are the native x64 layout.
    cmp dword ptr [r9+4],TAB_ID
    je wnd_draw_tab
    cmp dword ptr [r9+4],TAB_PLUS_ID
    je wnd_draw_plus
IFDEF FAMILYCODEPAD
    cmp dword ptr [r9+4],CODE_RUN_BUTTON_ID
    je wnd_draw_code_button
    cmp dword ptr [r9+4],CODE_LANG_BUTTON_ID
    je wnd_draw_code_button
    cmp dword ptr [r9+4],CODE_COMMANDS_BUTTON_ID
    je wnd_draw_code_button
    cmp dword ptr [r9+4],CODE_TERMINAL_BUTTON_ID
    je wnd_draw_code_button
ENDIF
    ; In dark mode status-bar parts carry their UTF-16 pointer in itemData.
    cmp dword ptr [r9+4],STATUS_ID
    jne wnd_zero
    mov qword ptr [rsp+80],r9
    mov rax,qword ptr [r9+32]       ; hDC
    mov qword ptr [rsp+72],rax
    mov rcx,rax
    lea rdx,[r9+40]                 ; rcItem
    mov r8,g_dark_brush
    call FillRect
    mov rcx,qword ptr [rsp+72]
IFDEF FAMILYCODEPAD
    mov edx,g_clr_fg
ELSE
    mov edx,DARK_FOREGROUND
ENDIF
    call SetTextColor
    mov rcx,qword ptr [rsp+72]
    mov edx,TRANSPARENT_MODE
    call SetBkMode
    mov r10,qword ptr [rsp+80]
    add dword ptr [r10+40],6        ; left padding
    sub dword ptr [r10+48],4        ; right padding
    mov rcx,qword ptr [rsp+72]
    mov rdx,qword ptr [r10+56]      ; itemData / text pointer
    mov r8d,-1
    lea r9,[r10+40]
    mov qword ptr [rsp+32],DT_STATUS_FLAGS
    call DrawTextW
    jmp wnd_true

IFDEF FAMILYCODEPAD
wnd_draw_code_button:
    mov qword ptr [rsp+80],r9       ; DRAWITEMSTRUCT
    mov rcx,qword ptr [r9+32]
    mov qword ptr [rsp+72],rcx      ; paint DC
    lea rdx,[r9+40]
    mov r8,g_dark_brush             ; theme surface outside the corners
    call FillRect
    mov r10,qword ptr [rsp+80]
    mov rdx,g_tab_active_brush
    cmp g_dark,FALSE
    jne short code_toolbar_ink
    mov rdx,g_tab_inactive_brush
code_toolbar_ink:
    mov eax,g_clr_fg
    cmp dword ptr [r10+4],CODE_RUN_BUTTON_ID
    jne short code_toolbar_state
    mov rdx,g_tab_accent_brush
    ; Pick dark ink on the lighter theme accents, white on the darker ones.
    mov ecx,g_clr_accent
    movzx eax,cl
    imul r8d,eax,299
    shr ecx,8
    movzx eax,cl
    imul eax,587
    add r8d,eax
    shr ecx,8
    imul ecx,114
    add r8d,ecx
    mov eax,00FFFFFFh
    cmp r8d,125000
    jb short code_toolbar_state
    mov eax,00101010h
code_toolbar_state:
    test dword ptr [r10+16],ODS_SELECTED
    jz short code_toolbar_fill
    mov eax,g_clr_fg
    mov rdx,g_tab_inactive_brush
    cmp g_dark,FALSE
    jne short code_toolbar_fill
    mov rdx,g_tab_active_brush
code_toolbar_fill:
    mov dword ptr [rsp+88],eax
    mov rcx,qword ptr [rsp+72]
    call SelectObject
    mov qword ptr [rsp+56],rax
    mov ecx,NULL_PEN
    call GetStockObject
    mov rcx,qword ptr [rsp+72]
    mov rdx,rax
    call SelectObject
    mov qword ptr [rsp+64],rax
    mov ecx,7
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov dword ptr [rsp+40],eax
    mov dword ptr [rsp+48],eax
    mov r10,qword ptr [rsp+80]
    mov rcx,qword ptr [rsp+72]
    mov edx,dword ptr [r10+40]
    mov r8d,dword ptr [r10+44]
    mov r9d,dword ptr [r10+48]
    mov eax,dword ptr [r10+52]
    mov dword ptr [rsp+32],eax
    call RoundRect
    mov rcx,qword ptr [rsp+72]
    mov rdx,qword ptr [rsp+56]
    call SelectObject
    mov rcx,qword ptr [rsp+72]
    mov rdx,qword ptr [rsp+64]
    call SelectObject
    mov rcx,qword ptr [rsp+72]
    mov edx,TRANSPARENT_MODE
    call SetBkMode
    mov rcx,qword ptr [rsp+72]
    mov edx,dword ptr [rsp+88]
    call SetTextColor
    mov rcx,qword ptr [rsp+72]
    mov rdx,g_toolbar_font
    call SelectObject
    mov qword ptr [rsp+56],rax
    mov r10,qword ptr [rsp+80]
    mov rcx,qword ptr [r10+24]
    lea rdx,g_toolbar_caption
    mov r8d,64
    call GetWindowTextW
    mov r10,qword ptr [rsp+80]
    mov rcx,qword ptr [rsp+72]
    lea rdx,g_toolbar_caption
    mov r8d,eax
    lea r9,[r10+40]
    mov qword ptr [rsp+32],DT_TAB_CLOSE_FLAGS or 8000h ; DT_END_ELLIPSIS
    call DrawTextW
    mov rcx,qword ptr [rsp+72]
    mov rdx,qword ptr [rsp+56]
    call SelectObject
    mov r10,qword ptr [rsp+80]
    test dword ptr [r10+16],0010h    ; ODS_FOCUS
    jz wnd_true
    mov rcx,qword ptr [rsp+72]
    lea rdx,[r10+40]
    call DrawFocusRect
    jmp wnd_true
ENDIF

wnd_draw_plus:
    mov qword ptr [rsp+80],r9
    mov rax,qword ptr [r9+32]
    mov qword ptr [rsp+72],rax
IFDEF FAMILYCODEPAD
    mov rax,g_tab_inactive_brush
    test dword ptr [r9+16],ODS_SELECTED
    jz short plus_draw_brush_ready
    mov rax,g_tab_active_brush
ELSE
    cmp g_dark,FALSE
    je short plus_draw_light
    mov rax,g_tab_inactive_brush
    test dword ptr [r9+16],ODS_SELECTED
    jz short plus_draw_brush_ready
    mov rax,g_tab_active_brush
    jmp short plus_draw_brush_ready
plus_draw_light:
    mov ecx,COLOR_BTNFACE
    test dword ptr [r9+16],ODS_SELECTED
    jz short plus_draw_light_ready
    mov ecx,COLOR_WINDOW
plus_draw_light_ready:
    call GetSysColorBrush
ENDIF
plus_draw_brush_ready:
    test rax,rax
    jnz short plus_draw_fill
    mov rax,g_dark_brush
plus_draw_fill:
    mov r8,rax
    mov rcx,qword ptr [rsp+72]
    mov r10,qword ptr [rsp+80]
    lea rdx,[r10+40]
    call FillRect
    mov rcx,qword ptr [rsp+72]
    mov edx,TRANSPARENT_MODE
    call SetBkMode
    mov rcx,qword ptr [rsp+72]
IFDEF FAMILYCODEPAD
    mov edx,g_clr_accent
ELSE
    mov edx,TAB_ACCENT_COLOR
ENDIF
    call SetTextColor
    mov r10,qword ptr [rsp+80]
    mov eax,dword ptr [r10+40]
    mov dword ptr [rsp+40],eax
    mov eax,dword ptr [r10+44]
    mov dword ptr [rsp+44],eax
    mov eax,dword ptr [r10+48]
    mov dword ptr [rsp+48],eax
    mov eax,dword ptr [r10+52]
    mov dword ptr [rsp+52],eax
    mov rcx,qword ptr [rsp+72]
    lea rdx,sTabPlus
    mov r8d,-1
    lea r9,[rsp+40]
    mov qword ptr [rsp+32],DT_TAB_CLOSE_FLAGS
    call DrawTextW
    jmp wnd_true

wnd_draw_tab:
    mov qword ptr [rsp+80],r9        ; DRAWITEMSTRUCT
    mov rax,qword ptr [r9+32]
    mov qword ptr [rsp+72],rax       ; HDC

    ; Fetch the current title instead of storing pointers in owner-draw data.
    mov dword ptr [g_tcitem+0],TCIF_TEXT
    lea rax,g_tab_draw_text
    mov qword ptr [g_tcitem+16],rax
    mov dword ptr [g_tcitem+24],260
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMW
    mov r10,qword ptr [rsp+80]
    mov r8d,dword ptr [r10+8]
    lea r9,g_tcitem
    call SendMessageW

    ; Selected and inactive surfaces come straight from the theme brushes.
IFDEF FAMILYCODEPAD
    mov rax,g_tab_inactive_brush
    mov r10,qword ptr [rsp+80]
    test dword ptr [r10+16],ODS_SELECTED
    jz short tab_draw_brush_ready
    mov rax,g_tab_active_brush
tab_draw_brush_ready:
    test rax,rax
    jnz short tab_draw_fill
    mov rax,g_dark_brush
ELSE
    cmp g_dark,FALSE
    je short tab_draw_light_brush
    mov rax,g_tab_inactive_brush
    mov r10,qword ptr [rsp+80]
    test dword ptr [r10+16],ODS_SELECTED
    jz short tab_draw_brush_ready
    mov rax,g_tab_active_brush
tab_draw_brush_ready:
    test rax,rax
    jnz short tab_draw_fill
    mov rax,g_dark_brush
    jmp short tab_draw_fill
tab_draw_light_brush:
    mov ecx,COLOR_BTNFACE
    mov r10,qword ptr [rsp+80]
    test dword ptr [r10+16],ODS_SELECTED
    jz short tab_draw_light_color_ready
    mov ecx,COLOR_WINDOW
tab_draw_light_color_ready:
    call GetSysColorBrush
ENDIF
tab_draw_fill:
    mov r8,rax
    mov rcx,qword ptr [rsp+72]
    mov r10,qword ptr [rsp+80]
    lea rdx,[r10+40]
    call FillRect

    ; A thin Windows-blue underline makes the active document obvious.
    mov r10,qword ptr [rsp+80]
    test dword ptr [r10+16],ODS_SELECTED
    jz short tab_draw_prepare_text
    mov eax,dword ptr [r10+40]
    mov dword ptr [rsp+56],eax
    mov eax,dword ptr [r10+48]
    mov dword ptr [rsp+64],eax
    mov eax,dword ptr [r10+44]
    mov dword ptr [rsp+60],eax
    add eax,3
    mov dword ptr [rsp+68],eax
    mov rcx,qword ptr [rsp+72]
    lea rdx,[rsp+56]
    mov r8,g_tab_accent_brush
    test r8,r8
    jz short tab_draw_prepare_text
    call FillRect

tab_draw_prepare_text:
    mov ecx,28
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov dword ptr [rsp+88],eax       ; close hit/draw width
    mov ecx,12
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov dword ptr [rsp+92],eax       ; title left padding

    mov rcx,qword ptr [rsp+72]
    mov edx,TRANSPARENT_MODE
    call SetBkMode
IFDEF FAMILYCODEPAD
    mov edx,g_clr_fg
ELSE
    cmp g_dark,FALSE
    je short tab_draw_light_text
    mov edx,DARK_FOREGROUND
    jmp short tab_draw_text_color
tab_draw_light_text:
    mov ecx,COLOR_WINDOWTEXT
    call GetSysColor
    mov edx,eax
tab_draw_text_color:
ENDIF
    mov rcx,qword ptr [rsp+72]
    call SetTextColor

    ; Title rectangle leaves a stable click target for the close glyph.
    mov r10,qword ptr [rsp+80]
    mov eax,dword ptr [r10+40]
    add eax,dword ptr [rsp+92]
    mov dword ptr [rsp+40],eax
    mov eax,dword ptr [r10+44]
    mov dword ptr [rsp+44],eax
    mov eax,dword ptr [r10+48]
    sub eax,dword ptr [rsp+88]
    mov dword ptr [rsp+48],eax
    mov eax,dword ptr [r10+52]
    mov dword ptr [rsp+52],eax
IFDEF FAMILYCODEPAD
    ; A modified document shows an amber dot before its title. The active tab
    ; reads the live flag; other tabs use their captured dirty state.
    mov ecx,dword ptr [r10+8]        ; itemID
    mov eax,g_dirty
    cmp ecx,g_tab_active
    je short tab_draw_dirty_known
    lea rax,g_tab_dirty
    mov eax,dword ptr [rax+rcx*4]
tab_draw_dirty_known:
    test eax,eax
    jz tab_draw_title_ready
    mov rcx,qword ptr [rsp+72]
    mov edx,TAB_DIRTY_COLOR
    call SetTextColor
    mov rcx,qword ptr [rsp+72]
    lea rdx,sTabDirtyGlyph
    mov r8d,-1
    lea r9,[rsp+40]
    mov qword ptr [rsp+32],DT_TAB_DIRTY_FLAGS
    call DrawTextW
    ; shift the title right past the dot and restore the regular color
    mov ecx,14
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    add dword ptr [rsp+40],eax
    mov edx,g_clr_fg
    mov rcx,qword ptr [rsp+72]
    call SetTextColor
tab_draw_title_ready:
ENDIF
    mov rcx,qword ptr [rsp+72]
    lea rdx,g_tab_draw_text
    mov r8d,-1
    lea r9,[rsp+40]
    mov qword ptr [rsp+32],DT_TAB_TEXT_FLAGS
    call DrawTextW

    ; Draw a centered × inside every tab, not beside the tab strip.
    mov r10,qword ptr [rsp+80]
    mov eax,dword ptr [r10+48]
    sub eax,4
    mov dword ptr [rsp+64],eax
    sub eax,dword ptr [rsp+88]
    mov dword ptr [rsp+56],eax
    mov eax,dword ptr [r10+44]
    mov dword ptr [rsp+60],eax
    mov eax,dword ptr [r10+52]
    mov dword ptr [rsp+68],eax
    mov rcx,qword ptr [rsp+72]
    lea rdx,sTabCloseGlyph
    mov r8d,-1
    lea r9,[rsp+56]
    mov qword ptr [rsp+32],DT_TAB_CLOSE_FLAGS
    call DrawTextW
    jmp wnd_true
ENDIF

wnd_command:
    mov eax,r8d
    mov ecx,eax
    and ecx,0FFFFh
    shr eax,16
    cmp ecx,EDIT_ID
    jne short wnd_dispatch_command
    cmp eax,EN_CHANGE
    jne wnd_zero
    cmp g_suppress,FALSE
    jne wnd_zero
IFDEF FAMILYPAD
    call StatusRefresh
IFDEF FAMILYCODEPAD
    call GutterRefresh
ENDIF
ENDIF
    cmp g_dirty,TRUE
    je wnd_zero
    mov g_dirty,TRUE
IFDEF FATHERPAD
    mov ecx,g_tab_active
    lea rax,g_tab_dirty
    mov dword ptr [rax+rcx*4],TRUE
ENDIF
    call UpdateTitle
    jmp wnd_zero

wnd_dispatch_command:
    lea r10,WindowCommandsEnd
    lea r11,WindowCommands
wnd_command_lookup:
    cmp cx,word ptr [r11]
    je wnd_command_found
    add r11,COMMAND_ROW_SIZE
    cmp r11,r10
    jb wnd_command_lookup
    ; The remaining commands carry an index in their ID (theme, font, etc.).
IFDEF FAMILYPAD
IFDEF FAMILYCODEPAD
    cmp ecx,ID_COMPILER_DEFAULT
    jb short wnd_other_code_command
    cmp ecx,ID_COMPILER_MSVC
    jbe wnd_choose_compiler
wnd_other_code_command:
    cmp ecx,ID_THEME_FIRST
    jb family_not_theme
    cmp ecx,ID_THEME_LAST
    ja family_not_theme
    sub ecx,ID_THEME_FIRST
    call SelectTheme
    jmp wnd_zero
family_not_theme:
    cmp ecx,ID_RECENT_FIRST
    jb family_not_recent
    cmp ecx,ID_RECENT_LAST
    ja family_not_recent
    sub ecx,ID_RECENT_FIRST
    call OpenRecentFile
    jmp wnd_zero
family_not_recent:
ENDIF
IFDEF FAMILYCODEPAD
    cmp ecx,ID_LANG_FIRST
    jb family_not_language
    cmp ecx,ID_LANG_LAST
    ja family_not_language
    sub ecx,ID_LANG_FIRST
    call SetLanguageMode
    jmp wnd_zero
family_not_language:
ENDIF
    cmp ecx,ID_ENC_FIRST
    jb family_not_encoding
    cmp ecx,ID_ENC_LAST
    ja family_not_encoding
    sub ecx,ID_ENC_FIRST
    call SetEncodingMode
    jmp wnd_zero
family_not_encoding:
    cmp ecx,ID_EOL_FIRST
    jb family_not_eol
    cmp ecx,ID_EOL_LAST
    ja family_not_eol
    sub ecx,ID_EOL_FIRST
    call SetEolMode
    jmp wnd_zero
family_not_eol:
ENDIF
    cmp ecx,ID_FONT_FIRST
    jb wnd_zero
    cmp ecx,ID_FONT_LAST
    ja wnd_zero
    sub ecx,ID_FONT_FIRST
    lea rax,FontPoints
    mov eax,dword ptr [rax+rcx*4]
    mov g_font_pt,eax
    call UpdateFont
    jmp wnd_zero

wnd_command_found:
    movsxd r10,dword ptr [r11+4]
    add r10,r11
    cmp word ptr [r11+2],COMMAND_BRANCH
    je wnd_command_branch
    movsx ecx,word ptr [r11+2]
    call r10
    jmp wnd_zero
wnd_command_branch:
    jmp r10

; Fixed IDs share the same bounded lookup. A row either calls a procedure
; with the original command ID or a constant in ECX, or branches to the
; existing window-message handler. Targets are relative to their own row.
ALIGN 4
WindowCommands LABEL BYTE
    CALL_COMMAND ID_NEW,NewDocument
    CALL_COMMAND ID_OPEN,OpenDocument
    CALL_COMMAND ID_SAVE,SaveCurrent
    CALL_COMMAND ID_SAVE_AS,SaveAsDocument
    BRANCH_COMMAND ID_EXIT,wnd_do_exit
    BRANCH_COMMAND ID_UNDO,wnd_do_undo
    BRANCH_COMMAND ID_CUT,wnd_do_cut
    BRANCH_COMMAND ID_COPY,wnd_do_copy
    BRANCH_COMMAND ID_PASTE,wnd_do_paste
    BRANCH_COMMAND ID_DELETE,wnd_do_delete
    BRANCH_COMMAND ID_SELECT_ALL,wnd_do_select_all
    BRANCH_COMMAND ID_DARK,wnd_do_dark
IFDEF SEARCHPAD
    CALL_COMMAND ID_FIND,ShowSearchBar
    BRANCH_COMMAND ID_FIND_NEXT,wnd_do_find_next
    BRANCH_COMMAND SEARCH_BUTTON_ID,wnd_do_find_next
ENDIF
IFDEF GRANDFATHERPAD
    CALL_COMMAND ID_BOLD,ToggleBold
    CALL_COMMAND ID_TEXT_COLOR,ChooseFormatColor,0
    CALL_COMMAND ID_HIGHLIGHT_COLOR,ChooseFormatColor,TRUE
ENDIF
IFDEF FAMILYPAD
    BRANCH_COMMAND ID_FIND_PREV,wnd_do_find_prev
    BRANCH_COMMAND ID_PASTE_PLAIN,wnd_do_paste_plain
    CALL_COMMAND ID_REPLACE,ShowReplaceBar
    CALL_COMMAND ID_GOTO,ShowGotoBar
    BRANCH_COMMAND ID_REDO,wnd_do_redo
    CALL_COMMAND ID_DATETIME,InsertDateTime
    CALL_COMMAND ID_HIDE_BARS,HideAllBars
    CALL_COMMAND ID_TOPMOST,ToggleTopmost
    CALL_COMMAND ID_WRAP,ToggleWrap
    BRANCH_COMMAND ID_AUTO_INDENT,wnd_do_auto_indent
    CALL_COMMAND ID_SAVE_ALL,SaveAllTabs
    CALL_COMMAND ID_RELOAD,ReloadCurrent
    CALL_COMMAND ID_CLOSE_ALL,CloseAllTabs
    CALL_COMMAND ID_SELECT_LINE,SelectCurrentLine
    CALL_COMMAND ID_DUP_LINE,DuplicateCurrentLine
    CALL_COMMAND ID_DELETE_LINE,DeleteCurrentLine
    CALL_COMMAND ID_UPPER,TransformSelectionCase,TRUE
    CALL_COMMAND ID_LOWER,TransformSelectionCase,0
    CALL_COMMAND ID_INDENT,ChangeIndentation,TRUE
    CALL_COMMAND ID_UNINDENT,ChangeIndentation,0
    CALL_COMMAND ID_TRIM,TrimTrailingWhitespace
    CALL_COMMAND ID_STATS,DocumentStatistics
    CALL_COMMAND ID_COMMENT,ToggleLineComment
    BRANCH_COMMAND TAB_PLUS_ID,wnd_do_new_tab
IFDEF FAMILYCODEPAD
    BRANCH_COMMAND CODE_RUN_BUTTON_ID,wnd_do_code_run
    BRANCH_COMMAND CODE_LANG_BUTTON_ID,wnd_do_language_picker
    CALL_COMMAND CODE_COMMANDS_BUTTON_ID,ShowCommandPalette
    CALL_COMMAND CODE_TERMINAL_BUTTON_ID,OpenCodeTerminal
    BRANCH_COMMAND ID_CODE_RUN,wnd_do_code_run
    CALL_COMMAND ID_CODE_TERMINAL,OpenCodeTerminal
    BRANCH_COMMAND ID_CODE_REFRESH,wnd_do_syntax_refresh
    BRANCH_COMMAND ID_SNIPPET_MAIN,wnd_do_snippet_main
    BRANCH_COMMAND ID_SNIPPET_CLASS,wnd_do_snippet_class
    BRANCH_COMMAND ID_SNIPPET_TRY,wnd_do_snippet_try
    CALL_COMMAND ID_DUP_TAB,DuplicateCurrentTab
    BRANCH_COMMAND ID_CLOSE_OTHERS,wnd_do_close_others
    BRANCH_COMMAND ID_CLOSE_RIGHT,wnd_do_close_right
    BRANCH_COMMAND ID_CLOSE_LEFT,wnd_do_close_left
    CALL_COMMAND ID_COPY_PATH,CopyCurrentPath
    CALL_COMMAND ID_OPEN_FOLDER,OpenCurrentPath,0
    CALL_COMMAND ID_OPEN_DEFAULT,OpenCurrentPath,TRUE
    CALL_COMMAND ID_READ_ONLY,ToggleReadOnly
    CALL_COMMAND ID_REMOVE_BLANK,RemoveBlankLines
    CALL_COMMAND ID_TABS_TO_SPACES,ConvertTabsToSpaces
    CALL_COMMAND ID_SORT_ASC,TransformDocumentLines,0
    CALL_COMMAND ID_SORT_DESC,TransformDocumentLines,1
    CALL_COMMAND ID_REMOVE_DUPLICATES,TransformDocumentLines,2
    CALL_COMMAND ID_SPACES_TO_TABS,ConvertLeadingSpacesToTabs
    CALL_COMMAND ID_SELECT_NEXT_OCC,SelectOccurrence,0
    CALL_COMMAND ID_SELECT_PREV_OCC,SelectOccurrence,1
    CALL_COMMAND ID_COUNT_OCCURRENCES,CountSelectedOccurrences
    CALL_COMMAND ID_REOPEN_CLOSED,ReopenClosedTab
    CALL_COMMAND ID_COPY_FILENAME,CopyCurrentPathPart,0
    CALL_COMMAND ID_COPY_DIRECTORY,CopyCurrentPathPart,1
    CALL_COMMAND ID_REVERSE_LINES,TransformDocumentLines,3
    CALL_COMMAND ID_GUTTER,ToggleGutter
    CALL_COMMAND ID_FULLSCREEN,ToggleFullscreen
    CALL_COMMAND ID_BOOKMARK_TOGGLE,ToggleBookmark
    CALL_COMMAND ID_BOOKMARK_NEXT,GotoBookmark,0
    CALL_COMMAND ID_BOOKMARK_PREV,GotoBookmark,1
    CALL_COMMAND ID_BOOKMARK_CLEAR,ClearBookmarks
    BRANCH_COMMAND ID_SCROLL_UP,wnd_do_scroll_up
    BRANCH_COMMAND ID_SCROLL_DOWN,wnd_do_scroll_down
    CALL_COMMAND ID_INSERT_LINE_BELOW,InsertBlankLine,0
    CALL_COMMAND ID_INSERT_LINE_ABOVE,InsertBlankLine,1
    CALL_COMMAND ID_HIGHLIGHT_OCC,HighlightOccurrences
    CALL_COMMAND ID_CLEAR_HIGHLIGHT,ClearHighlights
    CALL_COMMAND ID_TRIM_ON_SAVE,ToggleTrimOnSave
    CALL_COMMAND ID_SESSION,ToggleSessionRemember
    CALL_COMMAND ID_FIND_IN_FILES,FindInFiles
    CALL_COMMAND ID_OPEN_RESULT,OpenResultLine
    CALL_COMMAND ID_PRINT,PrintDocument
    CALL_COMMAND ID_COMPLETE_WORD,CompleteWord
    CALL_COMMAND ID_TITLE_CASE,TransformSelectionCaseEx,0
    CALL_COMMAND ID_INVERT_CASE,TransformSelectionCaseEx,1
    CALL_COMMAND ID_SENTENCE_CASE,TransformSelectionCaseEx,2
    CALL_COMMAND ID_INSERT_GUID,InsertGuid
    CALL_COMMAND ID_INSERT_FILE_PATH,InsertFilePathText
    CALL_COMMAND ID_INSERT_UNIX_TIME,InsertUnixTimestamp
    CALL_COMMAND ID_CONDENSE_BLANK,CondenseBlankLines
    CALL_COMMAND ID_COPY_LINE_UP,CopyCurrentLine,1
    CALL_COMMAND ID_COPY_LINE_DOWN,CopyCurrentLine,0
    CALL_COMMAND ID_SHUFFLE_LINES,TransformDocumentLines,4
    CALL_COMMAND ID_SORT_CS_ASC,TransformDocumentLines,5
    CALL_COMMAND ID_SORT_CS_DESC,TransformDocumentLines,6
    CALL_COMMAND ID_SORT_NUMERIC,TransformDocumentLines,7
    CALL_COMMAND ID_HASH_SHA256,HashSelection,0
    CALL_COMMAND ID_HASH_MD5,HashSelection,1
    CALL_COMMAND ID_HASH_CRC32,HashSelection,2
    BRANCH_COMMAND ID_B64_ENC,wnd_do_b64_enc
    BRANCH_COMMAND ID_B64_DEC,wnd_do_b64_dec
    BRANCH_COMMAND ID_URL_ENC,wnd_do_url_enc
    BRANCH_COMMAND ID_URL_DEC,wnd_do_url_dec
    BRANCH_COMMAND ID_HTML_ENC,wnd_do_html_enc
    CALL_COMMAND ID_RENAME,RenameCurrentFile
    CALL_COMMAND ID_RECYCLE,RecycleCurrentFile
    CALL_COMMAND ID_EXPORT_RTF,ExportRtf
    CALL_COMMAND ID_NEW_WINDOW,OpenNewWindow
    CALL_COMMAND ID_BACKUP_ON_SAVE,ToggleBackupOnSave
    CALL_COMMAND ID_AUTO_SAVE,ToggleAutoSave
    CALL_COMMAND ID_COMMAND_PALETTE,ShowCommandPalette
    CALL_COMMAND ID_CLIP_RING,ShowClipboardRing
    BRANCH_COMMAND ID_RECENT_CLEAR,wnd_do_recent_clear
ENDIF
    CALL_COMMAND ID_MOVE_LINE_UP,MoveCurrentLine,-1
    CALL_COMMAND ID_MOVE_LINE_DOWN,MoveCurrentLine,1
    CALL_COMMAND ID_JOIN_LINES,JoinCurrentLine
    CALL_COMMAND ID_MATCH_BRACE,MatchBrace
    CALL_COMMAND ID_DELETE_LINE_START,DeleteToLineBoundary,0
    CALL_COMMAND ID_DELETE_LINE_END,DeleteToLineBoundary,TRUE
    BRANCH_COMMAND REPLACE_BUTTON_ID,wnd_do_replace_once
    BRANCH_COMMAND REPLACE_ALL_ID,wnd_do_replace_all
    CALL_COMMAND GOTO_BUTTON_ID,GotoLine
ENDIF
IFDEF FATHERPAD
    BRANCH_COMMAND ID_NEW_TAB,wnd_do_new_tab
    BRANCH_COMMAND ID_CLOSE_TAB,wnd_do_close_tab
    BRANCH_COMMAND ID_NEXT_TAB,wnd_do_next_tab
    BRANCH_COMMAND ID_PREV_TAB,wnd_do_prev_tab
ENDIF
    BRANCH_COMMAND ID_FONT_INC,wnd_font_inc
    BRANCH_COMMAND ID_FONT_DEC,wnd_font_dec
    BRANCH_COMMAND ID_FONT_RESET,wnd_font_reset
WindowCommandsEnd LABEL BYTE

wnd_do_exit:
    mov rcx,qword ptr [rsp+96]
    mov edx,WM_CLOSE
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_undo:
    mov edx,WM_UNDO
    call SendEditorCommand
    jmp wnd_zero
wnd_do_cut:
    mov edx,WM_CUT
    call SendEditorCommand
    jmp wnd_zero
wnd_do_copy:
    mov edx,WM_COPY
    call SendEditorCommand
    jmp wnd_zero
wnd_do_paste:
    mov edx,WM_PASTE
    call SendEditorCommand
    jmp wnd_zero
wnd_do_delete:
    mov edx,WM_CLEAR
    call SendEditorCommand
    jmp wnd_zero
wnd_do_select_all:
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendEditorMessage
    jmp wnd_zero
wnd_do_dark:
IFDEF FAMILYCODEPAD
    ; The legacy dark toggle now flips between the two flagship themes.
    xor ecx,ecx
    cmp g_dark,FALSE
    je short wnd_dark_to_theme
    mov ecx,1
wnd_dark_to_theme:
    call SelectTheme
ELSE
    xor g_dark,TRUE
    call ApplyTheme
ENDIF
    jmp wnd_zero
IFDEF SEARCHPAD
wnd_do_find_next:
IFDEF FAMILYPAD
    xor ecx,ecx
    mov edx,FR_DOWN
    call FindMatch
ELSE
    call FindNextMatch
ENDIF
    jmp wnd_zero
ENDIF
IFDEF FAMILYPAD
wnd_do_find_prev:
    xor ecx,ecx
    xor edx,edx
    call FindMatch
    jmp wnd_zero
wnd_do_paste_plain:
IFDEF FAMILYCODEPAD
    cmp g_read_only,FALSE
    jne wnd_zero
ENDIF
    mov edx,EM_PASTESPECIAL
    mov r8d,CF_UNICODETEXT
    xor r9d,r9d
    call SendEditorMessage
    jmp wnd_zero
wnd_do_redo:
    mov edx,EM_REDO
    call SendEditorCommand
    jmp wnd_zero
wnd_do_auto_indent:
    xor g_auto_indent,TRUE
    mov rcx,g_view_menu
    mov edx,ID_AUTO_INDENT
    mov r8d,MF_BYCOMMAND
    cmp g_auto_indent,FALSE
    je short wnd_auto_indent_uncheck
    or r8d,MF_CHECKED
    jmp short wnd_auto_indent_check
wnd_auto_indent_uncheck:
    or r8d,MF_UNCHECKED
wnd_auto_indent_check:
    call CheckMenuItem
    jmp wnd_zero
wnd_do_replace_once:
IFDEF FAMILYCODEPAD
    cmp g_read_only,FALSE
    jne wnd_zero
ENDIF
    xor ecx,ecx
    call ReplaceOne
    jmp wnd_zero
wnd_do_replace_all:
IFDEF FAMILYCODEPAD
    cmp g_read_only,FALSE
    jne wnd_zero
ENDIF
    call ReplaceAll
    jmp wnd_zero
IFDEF FAMILYCODEPAD
wnd_do_close_others:
    call CloseOtherTabs
    call FocusEditor
    jmp wnd_zero
wnd_do_close_right:
    call CloseTabsToRight
    call FocusEditor
    jmp wnd_zero
wnd_do_close_left:
    call CloseTabsToLeft
    call FocusEditor
    jmp wnd_zero
wnd_do_recent_clear:
    mov g_mru_count,0
    call MruSave
    call MruRebuildMenu
    jmp wnd_zero
wnd_do_scroll_up:
    mov edx,EM_LINESCROLL
    xor r8d,r8d
    mov r9,-1
    call SendEditorMessage
    jmp wnd_zero
wnd_do_scroll_down:
    mov edx,EM_LINESCROLL
    xor r8d,r8d
    mov r9d,1
    call SendEditorMessage
    jmp wnd_zero
wnd_do_b64_enc:
    call Base64Encode
    call FocusEditor
    jmp wnd_zero
wnd_do_b64_dec:
    call Base64Decode
    call FocusEditor
    jmp wnd_zero
wnd_do_url_enc:
    call UrlEncode
    call FocusEditor
    jmp wnd_zero
wnd_do_url_dec:
    call UrlDecode
    call FocusEditor
    jmp wnd_zero
wnd_do_html_enc:
    call HtmlEncode
    call FocusEditor
    jmp wnd_zero
wnd_do_code_run:
    call RunCurrentCode
    call FocusEditor
    jmp wnd_zero
wnd_choose_compiler:
    sub ecx,ID_COMPILER_DEFAULT
    call ChooseCompiler
    jmp wnd_zero
wnd_do_syntax_refresh:
    call HighlightDocument
    call FocusEditor
    jmp wnd_zero
wnd_do_language_picker:
    mov rcx,g_code_lang_button
    lea rdx,[rsp+56]
    call GetWindowRect
    test eax,eax
    jz wnd_zero
    mov rcx,g_language_menu
    mov edx,TPM_RIGHTBUTTON
    mov r8d,dword ptr [rsp+56]      ; anchor under the language button
    mov r9d,dword ptr [rsp+68]
    mov qword ptr [rsp+32],0
    mov rax,g_main
    mov qword ptr [rsp+40],rax
    mov qword ptr [rsp+48],0
    call TrackPopupMenu
    call FocusEditor
    jmp wnd_zero
wnd_do_snippet_main:
    lea rcx,sPythonMainSnippet
    call InsertCodeSnippet
    jmp wnd_zero
wnd_do_snippet_class:
    lea rcx,sPythonClassSnippet
    call InsertCodeSnippet
    jmp wnd_zero
wnd_do_snippet_try:
    lea rcx,sPythonTrySnippet
    call InsertCodeSnippet
    jmp wnd_zero
ENDIF
ENDIF
IFDEF FATHERPAD
wnd_do_new_tab:
    call NewTab
    call FocusEditor
    jmp wnd_zero
wnd_do_close_tab:
    call CloseCurrentTab
    call FocusEditor
    jmp wnd_zero
wnd_do_next_tab:
    cmp g_tab_count,1
    jbe wnd_zero
    mov eax,g_tab_active
    inc eax
    cmp eax,g_tab_count
    jb short wnd_next_index_ready
    xor eax,eax
wnd_next_index_ready:
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,eax
    xor r9d,r9d
    mov dword ptr [rsp+72],eax
    call SendMessageW
    mov ecx,dword ptr [rsp+72]
    call SwitchToTab
    jmp wnd_zero
wnd_do_prev_tab:
    cmp g_tab_count,1
    jbe wnd_zero
    mov eax,g_tab_active
    test eax,eax
    jnz short wnd_prev_decrement
    mov eax,g_tab_count
wnd_prev_decrement:
    dec eax
    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,eax
    xor r9d,r9d
    mov dword ptr [rsp+72],eax
    call SendMessageW
    mov ecx,dword ptr [rsp+72]
    call SwitchToTab
    jmp wnd_zero
ENDIF
wnd_font_inc:
    cmp g_font_pt,32
    jae wnd_zero
    add g_font_pt,2
    call UpdateFont
    jmp wnd_zero
wnd_font_dec:
    cmp g_font_pt,10
    jbe wnd_zero
    sub g_font_pt,2
    call UpdateFont
    jmp wnd_zero
wnd_font_reset:
IFDEF FAMILYCODEPAD
    mov g_font_pt,12
ELSE
    mov g_font_pt,16
ENDIF
IFDEF FAMILYPAD
    mov edx,EM_SETZOOM
    call SendEditorCommand
ENDIF
    call UpdateFont
    jmp wnd_zero

wnd_color_edit:
    mov qword ptr [rsp+88],r8      ; HDC survives the color API calls
IFDEF FAMILYCODEPAD
    mov rcx,r8
    mov edx,g_clr_fg
    call SetTextColor
    mov rcx,qword ptr [rsp+88]
    mov edx,g_clr_bg
    call SetBkColor
    mov rax,g_dark_brush
    jmp wnd_return
ELSE
    cmp g_dark,FALSE
    je short wnd_color_light
    mov rcx,r8
    mov edx,DARK_FOREGROUND
    call SetTextColor
    mov rcx,qword ptr [rsp+88]
    mov edx,DARK_BACKGROUND
    call SetBkColor
    mov rax,g_dark_brush
    jmp wnd_return
wnd_color_light:
ENDIF
    mov ecx,COLOR_WINDOWTEXT
    call GetSysColor
    mov edx,eax
    mov rcx,qword ptr [rsp+88]
    call SetTextColor
    mov ecx,COLOR_WINDOW
    call GetSysColor
    mov edx,eax
    mov rcx,qword ptr [rsp+88]
    call SetBkColor
    mov ecx,COLOR_WINDOW
    call GetSysColorBrush
    jmp wnd_return

IFDEF FATHERPAD
wnd_notify:
IFDEF FAMILYPAD
IFDEF FAMILYCODEPAD
    ; Clickable status parts: Ln/Col opens go-to, chars shows statistics,
    ; and language / line-ending / encoding cycle to their next value.
    mov rax,g_status_bar
    cmp qword ptr [r9+0],rax
    jne wnd_notify_not_status
    cmp dword ptr [r9+16],NM_CLICK
    jne wnd_zero
    mov rax,qword ptr [r9+24]       ; clicked part index
    cmp eax,0
    je wnd_status_goto
    cmp eax,1
    je wnd_status_stats
    cmp eax,2
    je wnd_status_language
    cmp eax,3
    je wnd_status_eol
    cmp eax,4
    je wnd_status_encoding
    jmp wnd_zero
wnd_status_goto:
    call ShowGotoBar
    jmp wnd_zero
wnd_status_stats:
    call DocumentStatistics
    jmp wnd_zero
wnd_status_language:
    mov ecx,g_language
    inc ecx
    cmp ecx,LANG_MAX
    jbe short wnd_status_lang_apply
    xor ecx,ecx
wnd_status_lang_apply:
    call SetLanguageMode
    jmp wnd_zero
wnd_status_eol:
    mov ecx,g_eol
    inc ecx
    cmp ecx,EOL_CR
    jbe short wnd_status_eol_apply
    xor ecx,ecx
wnd_status_eol_apply:
    call SetEolMode
    jmp wnd_zero
wnd_status_encoding:
    mov ecx,g_encoding
    inc ecx
    cmp ecx,ENC_ANSI
    jbe short wnd_status_enc_apply
    xor ecx,ecx
wnd_status_enc_apply:
    call SetEncodingMode
    jmp wnd_zero
wnd_notify_not_status:
ENDIF
    mov rax,g_editor
    cmp qword ptr [r9+0],rax
    jne short wnd_notify_tab
    cmp dword ptr [r9+16],EN_SELCHANGE
    jne wnd_zero
    call StatusRefresh
IFDEF FAMILYCODEPAD
    call GutterRefresh
ENDIF
    jmp wnd_zero
wnd_notify_tab:
ENDIF
    mov rax,g_tab_control
    cmp qword ptr [r9+0],rax
    jne wnd_zero
IFDEF FAMILYPAD
    cmp dword ptr [r9+16],NM_CLICK
    je wnd_notify_tab_click
IFDEF FAMILYCODEPAD
    cmp dword ptr [r9+16],NM_RCLICK
    je wnd_notify_tab_rclick
ENDIF
ENDIF
    cmp dword ptr [r9+16],TCN_SELCHANGE
    jne wnd_zero
    mov rcx,g_tab_control
    mov edx,TCM_GETCURSEL
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    test eax,eax
    js wnd_zero
    mov ecx,eax
    call SwitchToTab
    jmp wnd_zero
IFDEF FAMILYPAD

wnd_notify_tab_click:
    ; NM_CLICK carries only a header for tabs, so hit-test the cursor against
    ; each real item rectangle and reserve its right edge for the close glyph.
    lea rcx,[rsp+72]
    call GetCursorPos
    test eax,eax
    jz wnd_zero
    mov rcx,g_tab_control
    lea rdx,[rsp+72]
    call ScreenToClient
    test eax,eax
    jz wnd_zero
    mov ecx,34
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov dword ptr [rsp+68],eax       ; forgiving close hit width
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMCOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov dword ptr [rsp+64],eax
    mov dword ptr [rsp+60],0
tab_close_hit_loop:
    mov eax,dword ptr [rsp+60]
    cmp eax,dword ptr [rsp+64]
    jae wnd_zero
    mov rcx,g_tab_control
    mov edx,TCM_GETITEMRECT
    mov r8d,eax
    lea r9,[rsp+80]
    call SendMessageW
    test eax,eax
    jz tab_close_hit_next
    mov eax,dword ptr [rsp+72]       ; cursor x
    cmp eax,dword ptr [rsp+80]
    jl short tab_close_hit_next
    cmp eax,dword ptr [rsp+88]
    jge short tab_close_hit_next
    mov ecx,dword ptr [rsp+76]       ; cursor y
    cmp ecx,dword ptr [rsp+84]
    jl short tab_close_hit_next
    cmp ecx,dword ptr [rsp+92]
    jge short tab_close_hit_next
    mov ecx,dword ptr [rsp+88]
    sub ecx,dword ptr [rsp+68]
    cmp eax,ecx
    jl short tab_close_hit_next

    mov rcx,g_tab_control
    mov edx,TCM_SETCURSEL
    mov r8d,dword ptr [rsp+60]
    xor r9d,r9d
    call SendMessageW
    mov ecx,dword ptr [rsp+60]
    call SwitchToTab
    test eax,eax
    jz wnd_zero
    call CloseCurrentTab
    mov rcx,g_tab_control
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
    call FocusEditor
    jmp wnd_zero
tab_close_hit_next:
    inc dword ptr [rsp+60]
    jmp tab_close_hit_loop

IFDEF FAMILYCODEPAD
wnd_notify_tab_rclick:
    call TabContextMenu
    jmp wnd_zero
ENDIF
ENDIF
ENDIF

wnd_close:
IFDEF FATHERPAD
    call MaybeSaveAllTabs
ELSE
    call MaybeSave
ENDIF
    test eax,eax
    jz wnd_zero
    mov rcx,qword ptr [rsp+96]
    call DestroyWindow
    jmp wnd_zero

wnd_destroy:
IFDEF FAMILYCODEPAD
    ; Snapshot the open documents before the tab engine releases them.
    call SaveSessionToIni
    mov rcx,qword ptr [rsp+96]
    call RemoveClipboardFormatListener
    call FreeClipboardRing
ENDIF
IFDEF FATHERPAD
    call FreeAllTabs
ENDIF
IFDEF FAMILYCODEPAD
    mov r8,g_closed_buffer
    test r8,r8
    jz short wnd_destroy_closed_done
    call FreeBuffer
    mov g_closed_buffer,0
wnd_destroy_closed_done:
ENDIF
    mov rax,g_font
    test rax,rax
    jz short wnd_destroy_brush
    mov rcx,rax
    call DeleteObject
    mov g_font,0
wnd_destroy_brush:
    mov rax,g_dark_brush
    test rax,rax
    jz short wnd_destroy_tab_active
    mov rcx,rax
    call DeleteObject
    mov g_dark_brush,0
wnd_destroy_tab_active:
IFDEF FAMILYPAD
    mov rax,g_tab_active_brush
    test rax,rax
    jz short wnd_destroy_tab_inactive
    mov rcx,rax
    call DeleteObject
    mov g_tab_active_brush,0
wnd_destroy_tab_inactive:
    mov rax,g_tab_inactive_brush
    test rax,rax
    jz short wnd_destroy_tab_accent
    mov rcx,rax
    call DeleteObject
    mov g_tab_inactive_brush,0
wnd_destroy_tab_accent:
    mov rax,g_tab_accent_brush
    test rax,rax
IFDEF FAMILYCODEPAD
    jz short wnd_destroy_toolbar_font
ELSE
    jz short wnd_quit
ENDIF
    mov rcx,rax
    call DeleteObject
    mov g_tab_accent_brush,0
IFDEF FAMILYCODEPAD
wnd_destroy_toolbar_font:
    mov rcx,g_toolbar_font
    test rcx,rcx
    jz short wnd_quit
    call DeleteObject
    mov g_toolbar_font,0
ENDIF
ENDIF
wnd_quit:
IFDEF FAMILYCODEPAD
    mov rcx,g_main
    mov edx,GUTTER_TIMER_ID
    call KillTimer
    mov rcx,g_main
    mov edx,AUTOSAVE_TIMER_ID
    call KillTimer
    call SaveIniSettings
ENDIF
    xor ecx,ecx
    call PostQuitMessage
    jmp wnd_zero

wnd_true:
    mov eax,TRUE
    jmp wnd_return
wnd_zero:
    xor eax,eax
wnd_return:
    add rsp,104
    ret
WndProc ENDP

; -----------------------------------------------------------------------------
; CRT-free process entry point
; -----------------------------------------------------------------------------

WinMainCRTStartup PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,112
    .allocstack 112
    .endprolog

    xor ecx,ecx
    call GetModuleHandleW
    mov g_instance,rax
    call GetProcessHeap
    mov g_heap,rax
    call CheckCompilerWorker
    call SetProcessDPIAware
    call ResolveThemes
IFDEF FATHERPAD
    call InitCommonControls
ENDIF
IFDEF GRANDFATHERPAD
    lea rcx,sMsfteditDll
    call LoadLibraryW
    mov g_msftedit_module,rax
    test rax,rax
    jz startup_fail
ENDIF

    mov dword ptr [g_wc+0],80
    mov dword ptr [g_wc+4],CS_HREDRAW or CS_VREDRAW
    lea rax,WndProc
    mov qword ptr [g_wc+8],rax
    mov rax,g_instance
    mov qword ptr [g_wc+24],rax
IFDEF GRANDFATHERPAD
    mov rcx,g_instance
    mov edx,16
    mov r8d,16
    mov r9d,1
    mov qword ptr [rsp+32],1
    lea rax,GrandIconAndMask
    mov qword ptr [rsp+40],rax
    lea rax,GrandIconXorMask
    mov qword ptr [rsp+48],rax
    call CreateIcon
    mov g_custom_icon,rax
    test rax,rax
    jnz short startup_icon_ready
ENDIF
    xor ecx,ecx
    mov edx,IDI_APPLICATION
    call LoadIconW
IFDEF GRANDFATHERPAD
startup_icon_ready:
ENDIF
    mov qword ptr [g_wc+32],rax
    mov qword ptr [g_wc+72],rax
    xor ecx,ecx
    mov edx,IDC_IBEAM
    call LoadCursorW
    mov qword ptr [g_wc+40],rax
    mov qword ptr [g_wc+48],COLOR_WINDOW+1
    lea rax,sClass
    mov qword ptr [g_wc+64],rax
    lea rcx,g_wc
    call RegisterClassExW
    test ax,ax
    jz startup_fail
IFDEF FAMILYCODEPAD
    ; Resolve the INI path and read the stored recent list before any file
    ; opens; otherwise the first MruAdd would rewrite the section with only
    ; the command-line document and discard the saved history.
    call BuildIniPath
    call MruLoad
    ; Second class for the gutter strip: its own paint proc, arrow cursor.
    lea rax,GutterProc
    mov qword ptr [g_wc+8],rax
    xor ecx,ecx
    mov edx,IDC_ARROW
    call LoadCursorW
    mov qword ptr [g_wc+40],rax
    lea rax,sGutterClass
    mov qword ptr [g_wc+64],rax
    lea rcx,g_wc
    call RegisterClassExW
    test ax,ax
    jz startup_fail
    ; Third class: the command-palette popup shell.
    lea rax,PaletteProc
    mov qword ptr [g_wc+8],rax
    xor ecx,ecx
    mov edx,IDC_ARROW
    call LoadCursorW
    mov qword ptr [g_wc+40],rax
    mov qword ptr [g_wc+48],COLOR_BTNFACE+1
    lea rax,sPaletteClass
    mov qword ptr [g_wc+64],rax
    lea rcx,g_wc
    call RegisterClassExW
    test ax,ax
    jz startup_fail
    mov qword ptr [g_wc+48],COLOR_WINDOW+1
ENDIF

    xor ecx,ecx
    lea rdx,sClass
    lea r8,sApp
    mov r9d,WS_OVERLAPPEDWINDOW or WS_CLIPCHILDREN
    mov qword ptr [rsp+32],CW_USEDEFAULT
    mov qword ptr [rsp+40],CW_USEDEFAULT
IFDEF FAMILYCODEPAD
    mov qword ptr [rsp+48],1040
    mov qword ptr [rsp+56],700
ELSE
    mov qword ptr [rsp+48],820
    mov qword ptr [rsp+56],560
ENDIF
    mov qword ptr [rsp+64],NULL
    mov qword ptr [rsp+72],NULL
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],NULL
    call CreateWindowExW
    mov g_main,rax
    test rax,rax
    jz startup_fail

    lea rcx,Accelerators
    mov edx,ACCEL_COUNT
    call CreateAcceleratorTableW
    mov g_accelerators,rax
    mov rcx,g_main
    mov edx,SW_SHOWNORMAL
    call ShowWindow
    mov rcx,g_main
    call UpdateWindow
    call LoadCommandLineFile
IFDEF FAMILYCODEPAD
    call ApplyIniSettings
    call LoadCompiler
ENDIF

message_loop:
    lea rcx,g_msg
    xor edx,edx
    xor r8d,r8d
    xor r9d,r9d
    call GetMessageW
    test eax,eax
    jle shutdown
IFDEF FAMILYPAD
IFDEF FAMILYCODEPAD
    ; The palette is modeless. Leave its keystrokes to its controls, but
    ; continue translating editor shortcuts after a click in the document.
    mov rax,g_palette_wnd
    test rax,rax
    je short message_no_palette
    mov rcx,qword ptr [g_msg]
    cmp rcx,rax
    je short message_palette_input
    cmp rcx,g_palette_edit
    je short message_palette_input
    cmp rcx,g_palette_list
    jne short message_no_palette
message_palette_input:
    lea rcx,g_msg
    call TranslateMessage
    lea rcx,g_msg
    call DispatchMessageW
    jmp message_loop
message_no_palette:
    ; Handle code-oriented character pairing and Ctrl+wheel zoom before the
    ; normal RichEdit message dispatch.
    mov rax,qword ptr [g_msg+0]
    cmp rax,g_editor
    jne short message_editor_special_done
    cmp dword ptr [g_msg+8],WM_CHAR
    jne short message_editor_zoom
    mov ecx,dword ptr [g_msg+16]
    call AutoPairCharacter
    test eax,eax
    jnz message_loop
    jmp short message_editor_special_done
message_editor_zoom:
    cmp dword ptr [g_msg+8],WM_MOUSEWHEEL
    jne short message_editor_special_done
    mov eax,dword ptr [g_msg+16]
    test ax,MK_CONTROL
    jz short message_editor_special_done
    sar eax,16
    test eax,eax
    js short message_editor_zoom_out
    cmp g_font_pt,32
    jae message_loop
    add g_font_pt,2
    call UpdateFont
    jmp message_loop
message_editor_zoom_out:
    cmp g_font_pt,10
    jbe message_loop
    sub g_font_pt,2
    call UpdateFont
    jmp message_loop
message_editor_special_done:
    ; Tab-strip mouse gestures: middle-click closes the tab under the cursor
    ; and double-clicking the empty strip opens a new tab.
    mov rax,qword ptr [g_msg+0]
    cmp rax,g_tab_control
    jne short message_tab_mouse_done
    cmp dword ptr [g_msg+8],WM_MBUTTONDOWN
    je short message_tab_middle
    cmp dword ptr [g_msg+8],WM_LBUTTONDBLCLK
    jne short message_tab_mouse_done
    mov ecx,dword ptr [g_msg+24]
    call TabBarDoubleClick
    jmp message_loop
message_tab_middle:
    mov ecx,dword ptr [g_msg+24]
    call TabBarMiddleClose
    jmp message_loop
message_tab_mouse_done:
ENDIF
    ; Child edit controls are not dialogs, so translate Enter into the
    ; corresponding toolbar action before normal message dispatch.
    cmp dword ptr [g_msg+8],WM_KEYDOWN
    jne message_translate_accel
    cmp qword ptr [g_msg+16],VK_RETURN
    jne message_translate_accel
    mov rax,qword ptr [g_msg+0]
    cmp rax,g_editor
    jne short message_enter_tools
IFDEF FAMILYCODEPAD
    ; Ctrl+Enter belongs to the insert-line accelerators, not auto-indent.
    mov ecx,VK_CONTROL
    call GetKeyState
    test ax,8000h
    jnz message_translate_accel
ENDIF
    call AutoIndentLine
    test eax,eax
    jnz message_loop
    jmp short message_translate_accel
message_enter_tools:
    cmp rax,g_search_editor
    je short message_enter_find
    cmp rax,g_replace_editor
    je short message_enter_replace
    cmp rax,g_goto_editor
    jne short message_translate_accel
    mov r8d,GOTO_BUTTON_ID
    jmp short message_enter_send
message_enter_find:
    mov r8d,SEARCH_BUTTON_ID
    jmp short message_enter_send
message_enter_replace:
    mov r8d,REPLACE_BUTTON_ID
message_enter_send:
    mov rcx,g_main
    mov edx,WM_COMMAND
    xor r9d,r9d
    call SendMessageW
    jmp message_loop
message_translate_accel:
ENDIF
IFDEF FAMILYCODEPAD
    cmp dword ptr [g_msg+8],WM_KEYDOWN
    jne short message_normal_accel
    call ToolbarKey
    test eax,eax
    jnz message_loop
message_normal_accel:
ENDIF
    mov rcx,g_main
    mov rdx,g_accelerators
    lea r8,g_msg
    call TranslateAcceleratorW
    test eax,eax
    jnz message_loop
    lea rcx,g_msg
    call TranslateMessage
    lea rcx,g_msg
    call DispatchMessageW
    jmp message_loop

shutdown:
    mov ebx,dword ptr [g_msg+16]
    mov rax,g_accelerators
    test rax,rax
    jz short shutdown_dwm
    mov rcx,rax
    call DestroyAcceleratorTable
shutdown_dwm:
    mov rax,g_dwm_module
    test rax,rax
    jz short shutdown_theme
    mov rcx,rax
    call FreeLibrary
shutdown_theme:
    mov rax,g_theme_module
    test rax,rax
    jz short shutdown_rich_edit
    mov rcx,rax
    call FreeLibrary
shutdown_rich_edit:
IFDEF GRANDFATHERPAD
    mov rax,g_msftedit_module
    test rax,rax
    jz short shutdown_custom_icon
    mov rcx,rax
    call FreeLibrary
shutdown_custom_icon:
    mov rax,g_custom_icon
    test rax,rax
    jz short shutdown_exit
    mov rcx,rax
    call DestroyIcon
ENDIF
shutdown_exit:
    mov ecx,ebx
    call ExitProcess

startup_fail:
    mov ecx,1
    call ExitProcess
WinMainCRTStartup ENDP

END
