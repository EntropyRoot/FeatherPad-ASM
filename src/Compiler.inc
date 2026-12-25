; C/C++ builds run in another instance so waiting for the compiler and the
; program never blocks the editor. The child passes native argv to each tool.
EXTERN AllocConsole:PROC
EXTERN CommandLineToArgvW:PROC
EXTERN LocalFree:PROC
EXTERN lstrcmpW:PROC
EXTERN CreateProcessW:PROC
EXTERN WaitForSingleObject:PROC
EXTERN GetExitCodeProcess:PROC
EXTERN GetStdHandle:PROC
EXTERN GetTempPathW:PROC
EXTERN GetFullPathNameW:PROC
EXTERN SetEnvironmentVariableW:PROC
EXTERN CreateDirectoryW:PROC
EXTERN RemoveDirectoryW:PROC
EXTERN GetPrivateProfileStructW:PROC
EXTERN WritePrivateProfileStructW:PROC
EXTERN CheckMenuRadioItem:PROC

.const
WSTR ccKey, CppCompiler
WSTR ccGnu, --family-build-gnu
WSTR ccMsvc, --family-build-msvc
WSTR ccDefault, g++.exe
WSTR ccPathVariable, PATH
WSTR ccSelectGnu, Select a GCC or Clang driver (g++ or clang++)
WSTR ccSelectMsvc, Select cl.exe or clang-cl.exe (use a Developer Command Prompt)
WSTR ccFilter, Executables (*.exe)
dw '*','.','e','x','e',0,0
WSTR ccSaveError, Could not save the compiler setting in the editor profile.
ccQuote dw '"',0
ccSpaceQuote dw ' ','"',0
ccGnuOptions dw ' ','-','o',' ','p','r','o','g','r','a','m','.','e','x','e',0
ccGnuCFlag dw ' ','-','x',' ','c',0
ccMsvcOptions dw ' '
WSTR ccMsvcArgs, /nologo /Foprogram.obj /Feprogram.exe /link /INCREMENTAL:NO /NOIMPLIB
WSTR ccExeSuffix, \program.exe
WSTR ccObjSuffix, \program.obj
ccTempLeaf dw 'F','a','m','i','l','y','P','a','d','-','%','0','8','X',0
ccErr db 'Build could not start. Check the compiler path and toolchain environment.',13,10,0
ccCompileErr db 'Compilation failed. See the compiler diagnostics above.',13,10,0
ccRunErr db 'The compiled program could not be started.',13,10,0
ccPrompt db 13,10,'Press Enter to close.',13,10,0

.data?
ALIGN 4
ccMode dd ?
ccPath dw 260 dup(?)
CC_CONFIG_BYTES EQU ($-ccMode)
; Used only by the worker process.
ccScratch dw 260 dup(?)
ccSource dw 260 dup(?)
ccProgram dw 260 dup(?)
ccStartup db 104 dup(?)
ccProcess db 24 dup(?)
ccInteractive dd ?
.code

RefreshCompilerMenu PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    mov rcx,g_code_menu
    mov edx,ID_COMPILER_DEFAULT
    mov r8d,ID_COMPILER_MSVC
    mov r9d,ccMode
    add r9d,edx
    mov qword ptr [rsp+32],MF_BYCOMMAND
    call CheckMenuRadioItem
    add rsp,40
    ret
RefreshCompilerMenu ENDP

LoadCompiler PROC FRAME
    sub rsp,40
    .allocstack 40
    .endprolog
    cmp word ptr g_ini_path,0
    je short cc_load_default
    lea rcx,sIniSettingsSection
    lea rdx,ccKey
    lea r8,ccMode
    mov r9d,CC_CONFIG_BYTES
    lea rax,g_ini_path
    mov [rsp+32],rax
    call GetPrivateProfileStructW
    test eax,eax
    jz short cc_load_default
    cmp ccMode,2
    ja short cc_load_default
    cmp word ptr ccPath,0
    je short cc_load_default
    mov word ptr [ccPath+518],0
    jmp short cc_load_menu
