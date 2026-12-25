; Native, resizable command picker. All geometry uses the editor's system DPI.
; List strings stay intact for assistive technology and native list navigation.
EXTERN FrameRect:PROC
EXTERN SetActiveWindow:PROC
EXTERN SaveDC:PROC
EXTERN RestoreDC:PROC
EXTERN RedrawWindow:PROC

; EAX = preferred size, R10D = minimum. Return origin in EAX and size in EDX.
; RCX/RDX bound the owner and R8/R9 bound the monitor work area on one axis.
PaletteAxis PROC
    sub edx,ecx
    mov r11d,edx
    cmp edx,r10d
    cmovl edx,r10d
    cmp edx,eax
    cmovg edx,eax
    mov eax,r9d
    sub eax,r8d
    cmp edx,eax
    cmovg edx,eax
    sub r11d,edx
    sar r11d,1
    lea eax,[rcx+r11]
    sub r9d,edx
    cmp eax,r9d
    cmovg eax,r9d
    cmp eax,r8d
    cmovl eax,r8d
    ret
PaletteAxis ENDP

; The edit, list and status text share the user's Windows UI font.
PaletteChild PROC FRAME              ; RCX=class, RDX=text, R8=style, R9=id
    sub rsp,104
    .allocstack 104
    .endprolog
    mov qword ptr [rsp+72],r9
    mov r9d,r8d
    or r9d,WS_CHILD or WS_VISIBLE
    mov r8,rdx
    mov rdx,rcx
    xor ecx,ecx
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov qword ptr [rsp+56],0
    mov rax,g_palette_wnd
    mov qword ptr [rsp+64],rax
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],0
    call CreateWindowExW
    test rax,rax
    jz short palette_child_done
    mov qword ptr [rsp+96],rax
    mov rcx,rax
    mov edx,WM_SETFONT
    mov r8,g_toolbar_font
    xor r9d,r9d
    call SendMessageW
    mov rax,qword ptr [rsp+96]
palette_child_done:
    add rsp,104
    ret
PaletteChild ENDP

; Same register arguments as MoveWindow, with a non-negative height in EAX.
PaletteMove PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    mov dword ptr [rsp+32],eax
    mov qword ptr [rsp+40],TRUE
    call MoveWindow
    add rsp,56
    ret
PaletteMove ENDP

PaletteLayout PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,48
    .allocstack 48
    .endprolog
    cmp g_palette_empty,0             ; WM_SIZE also arrives during construction
    je palette_layout_done
    mov rcx,g_palette_wnd
    lea rdx,[rsp+32]
    call GetClientRect
    mov esi,g_palette_unit
    mov ebx,dword ptr [rsp+40]
    mov edi,dword ptr [rsp+44]
    mov rcx,g_palette_label
    lea edx,[rsi+rsi*2]
    lea r8d,[rsi*2+1]
    imul r9d,esi,6
    lea eax,[rsi*4-2]
    call PaletteMove
    mov rcx,g_palette_edit
    imul edx,esi,9
    lea r8d,[rsi+rsi*2]
    mov r9d,ebx
    imul eax,esi,12
    sub r9d,eax
    lea eax,[rsi*2]
    call PaletteMove
    mov rcx,g_palette_list
    lea edx,[rsi*2]
    imul r8d,esi,7
    mov r9d,ebx
    lea eax,[rsi*4]
    sub r9d,eax
    imul eax,esi,-12
    add eax,edi
    jns short palette_list_height
    xor eax,eax
palette_list_height:
    mov dword ptr [rsp+32],eax
    call PaletteMove
    mov rcx,g_palette_empty
    lea edx,[rsi*2]
    imul r8d,esi,6
    mov eax,dword ptr [rsp+32]
    shr eax,1
    add r8d,eax
    mov r9d,ebx
    lea eax,[rsi*4]
    sub r9d,eax
    lea eax,[rsi+rsi*2]
    call PaletteMove
    mov rcx,g_palette_status
    lea edx,[rsi*2]
    imul r8d,esi,-4
    add r8d,edi
    imul r9d,esi,13
    lea eax,[rsi+rsi*2]
    call PaletteMove
    lea rdx,sPaletteKeys
    imul eax,esi,44
    cmp ebx,eax
    jge short palette_keys_text
    lea rdx,sPaletteShortKeys
palette_keys_text:
    mov rcx,g_palette_keys
    call SetWindowTextW
    mov rcx,g_palette_keys
    imul edx,esi,15
    imul r8d,esi,-4
    add r8d,edi
    mov r9d,ebx
    sub r9d,edx
    sub r9d,esi
    sub r9d,esi
    lea eax,[rsi+rsi*2]
    call PaletteMove
    mov rcx,g_palette_wnd
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
palette_layout_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
PaletteLayout ENDP

