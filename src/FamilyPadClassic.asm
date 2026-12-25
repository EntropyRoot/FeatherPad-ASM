; FeatherPad ASM -- compact native x64 text editor
; Preserved pre-code-editor FamilyPad core. The active FamilyPad entry point
; is the wrapper in FamilyPad.asm, sharing the enhanced assembly core.
; FamilyPad -- standalone pure MASM x64, direct ABI, no CRT/framework.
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
EXTERN GetDC:PROC
EXTERN ReleaseDC:PROC
EXTERN CreateMenu:PROC
EXTERN CreatePopupMenu:PROC
EXTERN AppendMenuW:PROC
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
MB_YESNOCANCEL          EQU 0003h
IDYES                   EQU 6
IDNO                    EQU 7
IDCANCEL                EQU 2

GENERIC_READ            EQU 80000000h
GENERIC_WRITE           EQU 40000000h
FILE_SHARE_READ         EQU 00000001h
CREATE_ALWAYS           EQU 2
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
ID_ENC_FIRST            EQU 1300
ID_ENC_LAST             EQU 1304
ID_EOL_FIRST            EQU 1310
ID_EOL_LAST             EQU 1312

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
WM_DROPFILES            EQU 0233h
VK_RETURN               EQU 0Dh

EM_LINEINDEX            EQU 00BBh
EM_GETLINECOUNT         EQU 00BAh
EM_LINELENGTH           EQU 00C1h
EM_REPLACESEL           EQU 00C2h
EM_EXGETSEL             EQU 0434h
EM_EXLINEFROMCHAR       EQU 0436h
EM_EXSETSEL             EQU 0437h
EM_GETSELTEXT           EQU 043Eh
EM_SETEVENTMASK         EQU 0445h
EM_SETTARGETDEVICE      EQU 0448h
EM_REDO                 EQU 0454h
EM_FINDTEXTEXW          EQU 047Ch
EM_GETTEXTRANGE         EQU 044Bh
EM_SETZOOM              EQU 04E1h
ENM_CHANGE              EQU 00000001h
ENM_SELCHANGE           EQU 00000004h
ENM_DROPFILES           EQU 00100000h
EN_SELCHANGE            EQU 0702h
EN_DROPFILES            EQU 0703h
FR_DOWN                 EQU 1
FR_WHOLEWORD            EQU 2
FR_MATCHCASE            EQU 4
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
; Compile-time UTF-16 string generator. Source text stays readable while the
; binary contains native WCHAR data and performs zero runtime conversion.
; -----------------------------------------------------------------------------

WSTR MACRO symbol:REQ, value:VARARG
symbol LABEL WORD
FORC ch, <value>
    dw '&ch'
ENDM
    dw 0
ENDM

.const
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
sStar                   dw ' ','*',0
sDash                   dw ' ','-',' ',0
IFDEF GRANDFATHERPAD
WSTR sEditClass, RICHEDIT50W
WSTR sMsfteditDll, msftedit.dll
ELSE
WSTR sEditClass, EDIT
ENDIF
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
WSTR sRedo, Redo    Ctrl+Y
WSTR sSaveAll, Save All    Ctrl+Alt+S
WSTR sReload, Reload from Disk    Ctrl+Shift+R
WSTR sCloseAll, Close All Tabs    Ctrl+Shift+W
WSTR sFindItem, Find...    Ctrl+F
WSTR sFindNextItem, Find next    F3
WSTR sReplaceItem, Replace...    Ctrl+H
WSTR sGotoItem, Go to line...    Ctrl+G
WSTR sDateTimeItem, Insert date and time    F5
WSTR sSelectLine, Select Current Line    Ctrl+Shift+L
WSTR sDuplicateLine, Duplicate Current Line    Ctrl+Shift+D
WSTR sDeleteLine, Delete Current Line    Ctrl+L
WSTR sUppercase, UPPERCASE Selection    Ctrl+Shift+U
WSTR sLowercase, lowercase Selection    Ctrl+U
WSTR sIndent, Indent Selected Lines
WSTR sUnindent, Unindent Selected Lines
WSTR sTrim, Trim Trailing Spaces
WSTR sStats, Document Statistics    Ctrl+Shift+C
WSTR sComment, Toggle Line Comment    Ctrl+Q
WSTR sMoveLineUp, Move Current Line Up    Alt+Up
WSTR sMoveLineDown, Move Current Line Down    Alt+Down
WSTR sJoinLines, Join with Next Line    Ctrl+J
WSTR sMatchBrace, Go to Matching Brace    Ctrl+M
WSTR sDeleteLineStart, Delete to Line Start    Ctrl+Shift+Backspace
WSTR sDeleteLineEnd, Delete to Line End    Ctrl+Shift+Delete
WSTR sWrapItem, Word wrap
WSTR sTopmostItem, Always on top
WSTR sAutoIndentItem, Auto-indent
WSTR sEncUtf8, UTF-8
WSTR sEncUtf8Bom, UTF-8 with BOM
WSTR sEncUtf16Le, UTF-16 LE
WSTR sEncUtf16Be, UTF-16 BE
WSTR sEncAnsi, ANSI
WSTR sEolCrlf, Windows (CRLF)
WSTR sEolLf, Unix (LF)
WSTR sEolCr, Classic Mac (CR)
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

ALIGN 8
EolNames  dq sStatCrlf, sStatLf, sStatCr
EncNames  dq sEncUtf8, sEncUtf8Bom, sEncUtf16Le, sEncUtf16Be, sEncAnsi

; Menu construction is table-driven: 16 bytes per row instead of a straight-
; line AppendMenuW sequence. Slots: 0 main, 1 File, 2 Edit, 3 View, 4 Font,
; 5 Format, 6 Encoding, 7 Line endings. child 0FFh appends a command row;
; any other child appends that slot as a popup.
MROW MACRO tgt:REQ, child:REQ, idv:REQ, flg:REQ, strp:REQ
    db tgt, child
    dw idv
    dd flg
    dq strp
ENDM