cc_load_default:
    mov ccMode,0
cc_load_menu:
    call RefreshCompilerMenu
    add rsp,40
    ret
LoadCompiler ENDP

ChooseCompiler PROC FRAME                  ; ECX=0 PATH default, 1 GNU, 2 MSVC
    push rdi
    .pushreg rdi
    sub rsp,736
    .allocstack 736
    .endprolog
    ; An OPENFILENAMEW at +48, followed by a staged mode and UTF-16 path.
    mov r8d,ecx
    lea rdi,[rsp+48]
    xor eax,eax
    mov ecx,85
    rep stosq
    mov [rsp+200],r8d
    test r8d,r8d
    jz cc_store_choice
    cmp r8d,ccMode
    jne short cc_make_picker
    lea rcx,[rsp+204]
    lea rdx,ccPath
    call lstrcpyW
cc_make_picker:
    mov dword ptr [rsp+48],152
    mov rax,g_main
    mov [rsp+56],rax
    lea rax,ccFilter
    mov [rsp+72],rax
    lea rax,[rsp+204]
    mov [rsp+96],rax
    mov dword ptr [rsp+104],260
    lea rax,ccSelectGnu
    cmp dword ptr [rsp+200],2
    jne short cc_picker_title
    lea rax,ccSelectMsvc
cc_picker_title:
    mov [rsp+136],rax
    mov dword ptr [rsp+144],OFN_EXPLORER or OFN_FILEMUSTEXIST or OFN_PATHMUSTEXIST or OFN_NOCHANGEDIR
    lea rcx,[rsp+48]
    call GetOpenFileNameW
    test eax,eax
    jz cc_choose_done
cc_store_choice:
    cmp word ptr g_ini_path,0
    je short cc_store_failed
    ; ProfileStruct encodes the UTF-16 bytes even in a pre-existing ANSI INI.
    lea rcx,sIniSettingsSection
    lea rdx,ccKey
    lea r8,[rsp+200]
    mov r9d,CC_CONFIG_BYTES
    lea rax,g_ini_path
    mov [rsp+32],rax
    call WritePrivateProfileStructW
    test eax,eax
    jz short cc_store_failed
    mov eax,[rsp+200]
    mov ccMode,eax
    lea rcx,ccPath
    lea rdx,[rsp+204]
    call lstrcpyW
    call RefreshCompilerMenu
    jmp short cc_choose_done
cc_store_failed:
    mov rcx,g_main
    lea rdx,ccSaveError
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
cc_choose_done:
    add rsp,736
    pop rdi
    ret
ChooseCompiler ENDP

; Append a quoted Windows file path. Source and executable names cannot
; contain a double quote or end in a directory separator.
AppendCompilerArg PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,32
    .allocstack 32
    .endprolog
    mov rbx,rcx
    lea rcx,g_run_params
    lea rdx,ccSpaceQuote
    call lstrcatW
    lea rcx,g_run_params
    mov rdx,rbx
    call lstrcatW
    lea rcx,g_run_params
    lea rdx,ccQuote
    call lstrcatW
    add rsp,32
    pop rbx
    ret
AppendCompilerArg ENDP

StartCompilerWorker PROC FRAME
    sub rsp,56
    .allocstack 56
    .endprolog
    xor ecx,ecx
    lea rdx,ccProgram
    mov r8d,260
    call GetModuleFileNameW
    test eax,eax
    jz cc_worker_failed
    cmp eax,260
    jae cc_worker_failed
    lea rcx,g_run_params
    lea rdx,ccGnu
    cmp ccMode,2
    jne short cc_worker_mode
    lea rdx,ccMsvc
cc_worker_mode:
    call lstrcpyW
    lea rcx,ccDefault
    cmp ccMode,0
    je short cc_worker_driver
    lea rcx,ccPath