PalettePaintSurface PROC FRAME        ; RCX=window, RDX=HDC
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    mov rbx,rdx
    lea rdx,[rsp+32]
    call GetClientRect
    mov rcx,rbx
    lea rdx,[rsp+32]
    mov r8,g_dark_brush
    call FillRect
    mov eax,g_palette_unit
    add eax,eax
    mov dword ptr [rsp+32],eax
    mov dword ptr [rsp+36],eax
    sub dword ptr [rsp+40],eax
    lea eax,[rax+rax*2]
    mov dword ptr [rsp+44],eax
    mov rcx,rbx
    lea rdx,[rsp+32]
    mov r8,g_tab_inactive_brush
    call FillRect
    mov rcx,rbx
    lea rdx,[rsp+32]
    mov r8,g_tab_accent_brush
    call FrameRect
    add rsp,48
    pop rbx
    ret
PalettePaintSurface ENDP

PaletteUpdateStatus PROC FRAME
    sub rsp,104
    .allocstack 104
    .endprolog
    cmp g_palette_status,0
    je short palette_status_done
    mov r8d,g_palette_count
    cmp r8d,1
    je short palette_status_singular
    lea rcx,[rsp+32]
    lea rdx,sPaletteCount
    call wsprintfW
    lea rdx,[rsp+32]
    jmp short palette_status_set
palette_status_singular:
    lea rdx,sPaletteOne
palette_status_set:
    mov rcx,g_palette_status
    call SetWindowTextW
    xor edx,edx                       ; SW_HIDE
    cmp g_palette_count,0
    jne short palette_empty_visibility
    mov edx,8                         ; SW_SHOWNA
palette_empty_visibility:
    mov rcx,g_palette_empty
    call ShowWindow
    mov rcx,g_palette_edit
    xor edx,edx
    mov r8d,TRUE
    call InvalidateRect
palette_status_done:
    add rsp,104
    ret
PaletteUpdateStatus ENDP

; The native list stores "category: caption<TAB>shortcut". Paint from a local
; copy so screen readers and LB_GETTEXT callers receive the complete row.
PaletteDrawRow PROC FRAME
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
    sub rsp,608
    .allocstack 608
    .endprolog
    mov rbx,rcx
    mov rsi,qword ptr [rbx+32]        ; HDC
    mov rcx,rsi
    call SaveDC
    mov dword ptr [rsp+56],eax
    mov r8,g_dark_brush
    test dword ptr [rbx+16],1         ; ODS_SELECTED
    jz short palette_row_fill
    cmp g_dark,FALSE
    je short palette_row_light
    mov r8,g_tab_active_brush
    jmp short palette_row_fill
palette_row_light:
    mov r8,g_tab_inactive_brush
palette_row_fill:
    mov rcx,rsi
    lea rdx,[rbx+40]
    call FillRect
    mov r8d,dword ptr [rbx+8]
    cmp r8d,-1                        ; empty list focus transition
    je palette_row_done
    mov rcx,qword ptr [rbx+24]
    mov edx,018Ah                     ; LB_GETTEXTLEN
    xor r9d,r9d
    call SendMessageW
    cmp eax,255                       ; 256 WCHARs at rsp+80
    ja palette_row_done
    mov rcx,qword ptr [rbx+24]
    mov edx,0189h                     ; LB_GETTEXT
    mov r8d,dword ptr [rbx+8]
    lea r9,[rsp+80]
    call SendMessageW
    test eax,eax
    jle palette_row_done
    movups xmm0,xmmword ptr [rbx+40]
    movups xmmword ptr [rsp+64],xmm0  ; text RECT
    mov edi,g_palette_unit
    test dword ptr [rbx+16],1
    jz short palette_row_pad
    mov eax,edi
    shr eax,2
    add eax,dword ptr [rsp+64]
    mov dword ptr [rsp+72],eax
    mov rcx,rsi
    lea rdx,[rsp+64]
    mov r8,g_tab_accent_brush
    call FillRect
    mov eax,dword ptr [rbx+48]
    mov dword ptr [rsp+72],eax
palette_row_pad:
    add dword ptr [rsp+64],edi
    sub dword ptr [rsp+72],edi
    mov eax,dword ptr [rsp+72]
    sub eax,dword ptr [rsp+64]
    mov dword ptr [rsp+48],eax        ; content width
    lea r12,[rsp+80]                  ; caption start
    mov rcx,r12
    xor r13d,r13d                     ; optional shortcut