ALIGN 8
MenuRows LABEL BYTE
    MROW 1,0FFh,ID_NEW,MF_STRING,sNew
    MROW 1,0FFh,ID_NEW_TAB,MF_STRING,sNewTab
    MROW 1,0FFh,ID_CLOSE_TAB,MF_STRING,sCloseTab
    MROW 1,0FFh,ID_CLOSE_ALL,MF_STRING,sCloseAll
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,0FFh,ID_OPEN,MF_STRING,sOpen
    MROW 1,0FFh,ID_SAVE,MF_STRING,sSave
    MROW 1,0FFh,ID_SAVE_AS,MF_STRING,sSaveAs
    MROW 1,0FFh,ID_SAVE_ALL,MF_STRING,sSaveAll
    MROW 1,0FFh,ID_RELOAD,MF_STRING,sReload
    MROW 1,0FFh,0,MF_SEPARATOR,0
    MROW 1,0FFh,ID_EXIT,MF_STRING,sExit
    MROW 2,0FFh,ID_UNDO,MF_STRING,sUndo
    MROW 2,0FFh,ID_REDO,MF_STRING,sRedo
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_CUT,MF_STRING,sCut
    MROW 2,0FFh,ID_COPY,MF_STRING,sCopy
    MROW 2,0FFh,ID_PASTE,MF_STRING,sPaste
    MROW 2,0FFh,ID_DELETE,MF_STRING,sDelete
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_SELECT_ALL,MF_STRING,sSelectAll
    MROW 2,0FFh,ID_SELECT_LINE,MF_STRING,sSelectLine
    MROW 2,0FFh,ID_DUP_LINE,MF_STRING,sDuplicateLine
    MROW 2,0FFh,ID_DELETE_LINE,MF_STRING,sDeleteLine
    MROW 2,0FFh,ID_MOVE_LINE_UP,MF_STRING,sMoveLineUp
    MROW 2,0FFh,ID_MOVE_LINE_DOWN,MF_STRING,sMoveLineDown
    MROW 2,0FFh,ID_JOIN_LINES,MF_STRING,sJoinLines
    MROW 2,0FFh,ID_DELETE_LINE_START,MF_STRING,sDeleteLineStart
    MROW 2,0FFh,ID_DELETE_LINE_END,MF_STRING,sDeleteLineEnd
    MROW 2,0FFh,ID_MATCH_BRACE,MF_STRING,sMatchBrace
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_FIND,MF_STRING,sFindItem
    MROW 2,0FFh,ID_FIND_NEXT,MF_STRING,sFindNextItem
    MROW 2,0FFh,ID_REPLACE,MF_STRING,sReplaceItem
    MROW 2,0FFh,ID_GOTO,MF_STRING,sGotoItem
    MROW 2,0FFh,0,MF_SEPARATOR,0
    MROW 2,0FFh,ID_INDENT,MF_STRING,sIndent
    MROW 2,0FFh,ID_UNINDENT,MF_STRING,sUnindent
    MROW 2,0FFh,ID_COMMENT,MF_STRING,sComment
    MROW 2,0FFh,ID_UPPER,MF_STRING,sUppercase
    MROW 2,0FFh,ID_LOWER,MF_STRING,sLowercase
    MROW 2,0FFh,ID_TRIM,MF_STRING,sTrim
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
    MROW 3,0FFh,ID_TOPMOST,MF_STRING,sTopmostItem
    MROW 3,0FFh,0,MF_SEPARATOR,0
    MROW 3,4,0,MF_POPUP,sFontSize
    MROW 0,1,0,MF_POPUP,sFile
    MROW 0,2,0,MF_POPUP,sEdit
    MROW 0,5,0,MF_POPUP,sFormat
    MROW 0,6,0,MF_POPUP,sEncodingMenu
    MROW 0,3,0,MF_POPUP,sView
MENU_ROW_COUNT EQU ($-MenuRows)/16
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
WSTR sFontFace, Segoe UI
WSTR sDarkTheme, DarkMode_Explorer
WSTR sLightTheme, Explorer
WSTR sDwmDll, dwmapi.dll
WSTR sUxThemeDll, uxtheme.dll
WSTR sPrompt, Save changes to this document?
WSTR sOpenError, Could not open or decode the text file.
WSTR sSaveError, Could not save the text file safely.
WSTR sTooLarge, This file is too large for the compact editor.
IFDEF GRANDFATHERPAD
WSTR sDefaultExt, rtf
ELSE
WSTR sDefaultExt, txt
ENDIF
sTempFormat dw '%','s','.','~','f','p','-','%','0','8','X','.','t','m','p',0
sEmpty                  dw 0

; OPENFILENAME filter: each pair is terminated separately, then double-NUL.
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
; FamilyPad draws a small heart; inversion keeps it visible on either theme.
GrandIconXorMask        db 00h,00h,00h,00h, 0Eh,70h,00h,00h
                        db 1Fh,0F8h,00h,00h, 3Fh,0FCh,00h,00h
                        db 3Fh,0FCh,00h,00h, 3Fh,0FCh,00h,00h
                        db 1Fh,0F8h,00h,00h, 0Fh,0F0h,00h,00h
                        db 07h,0E0h,00h,00h, 03h,0C0h,00h,00h
                        db 01h,80h,00h,00h, 00h,00h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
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
ACCEL_COUNT EQU 40
ELSE
ACCEL_COUNT EQU 19
ENDIF
ELSE
ACCEL_COUNT EQU 18
ENDIF
ELSE
ACCEL_COUNT EQU 16
ENDIF
ELSE
ACCEL_COUNT EQU 12
ENDIF

.data
g_dark                  dd TRUE
g_dirty                 dd FALSE
g_suppress              dd FALSE
g_font_pt               dd 16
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
ENDIF
ALIGN 8
g_instance              dq 0
g_heap                  dq 0
g_main                  dq 0
g_editor                dq 0
g_font                   dq 0
g_dark_brush             dq 0
g_menu                   dq 0
g_file_menu              dq 0
g_edit_menu              dq 0
g_view_menu              dq 0
g_font_menu              dq 0
IFDEF GRANDFATHERPAD
g_format_menu            dq 0
g_msftedit_module        dq 0
g_custom_icon            dq 0
ENDIF
g_accelerators           dq 0
g_dwm_module             dq 0
g_theme_module           dq 0
g_dwm_function           dq 0
g_theme_function         dq 0
g_data_ptr               dq 0
IFDEF FATHERPAD
g_tab_control            dq 0
ENDIF
IFDEF SEARCHPAD
g_search_editor          dq 0
g_search_button          dq 0
ENDIF
IFDEF FAMILYPAD
; Contiguous so theming and font propagation can loop over the block.
g_family_ctrls    LABEL QWORD
g_replace_editor         dq 0
g_replace_button         dq 0
g_replace_all_button     dq 0
g_goto_editor            dq 0
g_goto_button            dq 0
g_case_button            dq 0
g_word_button            dq 0
g_tab_plus_button        dq 0
FAMILY_CTRL_COUNT EQU 8
g_status_bar             dq 0
g_tab_active_brush       dq 0
g_tab_inactive_brush     dq 0
g_tab_accent_brush       dq 0
g_encoding_menu          dq 0
g_eol_menu               dq 0
g_file_time              dq 0
ENDIF