cc_worker_driver:
    call AppendCompilerArg
    lea rcx,g_path
    call AppendCompilerArg
    mov rcx,g_main
    xor edx,edx
    lea r8,ccProgram
    lea r9,g_run_params
    mov qword ptr [rsp+32],0
    mov qword ptr [rsp+40],SW_SHOWNORMAL
    call ShellExecuteW
    cmp rax,32
    ja short cc_worker_started
cc_worker_failed:
    mov rcx,g_main
    lea rdx,sRunnerFailed
    lea r8,sApp
    mov r9d,MB_OK or MB_ICONERROR
    call MessageBoxW
cc_worker_started:
    add rsp,56
    ret
StartCompilerWorker ENDP

CheckCompilerWorker PROC FRAME
    push rbx
    .pushreg rbx
    sub rsp,48
    .allocstack 48
    .endprolog
    call GetCommandLineW
    mov rcx,rax
    lea rdx,[rsp+32]
    call CommandLineToArgvW
    mov rbx,rax
    test rax,rax
    jz short cc_check_return
    cmp dword ptr [rsp+32],4
    jne short cc_check_free
    mov rcx,[rbx+8]
    lea rdx,ccGnu
    call lstrcmpW
    test eax,eax
    jz short cc_worker_build
    mov rcx,[rbx+8]
    lea rdx,ccMsvc
    call lstrcmpW
    test eax,eax
    jnz short cc_check_free
    mov ccMode,2
cc_worker_build:
    mov rcx,[rbx+16]
    mov rdx,[rbx+24]
    call CompileAndRun
    mov ecx,eax
    call ExitProcess
cc_check_free:
    mov rcx,rbx
    call LocalFree
cc_check_return:
    add rsp,48
    pop rbx
    ret
CheckCompilerWorker ENDP

; A child inherits the worker's console or
; its redirected standard handles. Return EAX=exit code, EDX=launch success.
InvokeCompilerChild PROC FRAME
    sub rsp,104
    .allocstack 104
    .endprolog
    mov qword ptr [rsp+32],1             ; inherit standard handles
    mov qword ptr [rsp+40],0
    mov qword ptr [rsp+48],0
    mov [rsp+56],r8                      ; working directory
    lea rax,ccStartup
    mov [rsp+64],rax
    lea rax,ccProcess
    mov [rsp+72],rax
    lea rdx,g_run_params
    xor r8d,r8d
    xor r9d,r9d
    call CreateProcessW
    test eax,eax
    jz short cc_child_failed
    mov rcx,qword ptr [ccProcess+8]
    call CloseHandle
    mov rcx,qword ptr [ccProcess]
    mov edx,-1
    call WaitForSingleObject
    mov rcx,qword ptr [ccProcess]
    lea rdx,[rsp+88]
    call GetExitCodeProcess
    mov [rsp+92],eax
    mov rcx,qword ptr [ccProcess]
    call CloseHandle
    cmp dword ptr [rsp+92],0
    je short cc_child_failed
    mov eax,[rsp+88]
    mov edx,1
    jmp short cc_child_done
cc_child_failed:
    mov eax,1
    xor edx,edx
cc_child_done:
    add rsp,104
    ret
InvokeCompilerChild ENDP

CompilerPrint PROC FRAME                 ; RCX=ASCII status string
    sub rsp,56
    .allocstack 56
    .endprolog
    mov rdx,rcx
    xor r8d,r8d
cc_print_count:
    cmp byte ptr [rdx+r8],0
    je short cc_print_write
    inc r8d
    jmp short cc_print_count
cc_print_write:
    mov rcx,qword ptr [ccStartup+96]
    lea r9,[rsp+48]
    mov qword ptr [rsp+32],0
    call WriteFile
    add rsp,56
    ret
CompilerPrint ENDP

; Include a selected compiler's bin directory for its subtools and for the
; compiled program's runtime DLLs. Only the disposable worker environment
; is changed. A semicolon in a directory name cannot form one PATH entry.
AddCompilerDirectory PROC FRAME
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
    mov rdx,rcx
    xor edi,edi