palette_row_split:
    movzx eax,word ptr [rcx]
    test eax,eax
    jz short palette_row_text
    cmp eax,9
    je short palette_row_shortcut
    cmp eax,':'
    jne short palette_row_next
    cmp word ptr [rcx+2],' '
    jne short palette_row_next
    lea rdx,[rsp+80]
    cmp r12,rdx
    jne short palette_row_next
    mov word ptr [rcx],0
    lea r12,[rcx+4]
palette_row_next:
    add rcx,2
    jmp short palette_row_split
palette_row_shortcut:
    mov word ptr [rcx],0
    lea r13,[rcx+2]
palette_row_text:
    mov rcx,rsi
    mov edx,TRANSPARENT_MODE
    call SetBkMode
    mov rcx,rsi
    mov edx,00635B50h                 ; muted ink on light surfaces
    cmp g_dark,FALSE
    je short palette_row_secondary
    mov edx,00C9BFB4h
palette_row_secondary:
    call SetTextColor
    lea rdx,[rsp+80]
    cmp rdx,r12
    je short palette_row_hotkey
    imul eax,edi,51
    cmp dword ptr [rsp+48],eax
    jl short palette_row_hotkey
    mov eax,dword ptr [rsp+72]
    mov dword ptr [rsp+52],eax
    imul eax,edi,10
    add eax,dword ptr [rsp+64]
    mov dword ptr [rsp+72],eax
    mov rcx,rsi
    mov r8d,-1
    lea r9,[rsp+64]
    mov qword ptr [rsp+32],DT_STATUS_FLAGS
    call DrawTextW
    mov eax,dword ptr [rsp+72]
    add eax,edi
    mov dword ptr [rsp+64],eax
    mov eax,dword ptr [rsp+52]
    mov dword ptr [rsp+72],eax
palette_row_hotkey:
    test r13,r13
    jz palette_row_caption
    mov eax,dword ptr [rsp+64]
    mov dword ptr [rsp+52],eax
    ; Reserve only the actual shortcut width. A short Ctrl+S still fits on
    ; narrow windows; a long chord can use up to half the available space.
    pxor xmm0,xmm0
    movups xmmword ptr [rsp+592],xmm0
    mov rcx,rsi
    mov rdx,r13
    mov r8d,-1
    lea r9,[rsp+592]
    mov qword ptr [rsp+32],0C20h      ; DT_CALCRECT | DT_SINGLELINE | DT_NOPREFIX
    call DrawTextW
    mov eax,dword ptr [rsp+600]
    mov edx,dword ptr [rsp+72]
    sub edx,dword ptr [rsp+64]
    shr edx,1
    cmp eax,edx
    cmovg eax,edx
    mov edx,dword ptr [rsp+72]
    sub edx,eax
    mov dword ptr [rsp+64],edx
    mov rcx,rsi
    mov rdx,r13
    mov r8d,-1
    lea r9,[rsp+64]
    mov qword ptr [rsp+32],DT_STATUS_FLAGS or 2 ; DT_RIGHT
    call DrawTextW
    mov eax,dword ptr [rsp+64]
    sub eax,edi
    mov dword ptr [rsp+72],eax
    mov eax,dword ptr [rsp+52]
    mov dword ptr [rsp+64],eax
palette_row_caption:
    mov rcx,rsi
    mov edx,g_clr_fg
    call SetTextColor
    mov rcx,rsi
    mov rdx,r12
    mov r8d,-1
    lea r9,[rsp+64]
    mov qword ptr [rsp+32],DT_STATUS_FLAGS
    call DrawTextW
    test dword ptr [rbx+16],0010h    ; ODS_FOCUS
    jz short palette_row_done
    test dword ptr [rbx+16],0200h    ; ODS_NOFOCUSRECT
    jnz short palette_row_done
    mov rcx,rsi
    lea rdx,[rbx+40]
    call DrawFocusRect
palette_row_done:
    mov ecx,dword ptr [rsp+56]
    test ecx,ecx
    jz short palette_row_return
    mov edx,ecx
    mov rcx,rsi
    call RestoreDC
palette_row_return:
    add rsp,608
    pop r13
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
PaletteDrawRow ENDP

PaletteApplyTheme PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    mov rcx,g_palette_wnd
    test rcx,rcx
    jz short palette_theme_done
    mov rax,g_dwm_function
    test rax,rax
    jz short palette_theme_client
    mov edx,DWMWA_USE_IMMERSIVE_DARK_MODE
    lea r8,g_dark
    mov r9d,4
    call rax