.data?
ALIGN 8
g_wc                    db 80 dup(?)
g_msg                   db 48 dup(?)
g_ofn                   db 152 dup(?)
g_file_size             dq ?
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
g_menu_slots            dq 8 dup(?)
g_tab_filetime          dq MAX_TABS dup(?)
g_tab_encoding          dd MAX_TABS dup(?)
g_tab_eol               dd MAX_TABS dup(?)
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
g_sb_edges              dd 4 dup(?)
ENDIF

.code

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
IFDEF GRANDFATHERPAD
    cmp g_dark,FALSE
    je short apply_rich_light_background
    mov r9d,DARK_BACKGROUND
    jmp short apply_rich_background
apply_rich_light_background:
    mov ecx,COLOR_WINDOW
    call GetSysColor
    mov r9d,eax
apply_rich_background:
    mov rcx,g_editor
    mov edx,EM_SETBKGNDCOLOR
    xor r8d,r8d
    call SendMessageW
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
    mov rcx,g_main
    call DrawMenuBar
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
    mov rcx,g_editor
    mov edx,WM_SETFONT
    mov r8,rsi
    mov r9d,TRUE
    call SendMessageW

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
    mov rcx,g_heap
    xor edx,edx
    mov r8,r11
    call HeapAlloc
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
    mov rcx,g_editor
    mov edx,EM_STREAMOUT
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendMessageW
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
ENDIF
    mov qword ptr [g_stream_state+0],0 ; ownership transferred to the tab
    test r8,r8
    jz short capture_rich_path
    mov rcx,g_heap
    xor edx,edx
    call HeapFree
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
    mov rcx,g_heap
    xor edx,edx
    call HeapFree
    mov qword ptr [g_stream_state+0],0
capture_rich_report:
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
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
    mov rcx,g_editor
    mov edx,EM_GETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendMessageW
    mov eax,dword ptr [g_charformat+8]
    and eax,CFE_BOLD
    xor eax,CFE_BOLD
    mov dword ptr [g_charformat+4],CFM_BOLD
    mov dword ptr [g_charformat+8],eax
    mov rcx,g_editor
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendMessageW
    call MarkRichDirty
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_SETCHARFORMAT
    mov r8d,SCF_SELECTION
    lea r9,g_charformat
    call SendMessageW
    call MarkRichDirty
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    mov ebx,dword ptr [rsp+48]      ; cpMin
    mov esi,dword ptr [rsp+52]      ; cpMax
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendMessageW
    mov edi,eax                     ; zero-based line
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    xor edx,edx
    mov r8d,edi
    mov r9d,ebx
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+40]
    call SendMessageW
    mov eax,dword ptr [rsp+44]
    sub eax,dword ptr [rsp+40]
    jle search_seed_done
    cmp eax,255
    ja search_seed_done
    mov ebx,eax
    mov rcx,g_editor
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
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
    mov rcx,g_editor
    call SetFocus
    add rsp,40
    ret
HideAllBars ENDP

FindNextMatch PROC FRAME                ; ecx = TRUE keeps focus where it is
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    sub rsp,72
    .allocstack 72
    .endprolog

    mov ebx,ecx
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
    mov esi,FR_DOWN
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    mov eax,dword ptr [rsp+52]
    mov dword ptr [g_findtextex+0],eax
    mov dword ptr [g_findtextex+4],-1
    lea rax,g_find_text
    mov qword ptr [g_findtextex+8],rax
    mov rcx,g_editor
    mov edx,EM_FINDTEXTEXW
    mov r8,rsi
    lea r9,g_findtextex
    call SendMessageW
    cmp eax,-1
    jne find_family_select
    cmp dword ptr [rsp+52],0
    je find_family_missing          ; the whole document was already searched
    mov dword ptr [g_findtextex+0],0
    mov dword ptr [g_findtextex+4],-1
    mov rcx,g_editor
    mov edx,EM_FINDTEXTEXW
    mov r8,rsi
    lea r9,g_findtextex
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_findtextex+16
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_SCROLLCARET
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    test ebx,ebx
    jnz find_family_refresh
    mov rcx,g_editor
    call SetFocus
find_family_refresh:
    call StatusRefresh
    mov eax,TRUE
find_family_done:
    add rsp,72
    pop rsi
    pop rbx
    ret
FindNextMatch ENDP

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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    mov eax,dword ptr [rsp+52]
    sub eax,dword ptr [rsp+48]
    cmp eax,ebx
    jne replace_seek_next
    mov rcx,g_editor
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    lea r9,[rsp+64]
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_replace_text
    call SendMessageW
replace_seek_next:
    mov ecx,edi
    call FindNextMatch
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
    mov rcx,g_editor
    mov edx,WM_SETREDRAW
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    xor r12d,r12d                   ; scan position
    xor r13d,r13d                   ; replacement count
replace_all_loop:
    mov dword ptr [g_findtextex+0],r12d
    mov dword ptr [g_findtextex+4],-1
    lea rax,g_find_text
    mov qword ptr [g_findtextex+8],rax
    mov rcx,g_editor
    mov edx,EM_FINDTEXTEXW
    mov r8,rdi
    lea r9,g_findtextex
    call SendMessageW
    cmp eax,-1
    je replace_all_finish
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_findtextex+16
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_replace_text
    call SendMessageW
    mov r12d,dword ptr [g_findtextex+16]
    add r12d,esi
    inc r13d
    jmp replace_all_loop
replace_all_finish:
    mov rcx,g_editor
    mov edx,WM_SETREDRAW
    mov r8d,TRUE
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_GETLINECOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    cmp ebx,eax
    jb goto_line_ok
    mov ebx,eax
    dec ebx
goto_line_ok:
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    test eax,eax
    jns goto_have_char
    xor eax,eax
goto_have_char:
    mov rcx,g_editor
    mov edx,EM_SETSEL
    mov r8d,eax
    mov r9d,eax
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_SCROLLCARET
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov g_goto_visible,FALSE
    mov rcx,g_goto_editor
    mov edx,SW_HIDE
    call ShowWindow
    mov rcx,g_goto_button
    mov edx,SW_HIDE
    call ShowWindow
    call FamilyRelayout
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,[rsp+72]
    call SendMessageW
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    mov r9d,dword ptr [rsp+48]
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendMessageW
    mov dword ptr [rsp+64],eax       ; line index
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    mov dword ptr [rsp+56],eax       ; line start
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    add eax,dword ptr [rsp+56]
    mov dword ptr [rsp+60],eax       ; content end
    mov eax,dword ptr [rsp+64]
    inc eax
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    mov r12,rax
    test rax,rax
    jz duplicate_memory_error
    mov dword ptr [g_textrange+0],ebx
    mov dword ptr [g_textrange+4],esi
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov r9,r12
    cmp esi,edi
    jne short duplicate_capture
    mov word ptr [r12+0],13
    mov word ptr [r12+2],10
    lea r9,[r12+4]
