; FeatherPad ASM -- compact native x64 text editor
; GrandFatherPad -- standalone pure MASM x64, direct ABI, no CRT/framework.

option casemap:none

; Edition is fixed inside this source; no command-line feature define is needed.
GRANDFATHERPAD EQU 1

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
TCM_GETCURSEL           EQU TCM_FIRST+11
TCM_SETCURSEL           EQU TCM_FIRST+12
TCM_SETITEMW            EQU TCM_FIRST+61
TCM_INSERTITEMW         EQU TCM_FIRST+62
TCIF_TEXT               EQU 1
TCN_SELCHANGE           EQU -551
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
GrandIconXorMask        db 00h,00h,00h,00h, 03h,0C0h,00h,00h
                        db 0Ch,30h,00h,00h, 10h,08h,00h,00h
                        db 20h,04h,00h,00h, 40h,02h,00h,00h
                        db 40h,00h,00h,00h, 40h,00h,00h,00h
                        db 40h,3Eh,00h,00h, 40h,02h,00h,00h
                        db 20h,04h,00h,00h, 10h,08h,00h,00h
                        db 0Ch,30h,00h,00h, 03h,0C0h,00h,00h
                        db 00h,00h,00h,00h, 00h,00h,00h,00h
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
ACCEL_COUNT EQU 19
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
g_tab_height             dd 30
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
    mov ecx,30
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
    jne short capture_rich_failure
    mov rsi,qword ptr [g_stream_state+0]
    test rsi,rsi
    jz short capture_rich_failure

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
    jne short load_tab_failure
    jmp short load_tab_content_ready
load_tab_rich_empty:
    mov g_suppress,TRUE
    mov rcx,g_editor
    lea rdx,sEmpty
    call SetWindowTextW
    mov g_suppress,FALSE
    test eax,eax
    jz short load_tab_failure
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
    jae short close_tab_shift_done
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
    lea rdx,[rdi+2]
    jmp load_set_text

load_utf8:
    mov g_data_ptr,rdi
    mov eax,dword ptr g_file_size
    mov g_data_size,eax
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
    mov r10,rdx
    mov ecx,g_char_count
load_validate_text:
    test ecx,ecx
    jz short load_text_valid
    cmp word ptr [r10],0
    je load_fail
    add r10,2
    dec ecx
    jmp short load_validate_text
load_text_valid:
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
IFDEF FATHERPAD
    call DiscardActiveBuffer
    call SyncActiveMetadata
ENDIF
    mov dword ptr [rsp+68],TRUE
    jmp short load_cleanup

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
    jz short new_done
    mov g_suppress,TRUE
    mov rcx,g_editor
    lea rdx,sEmpty
    call SetWindowTextW
    mov g_suppress,FALSE
    mov word ptr g_path,0
    mov g_dirty,FALSE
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
    cmp edx,WM_CTLCOLOREDIT
    je wnd_color_edit
    cmp edx,WM_ERASEBKGND
    je wnd_true
    cmp edx,WM_CLOSE
    je wnd_close
    cmp edx,WM_DESTROY
    je wnd_destroy
    call DefWindowProcW
    jmp wnd_return

wnd_create:
    mov rax,qword ptr [rsp+96]
    mov g_main,rax
    call CreateMenus
    mov ecx,DARK_BACKGROUND
    call CreateSolidBrush
    mov g_dark_brush,rax

IFDEF FATHERPAD
    xor ecx,ecx
    lea rdx,sTabClass
    lea r8,sEmpty
    mov r9d,WS_CHILD or WS_VISIBLE or WS_CLIPSIBLINGS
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
IFDEF FATHERPAD
wnd_do_new_tab:
    call NewTab
    jmp wnd_zero
wnd_do_close_tab:
    call CloseCurrentTab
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
    mov rax,g_tab_control
    cmp qword ptr [r9+0],rax
    jne wnd_zero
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
    jz short wnd_quit
    mov rcx,rax
    call DeleteObject
    mov g_dark_brush,0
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
    mov rcx,g_main
    mov rdx,g_accelerators
    lea r8,g_msg
    call TranslateAcceleratorW
    test eax,eax
    jnz short message_loop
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