palette_theme_client:
    mov rcx,g_palette_wnd
    xor edx,edx
    xor r8d,r8d
    mov r9d,0485h                    ; INVALIDATE | ERASE | ALLCHILDREN | FRAME
    call RedrawWindow
palette_theme_done:
    add rsp,40
    ret
PaletteApplyTheme ENDP

ShowCommandPalette PROC FRAME
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,168
    .allocstack 168
    .endprolog
    cmp g_palette_wnd,0
    je short palette_create
    mov rcx,g_palette_wnd
    call SetActiveWindow
    jmp palette_focus
palette_create:
    mov ecx,8
    mov edx,g_dpi
    mov r8d,96
    call MulDiv
    mov g_palette_unit,eax
    mov rcx,g_main
    lea rdx,[rsp+96]                 ; owner RECT
    call GetWindowRect
    mov rcx,g_main
    mov edx,MONITOR_DEFAULTTONEAREST
    call MonitorFromWindow
    mov dword ptr [rsp+112],40       ; MONITORINFO
    mov rcx,rax
    lea rdx,[rsp+112]
    call GetMonitorInfoW
    test eax,eax
    jnz short palette_work_area
    movups xmm0,xmmword ptr [rsp+96]
    movups xmmword ptr [rsp+132],xmm0
palette_work_area:
    mov ecx,dword ptr [rsp+96]
    mov edx,dword ptr [rsp+104]
    mov r8d,dword ptr [rsp+132]
    mov r9d,dword ptr [rsp+140]
    imul eax,g_palette_unit,72      ; 576 DPI-independent pixels
    imul r10d,g_palette_unit,33
    call PaletteAxis
    mov edi,eax
    mov esi,edx
    mov ecx,dword ptr [rsp+100]
    mov edx,dword ptr [rsp+108]
    mov r8d,dword ptr [rsp+136]
    mov r9d,dword ptr [rsp+144]
    imul eax,g_palette_unit,46      ; 368 DPI-independent pixels
    imul r10d,g_palette_unit,22
    call PaletteAxis
    mov dword ptr [rsp+32],edi
    mov dword ptr [rsp+40],eax
    mov dword ptr [rsp+48],esi
    mov dword ptr [rsp+56],edx
    mov rax,g_main
    mov qword ptr [rsp+64],rax
    mov qword ptr [rsp+72],0
    mov rax,g_instance
    mov qword ptr [rsp+80],rax
    mov qword ptr [rsp+88],0
    mov ecx,WS_EX_TOOLWINDOW
    lea rdx,sPaletteClass
    lea r8,sPaletteTitle
    mov r9d,WS_POPUP or WS_CAPTION or WS_THICKFRAME or 00080000h or WS_CLIPCHILDREN ; WS_SYSMENU
    call CreateWindowExW
    mov g_palette_wnd,rax
    test rax,rax
    jz palette_show_done
    call PaletteApplyTheme
    ; The preceding native Static supplies an accessible name for the Edit.
    lea rcx,sPaletteStatic
    lea rdx,sPaletteLabel
    mov r8d,0280h                    ; SS_CENTERIMAGE | SS_NOPREFIX
    mov r9d,205
    call PaletteChild
    mov g_palette_label,rax
    test rax,rax
    jz palette_create_failed
    lea rcx,sPlainEdit
    lea rdx,sEmpty
    mov r8d,ES_AUTOHSCROLL or 00010000h ; WS_TABSTOP
    mov r9d,PALETTE_EDIT_ID
    call PaletteChild
    mov g_palette_edit,rax
    test rax,rax
    jz palette_create_failed
    mov rcx,rax
    mov edx,EM_SETLIMITTEXT
    mov r8d,LENGTHOF g_palette_query-1
    xor r9d,r9d
    call SendMessageW
    mov rcx,g_palette_edit
    mov edx,1501h                   ; EM_SETCUEBANNER, also while focused
    mov r8d,TRUE
    lea r9,sPaletteCue
    call SendMessageW
    mov rcx,g_palette_edit
    mov edx,GWLP_WNDPROC
    lea r8,PaletteEditProc
    call SetWindowLongPtrW
    mov g_palette_edit_proc,rax
    test rax,rax
    jz palette_create_failed

    lea rcx,sListBoxClass
    lea rdx,sEmpty
    mov r8d,WS_VSCROLL or LBS_NOTIFY or LBS_HASSTRINGS or 0010h or 00010000h ; OWNERDRAWFIXED, TABSTOP
    mov r9d,PALETTE_LIST_ID
    call PaletteChild
    mov g_palette_list,rax
    test rax,rax
    jz palette_create_failed
    mov rcx,rax
    mov edx,01A0h                   ; LB_SETITEMHEIGHT
    xor r8d,r8d
    imul r9d,g_palette_unit,3
    mov eax,g_palette_unit
    shr eax,1
    add r9d,eax                     ; 28 DIP
    call SendMessageW
    mov rcx,g_palette_list
    mov edx,GWLP_WNDPROC
    lea r8,PaletteListProc
    call SetWindowLongPtrW
    mov g_palette_list_proc,rax
    test rax,rax
    jz palette_create_failed

    lea rcx,sPaletteStatic
    lea rdx,sEmpty
    mov r8d,0280h                   ; SS_CENTERIMAGE | SS_NOPREFIX
    mov r9d,202
    call PaletteChild
    mov g_palette_status,rax
    test rax,rax
    jz short palette_create_failed
    lea rcx,sPaletteStatic
    lea rdx,sPaletteKeys
    mov r8d,4282h                   ; SS_RIGHT | CENTERIMAGE | NOPREFIX | ENDELLIPSIS
    mov r9d,203
    call PaletteChild
    mov g_palette_keys,rax
    test rax,rax
    jz short palette_create_failed
    lea rcx,sPaletteStatic
    lea rdx,sPaletteEmpty
    mov r8d,0281h                   ; SS_CENTER | SS_CENTERIMAGE | SS_NOPREFIX
    mov r9d,204
    call PaletteChild
    mov g_palette_empty,rax
    test rax,rax
    jz short palette_create_failed
    call PaletteLayout
    call PaletteRefilter
    mov rcx,g_palette_wnd
    mov edx,SW_SHOWNORMAL
    call ShowWindow