duplicate_capture:
    mov rcx,g_editor
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    call SendMessageW
    mov dword ptr [g_textrange+0],esi
    mov dword ptr [g_textrange+4],esi
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,r12
    call SendMessageW
    jmp short duplicate_free
duplicate_memory_error:
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
    jmp short duplicate_done
duplicate_free:
    mov rcx,g_heap
    xor edx,edx
    mov r8,r12
    call HeapFree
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
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov esi,dword ptr [g_textrange+4]
    sub esi,dword ptr [g_textrange+0]
    jle transform_case_beep
    mov eax,esi
    mov r8,rax
    shl r8,2
    add r8,4
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz transform_case_memory
    mov rcx,g_editor
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    mov r9,rdi
    call SendMessageW
    mov edx,eax
    mov rcx,rdi
    test ebx,ebx
    jz short transform_lower
    call CharUpperBuffW
    jmp short transform_apply
transform_lower:
    call CharLowerBuffW
transform_apply:
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,rdi
    call SendMessageW
    mov rcx,g_heap
    xor edx,edx
    mov r8,rdi
    call HeapFree
    call StatusRefresh
    jmp short transform_case_done
transform_case_memory:
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov ebx,dword ptr [g_textrange+0]
    mov esi,dword ptr [g_textrange+4]
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendMessageW
    mov ebx,eax                     ; first line
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,esi
    call SendMessageW
    mov edi,eax                     ; last line
    cmp esi,dword ptr [g_textrange+0]
    je short indentation_loop
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendMessageW
    cmp eax,esi
    jne short indentation_loop
    dec edi                         ; selection ends at start of the next line
indentation_loop:
    cmp edi,ebx
    jl indentation_done
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendMessageW
    mov esi,eax                     ; current line start
    test r12d,r12d
    jz indentation_remove
    mov dword ptr [g_textrange+0],esi
    mov dword ptr [g_textrange+4],esi
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sTabChar
    call SendMessageW
    jmp indentation_next
indentation_remove:
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,esi
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendMessageW
indentation_next:
    dec edi
    jmp indentation_loop
indentation_done:
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,dword ptr [rsp+48]
    xor r9d,r9d
    call SendMessageW
    mov dword ptr [rsp+40],eax
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    cmp eax,2
    jb short comment_probe_plain
    cmp word ptr [r10+rcx*2],'/'
    jne short comment_probe_plain
    cmp word ptr [r10+rcx*2+2],'/'
    jne short comment_probe_plain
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov ebx,dword ptr [g_textrange+0]
    mov esi,dword ptr [g_textrange+4]
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendMessageW
    mov ebx,eax
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,esi
    call SendMessageW
    mov edi,eax
    cmp esi,dword ptr [g_textrange+0]
    je short comment_first_pass
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,edi
    xor r9d,r9d
    call SendMessageW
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
    add eax,2
    lea r10,g_indent_source
    cmp word ptr [r10+r13*2+4],' '
    jne short comment_remove_range
    inc eax
comment_remove_range:
    mov dword ptr [g_textrange+4],eax
comment_insert:
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    test r12d,r12d
    jnz short comment_replace
    lea r9,sCommentPrefix
comment_replace:
    call SendMessageW
comment_apply_next:
    dec esi
    jmp comment_apply_loop
comment_apply_done:
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    mov r9d,dword ptr [rsp+48]
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendMessageW
    mov dword ptr [rsp+56],eax       ; current line
    inc eax
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    test eax,eax
    js join_line_beep
    mov dword ptr [rsp+64],eax       ; next line start
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,dword ptr [rsp+56]
    xor r9d,r9d
    call SendMessageW
    mov dword ptr [rsp+60],eax       ; current line start
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    add eax,dword ptr [rsp+60]
    mov r8d,eax                      ; current content end
    mov r9d,dword ptr [rsp+64]
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    mov rcx,g_editor
    mov edx,WM_CLEAR
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sSingleSpace
    call SendMessageW
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,[rsp+48]
    call SendMessageW
    mov esi,dword ptr [rsp+48]
    mov r9d,esi
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    mov dword ptr [rsp+52],eax       ; current line start
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendMessageW
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_SCROLLCARET
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov r9d,dword ptr [g_textrange+0]
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    call SendMessageW
    mov r14d,eax                     ; current / first line
    mov rcx,g_editor
    mov edx,EM_GETLINECOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,r14d
    xor r9d,r9d
    call SendMessageW
    mov ebx,eax                      ; first start
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    mov esi,eax                      ; first content length
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,r15d
    xor r9d,r9d
    call SendMessageW
    mov edi,eax                      ; second start
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
    mov r12d,eax                     ; second content length
    mov eax,r15d
    inc eax
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    mov r14,rax
    test rax,rax
    jz move_line_memory_error

    ; Compose second + CRLF + first (+ CRLF when the range had a tail break).
    mov eax,edi
    add eax,r12d
    mov r8d,edi
    mov r9d,eax
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    mov r9,r14
    call SendMessageW
    mov dword ptr [rsp+32],eax       ; second line's actual character count
    mov r15d,eax
    mov word ptr [r14+r15*2],13
    mov word ptr [r14+r15*2+2],10
    add r15d,2
    mov eax,ebx
    add eax,esi
    mov r8d,ebx
    mov r9d,eax
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    lea r9,[r14+r15*2]
    mov rcx,g_editor
    mov edx,EM_GETSELTEXT
    xor r8d,r8d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    mov r9,r14
    call SendMessageW

    mov eax,ebx
    cmp dword ptr [rsp+40],0
    jl short move_line_caret_ready
    add eax,dword ptr [rsp+32]
    inc eax                          ; internal RichEdit newline is one CP
move_line_caret_ready:
    mov r8d,eax
    mov r9d,eax
    mov rcx,g_editor
    mov edx,EM_SETSEL
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_SCROLLCARET
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_heap
    xor edx,edx
    mov r8,r14
    call HeapFree
    mov rcx,g_editor
    call SetFocus
    call StatusRefresh
    jmp short move_line_done
move_line_memory_error:
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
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
    mov rcx,g_editor
    mov edx,EM_GETLINECOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov ebx,eax
    dec ebx