cc_dir_scan:
    movzx eax,word ptr [rdx]
    test eax,eax
    jz short cc_dir_found
    cmp ax,';'
    je cc_dir_done
    add rdx,2
    cmp ax,'\'
    je short cc_dir_separator
    cmp ax,'/'
    jne short cc_dir_scan
cc_dir_separator:
    mov rdi,rdx
    jmp short cc_dir_scan
cc_dir_found:
    test rdi,rdi
    jz cc_dir_done
    sub rdi,rsi                          ; bytes through last separator
    lea rcx,ccPathVariable
    xor edx,edx
    xor r8d,r8d
    call GetEnvironmentVariableW
    mov [rsp+32],eax                     ; old PATH size, including terminator
    lea r8,[rdi+rax*2+4]
    mov rcx,g_heap
    xor edx,edx
    call HeapAlloc
    test rax,rax
    jz cc_dir_done
    mov rbx,rax
    mov rcx,rdi
    mov rdi,rax
    rep movsb
    mov word ptr [rdi],0
    mov r8d,[rsp+32]
    test r8d,r8d
    jz short cc_dir_apply
    mov word ptr [rdi],';'
    lea rdx,[rdi+2]
    lea rcx,ccPathVariable
    call GetEnvironmentVariableW
    test eax,eax
    jz short cc_dir_free
    cmp eax,[rsp+32]
    jae short cc_dir_free
cc_dir_apply:
    lea rcx,ccPathVariable
    mov rdx,rbx
    call SetEnvironmentVariableW
cc_dir_free:
    mov rcx,g_heap
    xor edx,edx
    mov r8,rbx
    call HeapFree
cc_dir_done:
    add rsp,48
    pop rdi
    pop rsi
    pop rbx
    ret
AddCompilerDirectory ENDP

CompileAndRun PROC FRAME                ; compiler executable, source file
    push rbx
    .pushreg rbx
    push rsi
    .pushreg rsi
    push rdi
    .pushreg rdi
    push r12
    .pushreg r12
    sub rsp,72
    .allocstack 72
    .endprolog
    mov rbx,rcx
    mov rsi,rdx
    mov ecx,-11
    call GetStdHandle
    test rax,rax
    jz short cc_attach_console
    cmp rax,-1
    jne short cc_setup_handles
cc_attach_console:
    call AllocConsole
    test eax,eax
    jz cc_build_failed
    mov ccInteractive,1
cc_setup_handles:
    mov dword ptr [ccStartup],104
    mov dword ptr [ccStartup+60],100h    ; STARTF_USESTDHANDLES
    mov ecx,-10
    call GetStdHandle
    mov qword ptr [ccStartup+80],rax
    mov ecx,-11
    call GetStdHandle
    mov qword ptr [ccStartup+88],rax
    mov ecx,-12
    call GetStdHandle
    mov qword ptr [ccStartup+96],rax
    mov rcx,rbx
    call lstrlenW
    test eax,eax
    jz cc_build_failed
    cmp eax,260
    jae cc_build_failed
    mov rcx,rbx
    call AddCompilerDirectory
    mov rcx,rsi
    mov edx,260
    lea r8,ccSource
    lea r9,[rsp+48]
    call GetFullPathNameW
    test eax,eax
    jz cc_build_failed
    cmp eax,260
    jae cc_build_failed
    cmp qword ptr [rsp+48],0
    je cc_build_failed
    mov ecx,260
    lea rdx,ccScratch
    call GetTempPathW
    test eax,eax
    jz cc_build_failed
    cmp eax,226                         ; room for the directory and program.exe
    ja cc_build_failed
    lea rdi,ccScratch
    lea rdi,[rdi+rax*2]
    call GetCurrentProcessId
    mov esi,eax
    mov r12d,32
cc_make_dir:
    mov rcx,rdi
    lea rdx,ccTempLeaf
    mov r8d,esi
    call wsprintfW
    lea rcx,ccScratch
    xor edx,edx
    call CreateDirectoryW
    test eax,eax
    jnz short cc_build_args
    call GetLastError
    cmp eax,183                         ; ERROR_ALREADY_EXISTS
    jne cc_build_failed
    inc esi
    dec r12d
    jnz short cc_make_dir
    jmp cc_build_failed