palette_focus:
    mov rcx,g_palette_edit
    call SetFocus
    jmp short palette_show_done
palette_create_failed:
    mov rcx,g_palette_wnd
    call DestroyWindow
palette_show_done:
    add rsp,168
    pop rdi
    pop rsi
    ret
ShowCommandPalette ENDP

; An unmanifested system Edit can ignore EM_SETCUEBANNER. Paint the cue
; after native painting so it remains visible with or without visual styles.
PalettePaintEdit PROC FRAME
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    sub rsp,80
    .allocstack 80
    .endprolog
    mov rbx,rcx
    mov edi,edx
    mov rsi,r8
    mov qword ptr [rsp+32],r9
    mov r9,r8
    mov r8d,edx
    mov rdx,rcx
    mov rcx,g_palette_edit_proc
    call CallWindowProcW
    mov qword ptr [rsp+72],rax
    cmp rbx,g_palette_edit
    jne palette_cue_done
    mov rcx,rbx
    call GetWindowTextLengthW
    test eax,eax
    jnz palette_cue_done
    cmp edi,WM_PAINT
    jne short palette_cue_dc
    mov rcx,rbx
    call GetDC
    mov rsi,rax
palette_cue_dc:
    test rsi,rsi
    jz palette_cue_done
    mov rcx,rsi
    call SaveDC
    mov dword ptr [rsp+64],eax
    mov rcx,rbx
    lea rdx,[rsp+48]
    call GetClientRect
    inc dword ptr [rsp+48]             ; leave the insertion caret visible
    mov rcx,rsi
    lea rdx,[rsp+48]
    mov r8,g_tab_inactive_brush
    call FillRect
    mov rcx,rsi
    mov rdx,g_toolbar_font
    call SelectObject
    mov rcx,rsi
    mov edx,TRANSPARENT_MODE
    call SetBkMode
    mov edx,00635B50h
    cmp g_dark,FALSE
    je short palette_cue_color
    mov edx,00C9BFB4h
palette_cue_color:
    mov rcx,rsi
    call SetTextColor
    mov rcx,rsi
    lea rdx,sPaletteCue
    mov r8d,-1
    lea r9,[rsp+48]
    mov qword ptr [rsp+32],DT_STATUS_FLAGS
    call DrawTextW
    mov edx,dword ptr [rsp+64]
    test edx,edx
    jz short palette_cue_release
    mov rcx,rsi
    call RestoreDC
palette_cue_release:
    cmp edi,WM_PAINT
    jne short palette_cue_done
    mov rcx,rbx
    mov rdx,rsi
    call ReleaseDC
palette_cue_done:
    mov rax,qword ptr [rsp+72]
    add rsp,80
    pop rdi
    pop rsi
    pop rbx
    ret
PalettePaintEdit ENDP