trim_line_loop:
    test ebx,ebx
    js trim_lines_done
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,ebx
    xor r9d,r9d
    call SendMessageW
    mov edi,eax
    mov rcx,g_editor
    mov edx,EM_LINELENGTH
    mov r8d,edi
    xor r9d,r9d
    call SendMessageW
    mov r12d,eax
    test eax,eax
    jz trim_line_next
    inc eax
    mov r8d,eax
    shl r8,1
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    mov rsi,rax
    test rax,rax
    jz trim_memory_error
    mov dword ptr [g_textrange+0],edi
    mov eax,r12d
    add eax,edi
    mov dword ptr [g_textrange+4],eax
    mov qword ptr [g_textrange+8],rsi
    mov rcx,g_editor
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_EXSETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,sEmpty
    call SendMessageW
trim_free_line:
    mov rcx,g_heap
    xor edx,edx
    mov r8,rsi
    call HeapFree
trim_line_next:
    dec ebx
    jmp trim_line_loop
trim_memory_error:
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
trim_lines_done:
    lea rcx,g_status_line
    lea rdx,sTrimmedFmt
    mov r8d,r13d
    call wsprintfW
    xor ecx,ecx
    lea rdx,g_status_line
    call StatusSetPart
    mov rcx,g_editor
    call SetFocus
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
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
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
    mov rcx,g_editor
    mov edx,EM_GETLINECOUNT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov r13d,eax
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_heap
    xor edx,edx
    mov r8,rsi
    call HeapFree
    jmp short stats_done
stats_memory_error:
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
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
    mov rcx,g_editor
    mov edx,EM_EXGETSEL
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
    mov ebx,dword ptr [g_textrange+0]
    mov rcx,g_editor
    mov edx,EM_EXLINEFROMCHAR
    xor r8d,r8d
    mov r9d,ebx
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_LINEINDEX
    mov r8d,eax
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_GETTEXTRANGE
    xor r8d,r8d
    lea r9,g_textrange
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_REPLACESEL
    mov r8d,TRUE
    lea r9,g_indent_insert
    call SendMessageW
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
    mov rcx,g_main
    lea rdx,sNoFilePath
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONWARNING
    call MessageBoxW
    xor eax,eax
    jmp short reload_done
reload_have_path:
    cmp g_dirty,FALSE
    je short reload_apply
    mov rcx,g_main
    lea rdx,sReloadCurrentPrompt
    lea r8,sApp
    mov r9d,MB_YESNO or MB_ICONWARNING
    call MessageBoxW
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
    mov rcx,g_main
    lea rdx,sReloadPrompt
    lea r8,sApp
    mov r9d,MB_YESNO or MB_ICONWARNING
    call MessageBoxW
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
    mov r9d,DARK_BACKGROUND
    cmp g_dark,FALSE
    jne family_theme_bk
    mov r9d,CLR_DEFAULT
family_theme_bk:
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
    cmp g_dark,FALSE
    je family_theme_autocolor
    mov dword ptr [g_charformat+20],DARK_FOREGROUND
    jmp family_theme_apply
family_theme_autocolor:
    mov dword ptr [g_charformat+8],CFE_AUTOCOLOR
family_theme_apply:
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
    mov r8,g_font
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
    cmp esi,8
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

    lea rbx,MenuRows
    mov esi,MENU_ROW_COUNT
family_menu_row:
    movzx eax,byte ptr [rbx]
    lea rcx,g_menu_slots
    mov rcx,qword ptr [rcx+rax*8]
    mov edx,dword ptr [rbx+4]
    movzx eax,byte ptr [rbx+1]
    cmp al,0FFh
    je family_menu_command
    lea r8,g_menu_slots
    mov r8,qword ptr [r8+rax*8]
    jmp family_menu_append
family_menu_command:
    movzx r8d,word ptr [rbx+2]
family_menu_append:
    mov r9,qword ptr [rbx+8]
    call AppendMenuW
    add rbx,16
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
    mov rcx,g_heap
    xor edx,edx
    call HeapFree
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
    je short sync_meta_done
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
    mov rcx,g_heap
    xor edx,edx
    mov r8d,eax
    inc r8
    shl r8,1
    call HeapAlloc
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
    mov rcx,g_heap
    xor edx,edx
    call HeapFree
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
    mov rcx,g_main
    lea rdx,sMemoryError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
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
    mov rcx,g_editor
    mov edx,EM_STREAMIN
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendMessageW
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
    call UpdateEncodingMenu
    call UpdateEolMenu
    call StatusRefresh
ENDIF
    call UpdateTitle
    call UpdateTabLabel
    mov rcx,g_editor
    mov edx,EM_SETSEL
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_main
    lea rdx,sTabLimit
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONWARNING
    call MessageBoxW
new_tab_failure:
    xor eax,eax
new_tab_done:
    add rsp,32
    pop rbx
    ret
NewTab ENDP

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
    mov rcx,g_heap
    xor edx,edx
    call HeapFree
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
    mov rcx,g_heap
    xor edx,edx
    mov r8d,eax
    inc r8
    shl r8,1
    call HeapAlloc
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
    mov rcx,g_heap
    xor edx,edx
    mov r8d,eax
    inc r8
    shl r8,1
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz find_done
    mov rcx,g_editor
    mov rdx,rdi
    mov r8d,g_search_document_chars
    inc r8d
    call GetWindowTextW

    mov rcx,g_editor
    mov edx,EM_GETSEL
    lea r8,g_selection_start
    lea r9,g_selection_end
    call SendMessageW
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
    mov rcx,g_editor
    mov edx,EM_SCROLLCARET
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_editor
    call SetFocus
    mov dword ptr [rsp+64],TRUE
    jmp short find_done
find_show_bar:
    call ShowSearchBar
find_done:
    test rdi,rdi
    jz short find_free_query
    mov rcx,g_heap
    xor edx,edx
    mov r8,rdi
    call HeapFree
find_free_query:
    test rsi,rsi
    jz short find_return
    mov rcx,g_heap
    xor edx,edx
    mov r8,rsi
    call HeapFree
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
    mov qword ptr [g_ofn+24],rax
    mov dword ptr [g_ofn+44],1
    lea rax,g_dialog_path
    mov qword ptr [g_ofn+48],rax
    mov dword ptr [g_ofn+56],260
    lea rax,sDefaultExt
    mov qword ptr [g_ofn+104],rax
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

    mov rcx,g_heap
    xor edx,edx
    mov r8d,dword ptr g_file_size
    add r8,2
    call HeapAlloc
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
    mov rcx,g_heap
    xor edx,edx
    mov r8d,eax
    inc r8
    shl r8,1
    call HeapAlloc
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
    mov rcx,g_editor
    mov edx,EM_STREAMIN
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendMessageW
    mov g_suppress,FALSE
    cmp dword ptr [g_editstream+8],0
    jne load_fail
