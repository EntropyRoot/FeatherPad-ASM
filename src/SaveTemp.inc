; RCX = destination path. Return a new sibling file handle and its path in
; g_temp_path. On failure the empty path tells SavePath there is nothing to delete.
EXTERN GetLastError:PROC
CREATE_NEW              EQU 1
ERROR_FILE_EXISTS       EQU 80

CreateSaveTemp PROC FRAME
    sub rsp,72
    .allocstack 72
    .endprolog
    mov qword ptr [rsp+56],rcx
    call GetCurrentProcessId
    mov dword ptr [rsp+64],eax
    mov dword ptr [rsp+68],64       ; limit collisions in the destination folder
save_temp_try:
    lea rcx,g_temp_path
    lea rdx,sTempFormat
    mov r8,qword ptr [rsp+56]
    mov r9d,dword ptr [rsp+64]
    call wsprintfW

    lea rcx,g_temp_path
    mov edx,GENERIC_WRITE
    xor r8d,r8d
    xor r9d,r9d
    mov qword ptr [rsp+32],CREATE_NEW
    mov qword ptr [rsp+40],FILE_ATTRIBUTE_TEMPORARY or FILE_FLAG_SEQUENTIAL_SCAN
    mov qword ptr [rsp+48],NULL
    call CreateFileW
    cmp rax,INVALID_HANDLE_VALUE
    jne short save_temp_done
    call GetLastError
    cmp eax,ERROR_FILE_EXISTS
    jne short save_temp_failed
    inc dword ptr [rsp+64]
    dec dword ptr [rsp+68]
    jnz short save_temp_try
save_temp_failed:
    mov word ptr g_temp_path,0
    mov rax,INVALID_HANDLE_VALUE
save_temp_done:
    add rsp,72
    ret
CreateSaveTemp ENDP
