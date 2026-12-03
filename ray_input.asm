.386
.model flat, stdcall
option casemap:none
Act PROTO STDCALL
.code
; C supplies two stack arguments. Act takes those same values in registers.
TakeTurn PROC STDCALL actionKind:DWORD, cellOffset:SDWORD
    mov eax, actionKind
    mov edx, cellOffset
    call Act
    ret
TakeTurn ENDP
END