ENDIF

load_document_ready:
    mov rcx,g_editor
    mov edx,EM_SETSEL
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    lea rax,g_path
    cmp rbx,rax
    je short load_path_copied
    lea rcx,g_path
    mov rdx,rbx
    call lstrcpyW
load_path_copied:
    mov g_dirty,FALSE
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
    mov rcx,g_heap
    xor edx,edx
    call HeapFree
load_free_bytes:
    test rdi,rdi
    jz short load_report
    mov rcx,g_heap
    xor edx,edx
    mov r8,rdi
    call HeapFree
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

SavePath PROC FRAME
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
    xor esi,esi                     ; UTF-16 buffer
    xor edi,edi                     ; UTF-8 buffer
    mov qword ptr [rsp+64],INVALID_HANDLE_VALUE
    mov dword ptr [rsp+72],FALSE    ; result
    mov dword ptr [rsp+76],FALSE    ; report failure
    mov word ptr g_temp_path,0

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
    mov rcx,g_heap
    xor edx,edx
    mov r8d,eax
    inc r8
    shl r8,1
    call HeapAlloc
    mov rsi,rax
    test rax,rax
    jz save_fail
    mov rcx,g_editor
    mov rdx,rsi
    mov r8d,g_char_count
    inc r8d
    call GetWindowTextW

IFDEF FAMILYPAD
    ; Normalize line endings in place first. RichEdit emits CRLF pairs; the
    ; Unix and classic Mac modes drop one character of every pair.
    cmp g_eol,EOL_CRLF
    je family_eol_done
    mov r10,rsi                     ; read cursor
    mov r11,rsi                     ; write cursor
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
    je family_save_utf16le
    cmp g_encoding,ENC_UTF16_BE
    je family_save_utf16be
    cmp g_char_count,0
    je save_encoded
    cmp g_encoding,ENC_ANSI
    je family_save_ansi

    ; UTF-8, optionally prefixed with a BOM.
    mov ecx,CP_UTF8
    xor edx,edx
    mov r8,rsi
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
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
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
    mov r8,rsi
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

family_save_utf16le:
    ; BOM plus the raw UTF-16 payload; no conversion pass at all.
    mov eax,g_char_count
    lea r8,[rax*2+2]
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz save_fail
    mov word ptr [rdi],0FEFFh       ; file bytes FF FE
    mov r10,rsi
    lea r11,[rdi+2]
    mov ecx,g_char_count
family_utf16le_copy:
    test ecx,ecx
    jz family_utf16le_done
    movzx eax,word ptr [r10]
    mov word ptr [r11],ax
    add r10,2
    add r11,2
    dec ecx
    jmp family_utf16le_copy
family_utf16le_done:
    mov eax,g_char_count
    add eax,eax
    add eax,2
    mov g_data_size,eax
    jmp save_make_temp

family_save_utf16be:
    mov eax,g_char_count
    lea r8,[rax*2+2]
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz save_fail
    mov word ptr [rdi],0FFFEh       ; file bytes FE FF
    mov r10,rsi
    lea r11,[rdi+2]
    mov ecx,g_char_count
family_utf16be_copy:
    test ecx,ecx
    jz family_utf16be_done
    movzx eax,word ptr [r10]
    rol ax,8
    mov word ptr [r11],ax
    add r10,2
    add r11,2
    dec ecx
    jmp family_utf16be_copy
family_utf16be_done:
    mov eax,g_char_count
    add eax,eax
    add eax,2
    mov g_data_size,eax
    jmp save_make_temp

family_save_ansi:
    mov dword ptr [rsp+80],0        ; lpUsedDefaultChar target
    mov ecx,CP_ACP
    mov edx,WC_NO_BEST_FIT_CHARS
    mov r8,rsi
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
    mov rcx,g_main
    lea rdx,sAnsiLossPrompt
    lea r8,sApp
    mov r9d,MB_YESNO or MB_ICONWARNING
    call MessageBoxW
    cmp eax,IDYES
    jne family_ansi_cancel
family_ansi_alloc:
    mov rcx,g_heap
    xor edx,edx
    mov r8d,g_data_size
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz save_fail
    mov ecx,CP_ACP
    mov edx,WC_NO_BEST_FIT_CHARS
    mov r8,rsi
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
    mov r8,rsi
    mov r9d,g_char_count
    mov qword ptr [rsp+32],NULL
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],NULL
    mov qword ptr [rsp+56],NULL
    call WideCharToMultiByte
    test eax,eax
    jz save_fail
    mov g_data_size,eax
    mov rcx,g_heap
    xor edx,edx
    mov r8d,eax
    call HeapAlloc
    mov rdi,rax
    test rax,rax
    jz save_fail
    mov ecx,CP_UTF8
    xor edx,edx
    mov r8,rsi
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
    mov rcx,g_editor
    mov edx,EM_STREAMOUT
    mov r8d,SF_RTF
    lea r9,g_editstream
    call SendMessageW
    mov rdi,qword ptr [g_stream_state+0]
    test rdi,rdi
    jz save_fail
    cmp dword ptr [g_editstream+8],0
    jne save_fail
    cmp dword ptr [g_stream_state+12],0
    jne save_fail
    mov eax,dword ptr [g_stream_state+8]
    mov g_data_size,eax
    mov qword ptr [g_stream_state+0],0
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

    lea rcx,g_temp_path
    mov rdx,rbx
    mov r8d,MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH
    call MoveFileExW
    test eax,eax
    jz save_fail

    lea rax,g_path
    cmp rbx,rax
    je short save_path_done
    lea rcx,g_path
    mov rdx,rbx
    call lstrcpyW
save_path_done:
    mov g_dirty,FALSE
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
    mov rcx,g_heap
    xor edx,edx
    mov r8,rdi
    call HeapFree
save_free_wide:
    test rsi,rsi
    jz short save_report
    mov rcx,g_heap
    xor edx,edx
    mov r8,rsi
    call HeapFree
save_report:
    cmp dword ptr [rsp+76],FALSE
    je short save_return
    mov rcx,g_main
    lea rdx,sSaveError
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
SavePath ENDP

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
    mov rcx,g_main
    lea rdx,sPrompt
    lea r8,sApp
    mov r9d,MB_YESNOCANCEL or MB_ICONWARNING
    call MessageBoxW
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
    call UpdateEncodingMenu
    call UpdateEolMenu
    call StatusRefresh
ENDIF
    call UpdateTitle
IFDEF FATHERPAD
    call DiscardActiveBuffer
    call SyncActiveMetadata
ENDIF
    mov rcx,g_editor
    call SetFocus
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