cc_build_args:
    ; All generated files go into this newly created directory. The absolute
    ; source and driver paths are file arguments and never enter a shell.
    lea rcx,g_run_params
    lea rdx,ccQuote
    call lstrcpyW
    lea rcx,g_run_params
    mov rdx,rbx
    call lstrcatW
    lea rcx,g_run_params
    lea rdx,ccQuote
    call lstrcatW
    cmp ccMode,2
    je short cc_append_source
    lea rcx,ccSource
    call lstrlenW
    cmp eax,2
    jb short cc_append_source
    lea rcx,ccSource
    cmp dword ptr [rcx+rax*2-4],0063002Eh  ; g++ otherwise compiles .c as C++
    jne short cc_append_source
    lea rcx,g_run_params
    lea rdx,ccGnuCFlag
    call lstrcatW
cc_append_source:
    lea rcx,ccSource
    call AppendCompilerArg
    lea rcx,g_run_params
    lea rdx,ccGnuOptions
    cmp ccMode,2
    jne short cc_append_options
    lea rdx,ccMsvcOptions
cc_append_options:
    call lstrcatW
    ; Only the PATH default needs executable lookup. For a chosen driver,
    ; pass its full path both as the application and as argv[0].
    mov rcx,rbx
    lea rdx,ccDefault
    call lstrcmpW
    xor ecx,ecx
    test eax,eax
    cmovnz rcx,rbx
    lea r8,ccScratch
    call InvokeCompilerChild
    mov r12d,eax
    test edx,edx
    jz cc_child_start_failed
    test eax,eax
    jnz cc_compile_failed
    lea rcx,ccProgram
    lea rdx,ccScratch
    call lstrcpyW
    lea rcx,ccProgram
    lea rdx,ccExeSuffix
    call lstrcatW
    lea rcx,g_run_params
    lea rdx,ccQuote
    call lstrcpyW
    lea rcx,g_run_params
    lea rdx,ccProgram
    call lstrcatW
    lea rcx,g_run_params
    lea rdx,ccQuote
    call lstrcatW
    mov rax,[rsp+48]
    mov word ptr [rax],0                ; run with the source's directory as cwd
    lea rcx,ccProgram
    lea r8,ccSource
    call InvokeCompilerChild
    mov r12d,eax
    test edx,edx
    jnz short cc_clean_build
    lea rcx,ccRunErr
    jmp short cc_report_child
cc_child_start_failed:
    lea rcx,ccErr
    jmp short cc_report_child
cc_compile_failed:
    lea rcx,ccCompileErr
cc_report_child:
    call CompilerPrint
cc_clean_build:
    lea rcx,ccProgram
    lea rdx,ccScratch
    call lstrcpyW
    lea rcx,ccProgram
    call lstrlenW
    lea rdi,ccProgram
    lea rdi,[rdi+rax*2]
    mov rcx,rdi
    lea rdx,ccExeSuffix
    call lstrcpyW
    lea rcx,ccProgram
    call DeleteFileW
    mov rcx,rdi
    lea rdx,ccObjSuffix
    call lstrcpyW
    lea rcx,ccProgram
    call DeleteFileW
    lea rcx,ccScratch
    call RemoveDirectoryW
    jmp short cc_build_done
cc_build_failed:
    lea rcx,ccErr
    call CompilerPrint
    mov r12d,1
cc_build_done:
    cmp ccInteractive,0
    je short cc_return_status
    lea rcx,ccPrompt
    call CompilerPrint
    mov rcx,qword ptr [ccStartup+80]
    lea rdx,[rsp+56]
    mov r8d,8
    lea r9,[rsp+64]
    mov qword ptr [rsp+32],0
    call ReadFile
cc_return_status:
    mov eax,r12d
    add rsp,72
    pop r12
    pop rdi
    pop rsi
    pop rbx
    ret
CompileAndRun ENDP