; -----------------------------------------------------------------------------
; Window procedure -- message dispatch is intentionally flat and predictable.
; -----------------------------------------------------------------------------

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
    ; RichEdit wiring: notifications and default word wrap.
    mov rcx,g_editor
    mov edx,EM_SETEVENTMASK
    xor r8d,r8d
    mov r9d,ENM_CHANGE or ENM_SELCHANGE or ENM_DROPFILES
    call SendMessageW
    mov rcx,g_editor
    mov edx,EM_SETTARGETDEVICE
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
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
    mov rcx,g_editor
    call SetFocus
    jmp wnd_zero

wnd_erase:
    mov qword ptr [rsp+72],r8
    mov rcx,qword ptr [rsp+96]
    lea rdx,[rsp+40]
    call GetClientRect
    cmp g_dark,FALSE
    je short wnd_erase_light
    mov rax,g_dark_brush
    test rax,rax
    jnz short wnd_erase_fill
wnd_erase_light:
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
    mov edx,DARK_FOREGROUND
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

wnd_draw_plus:
    mov qword ptr [rsp+80],r9
    mov rax,qword ptr [r9+32]
    mov qword ptr [rsp+72],rax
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
    mov edx,TAB_ACCENT_COLOR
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

    ; Selected and inactive surfaces use distinct colors in both themes.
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
    cmp g_dark,FALSE
    je short tab_draw_light_text
    mov edx,DARK_FOREGROUND
    jmp short tab_draw_text_color
tab_draw_light_text:
    mov ecx,COLOR_WINDOWTEXT
    call GetSysColor
    mov edx,eax
tab_draw_text_color:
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
    cmp ecx,ID_NEW
    je wnd_do_new
    cmp ecx,ID_OPEN
    je wnd_do_open
    cmp ecx,ID_SAVE
    je wnd_do_save
    cmp ecx,ID_SAVE_AS
    je wnd_do_save_as
    cmp ecx,ID_EXIT
    je wnd_do_exit
    cmp ecx,ID_UNDO
    je wnd_do_undo
    cmp ecx,ID_CUT
    je wnd_do_cut
    cmp ecx,ID_COPY
    je wnd_do_copy
    cmp ecx,ID_PASTE
    je wnd_do_paste
    cmp ecx,ID_DELETE
    je wnd_do_delete
    cmp ecx,ID_SELECT_ALL
    je wnd_do_select_all
    cmp ecx,ID_DARK
    je wnd_do_dark
IFDEF SEARCHPAD
    cmp ecx,ID_FIND
    je wnd_do_find
    cmp ecx,ID_FIND_NEXT
    je wnd_do_find_next
    cmp ecx,SEARCH_BUTTON_ID
    je wnd_do_find_next
ENDIF
IFDEF GRANDFATHERPAD
    cmp ecx,ID_BOLD
    je wnd_do_bold
    cmp ecx,ID_TEXT_COLOR
    je wnd_do_text_color
    cmp ecx,ID_HIGHLIGHT_COLOR
    je wnd_do_highlight_color
ENDIF
IFDEF FAMILYPAD
    cmp ecx,ID_REPLACE
    je wnd_do_replace_bar
    cmp ecx,ID_GOTO
    je wnd_do_goto_bar
    cmp ecx,ID_REDO
    je wnd_do_redo
    cmp ecx,ID_DATETIME
    je wnd_do_datetime
    cmp ecx,ID_HIDE_BARS
    je wnd_do_hide_bars
    cmp ecx,ID_TOPMOST
    je wnd_do_topmost
    cmp ecx,ID_WRAP
    je wnd_do_wrap
    cmp ecx,ID_AUTO_INDENT
    je wnd_do_auto_indent
    cmp ecx,ID_SAVE_ALL
    je wnd_do_save_all
    cmp ecx,ID_RELOAD
    je wnd_do_reload
    cmp ecx,ID_CLOSE_ALL
    je wnd_do_close_all
    cmp ecx,ID_SELECT_LINE
    je wnd_do_select_line
    cmp ecx,ID_DUP_LINE
    je wnd_do_duplicate_line
    cmp ecx,ID_DELETE_LINE
    je wnd_do_delete_line
    cmp ecx,ID_UPPER
    je wnd_do_uppercase
    cmp ecx,ID_LOWER
    je wnd_do_lowercase
    cmp ecx,ID_INDENT
    je wnd_do_indent
    cmp ecx,ID_UNINDENT
    je wnd_do_unindent
    cmp ecx,ID_TRIM
    je wnd_do_trim
    cmp ecx,ID_STATS
    je wnd_do_stats
    cmp ecx,ID_COMMENT
    je wnd_do_comment
    cmp ecx,TAB_PLUS_ID
    je wnd_do_new_tab
    cmp ecx,ID_MOVE_LINE_UP
    je wnd_do_move_line_up
    cmp ecx,ID_MOVE_LINE_DOWN
    je wnd_do_move_line_down
    cmp ecx,ID_JOIN_LINES
    je wnd_do_join_lines
    cmp ecx,ID_MATCH_BRACE
    je wnd_do_match_brace
    cmp ecx,ID_DELETE_LINE_START
    je wnd_do_delete_line_start
    cmp ecx,ID_DELETE_LINE_END
    je wnd_do_delete_line_end
    cmp ecx,REPLACE_BUTTON_ID
    je wnd_do_replace_once
    cmp ecx,REPLACE_ALL_ID
    je wnd_do_replace_all
    cmp ecx,GOTO_BUTTON_ID
    je wnd_do_goto_line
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
IFDEF FATHERPAD
    cmp ecx,ID_NEW_TAB
    je wnd_do_new_tab
    cmp ecx,ID_CLOSE_TAB
    je wnd_do_close_tab
    cmp ecx,ID_NEXT_TAB
    je wnd_do_next_tab
    cmp ecx,ID_PREV_TAB
    je wnd_do_prev_tab
ENDIF
    cmp ecx,ID_FONT_INC
    je wnd_font_inc
    cmp ecx,ID_FONT_DEC
    je wnd_font_dec
    cmp ecx,ID_FONT_RESET
    je wnd_font_reset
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

wnd_do_new:
    call NewDocument
    jmp wnd_zero
wnd_do_open:
    call OpenDocument
    jmp wnd_zero
wnd_do_save:
    call SaveCurrent
    jmp wnd_zero
wnd_do_save_as:
    call SaveAsDocument
    jmp wnd_zero
wnd_do_exit:
    mov rcx,qword ptr [rsp+96]
    mov edx,WM_CLOSE
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_undo:
    mov rcx,g_editor
    mov edx,WM_UNDO
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_cut:
    mov rcx,g_editor
    mov edx,WM_CUT
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_copy:
    mov rcx,g_editor
    mov edx,WM_COPY
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_paste:
    mov rcx,g_editor
    mov edx,WM_PASTE
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_delete:
    mov rcx,g_editor
    mov edx,WM_CLEAR
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_select_all:
    mov rcx,g_editor
    mov edx,EM_SETSEL
    xor r8d,r8d
    mov r9,-1
    call SendMessageW
    jmp wnd_zero
wnd_do_dark:
    xor g_dark,TRUE
    call ApplyTheme
    jmp wnd_zero
IFDEF SEARCHPAD
wnd_do_find:
    call ShowSearchBar
    jmp wnd_zero
wnd_do_find_next:
IFDEF FAMILYPAD
    xor ecx,ecx
ENDIF
    call FindNextMatch
    jmp wnd_zero
ENDIF
IFDEF GRANDFATHERPAD
wnd_do_bold:
    call ToggleBold
    jmp wnd_zero
wnd_do_text_color:
    xor ecx,ecx
    call ChooseFormatColor
    jmp wnd_zero
wnd_do_highlight_color:
    mov ecx,TRUE
    call ChooseFormatColor
    jmp wnd_zero
ENDIF
IFDEF FAMILYPAD
wnd_do_replace_bar:
    call ShowReplaceBar
    jmp wnd_zero
wnd_do_goto_bar:
    call ShowGotoBar
    jmp wnd_zero
wnd_do_redo:
    mov rcx,g_editor
    mov edx,EM_REDO
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
    jmp wnd_zero
wnd_do_datetime:
    call InsertDateTime
    jmp wnd_zero
wnd_do_hide_bars:
    call HideAllBars
    jmp wnd_zero
wnd_do_topmost:
    call ToggleTopmost
    jmp wnd_zero
wnd_do_wrap:
    call ToggleWrap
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
wnd_do_save_all:
    call SaveAllTabs
    jmp wnd_zero
wnd_do_reload:
    call ReloadCurrent
    jmp wnd_zero
wnd_do_close_all:
    call CloseAllTabs
    jmp wnd_zero
wnd_do_select_line:
    call SelectCurrentLine
    jmp wnd_zero
wnd_do_duplicate_line:
    call DuplicateCurrentLine
    jmp wnd_zero
wnd_do_delete_line:
    call DeleteCurrentLine
    jmp wnd_zero
wnd_do_uppercase:
    mov ecx,TRUE
    call TransformSelectionCase
    jmp wnd_zero
wnd_do_lowercase:
    xor ecx,ecx
    call TransformSelectionCase
    jmp wnd_zero
wnd_do_indent:
    mov ecx,TRUE
    call ChangeIndentation
    jmp wnd_zero
wnd_do_unindent:
    xor ecx,ecx
    call ChangeIndentation
    jmp wnd_zero
wnd_do_trim:
    call TrimTrailingWhitespace
    jmp wnd_zero
wnd_do_stats:
    call DocumentStatistics
    jmp wnd_zero
wnd_do_comment:
    call ToggleLineComment
    jmp wnd_zero
wnd_do_move_line_up:
    mov ecx,-1
    call MoveCurrentLine
    jmp wnd_zero
wnd_do_move_line_down:
    mov ecx,1
    call MoveCurrentLine
    jmp wnd_zero
wnd_do_join_lines:
    call JoinCurrentLine
    jmp wnd_zero
wnd_do_match_brace:
    call MatchBrace
    jmp wnd_zero
wnd_do_delete_line_start:
    xor ecx,ecx
    call DeleteToLineBoundary
    jmp wnd_zero
wnd_do_delete_line_end:
    mov ecx,TRUE
    call DeleteToLineBoundary
    jmp wnd_zero
wnd_do_replace_once:
    xor ecx,ecx
    call ReplaceOne
    jmp wnd_zero
wnd_do_replace_all:
    call ReplaceAll
    jmp wnd_zero
wnd_do_goto_line:
    call GotoLine
    jmp wnd_zero
ENDIF
IFDEF FATHERPAD
wnd_do_new_tab:
    call NewTab
    mov rcx,g_editor
    call SetFocus
    jmp wnd_zero
wnd_do_close_tab:
    call CloseCurrentTab
    mov rcx,g_editor
    call SetFocus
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
    mov g_font_pt,16
IFDEF FAMILYPAD
    mov rcx,g_editor
    mov edx,EM_SETZOOM
    xor r8d,r8d
    xor r9d,r9d
    call SendMessageW
ENDIF
    call UpdateFont
    jmp wnd_zero

wnd_color_edit:
    mov qword ptr [rsp+88],r8      ; HDC survives the color API calls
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
    mov rax,g_editor
    cmp qword ptr [r9+0],rax
    jne short wnd_notify_tab
    cmp dword ptr [r9+16],EN_SELCHANGE
    jne wnd_zero
    call StatusRefresh
    jmp wnd_zero
wnd_notify_tab:
ENDIF
    mov rax,g_tab_control
    cmp qword ptr [r9+0],rax
    jne wnd_zero
IFDEF FAMILYPAD
    cmp dword ptr [r9+16],NM_CLICK
    je wnd_notify_tab_click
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
    mov rcx,g_editor
    call SetFocus
    jmp wnd_zero
tab_close_hit_next:
    inc dword ptr [rsp+60]
    jmp tab_close_hit_loop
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
IFDEF FATHERPAD
    call FreeAllTabs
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
    jz short wnd_quit
    mov rcx,rax
    call DeleteObject
    mov g_tab_accent_brush,0
ENDIF
wnd_quit:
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

    xor ecx,ecx
    lea rdx,sClass
    lea r8,sApp
    mov r9d,WS_OVERLAPPEDWINDOW or WS_CLIPCHILDREN
    mov qword ptr [rsp+32],CW_USEDEFAULT
    mov qword ptr [rsp+40],CW_USEDEFAULT
    mov qword ptr [rsp+48],820
    mov qword ptr [rsp+56],560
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

message_loop:
    lea rcx,g_msg
    xor edx,edx
    xor r8d,r8d
    xor r9d,r9d
    call GetMessageW
    test eax,eax
    jle shutdown
IFDEF FAMILYPAD
    ; Child edit controls are not dialogs, so translate Enter into the
    ; corresponding toolbar action before normal message dispatch.
    cmp dword ptr [g_msg+8],WM_KEYDOWN
    jne short message_translate_accel
    cmp qword ptr [g_msg+16],VK_RETURN
    jne short message_translate_accel
    mov rax,qword ptr [g_msg+0]
    cmp rax,g_editor
    jne short message_enter_tools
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
