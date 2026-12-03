.386
.model flat, stdcall
option casemap:none
include rules.inc
include console.inc
EXTERN maps:BYTE, gold:DWORD
PUBLIC ReadMaps, ReadBest, SaveBest, best
.data
mapName BYTE "grids.ini",0
scoreName BYTE "highscore.dat",0
here BYTE ".",0
prefix BYTE "ttb",0
tempName BYTE 260 dup(0)
raw BYTE 4096 dup(0)
best DWORD 0
countRead DWORD 0
.code
; Copy tile characters into fixed-size maps. Enforce sealed borders and
; one spawn and goal per map so neighbor indexing is always safe.
ReadMaps PROC uses ebx esi edi
    LOCAL spawns:DWORD, goals:DWORD
    invoke CreateFileA, ADDR mapName, 80000000h, 1, 0, 3, 80h, 0
    cmp eax, -1
    je invalidFile
    mov ebx, eax
    invoke ReadFile, ebx, ADDR raw, SIZEOF raw, ADDR countRead, 0
    mov esi, eax
    invoke CloseHandle, ebx
    test esi, esi
    jz invalidFile
    cmp countRead, SIZEOF raw
    jae invalidFile
    xor esi, esi
    xor edi, edi
    mov spawns, 0
    mov goals, 0
parseByte:
    cmp esi, countRead
    jae fileEnd
    mov al, raw[esi]
    inc esi
    cmp al, 13
    je parseByte
    cmp al, 10
    je parseByte
    cmp edi, CELLS * MAP_COUNT
    jae invalidFile
    mov ebx, edi
    and ebx, CELLS-1
    cmp ebx, SIDE
    jb border
    cmp ebx, CELLS-SIDE
    jae border
    and ebx, SIDE-1
    jz border
    cmp ebx, SIDE-1
    je border
    cmp al, 'P'
    jne testGoal
    inc spawns
    jmp accepted
testGoal:
    cmp al, 'X'
    jne testOther
    inc goals
    jmp accepted
testOther:
    cmp al, '.'
    je accepted
    cmp al, 'G'
    je accepted
    cmp al, 'H'
    je accepted
    cmp al, 'T'
    je accepted
    cmp al, 'Z'
    je accepted
    cmp al, ':'
    je accepted
border:
    cmp al, '#'
    jne invalidFile
accepted:
    mov maps[edi], al
    inc edi
    test edi, CELLS-1
    jnz parseByte
    cmp spawns, 1
    jne invalidFile
    cmp goals, 1
    jne invalidFile
    mov spawns, 0
    mov goals, 0
    jmp parseByte
fileEnd:
    cmp edi, CELLS * MAP_COUNT
    jne invalidFile
    mov eax, 1
    ret
invalidFile:
    xor eax, eax
    ret
ReadMaps ENDP

ReadBest PROC uses ebx esi
    invoke CreateFileA, ADDR scoreName, 80000000h, 1, 0, 3, 80h, 0
    cmp eax, -1
    je readDone
    mov ebx, eax
    invoke ReadFile, ebx, ADDR raw, 5, ADDR countRead, 0
    mov esi, eax
    invoke CloseHandle, ebx
    test esi, esi
    jz readDone
    cmp countRead, 4
    jne readDone
    mov eax, DWORD PTR raw
    cmp eax, CELLS * LAST_LAYER
    ja readDone
    mov best, eax
readDone:
    ret
ReadBest ENDP

SaveBest PROC uses ebx esi
    mov eax, gold
    cmp eax, best
    jbe saveOK
    invoke GetTempFileNameA, ADDR here, ADDR prefix, 0, ADDR tempName
    test eax, eax
    jz saveFailed
    invoke CreateFileA, ADDR tempName, 40000000h, 0, 0, 2, 80h, 0
    cmp eax, -1
    je discardTemp
    mov ebx, eax
    invoke WriteFile, ebx, ADDR gold, 4, ADDR countRead, 0
    mov esi, eax
    invoke CloseHandle, ebx
    test esi, esi
    jz discardTemp
    cmp countRead, 4
    jne discardTemp
    invoke MoveFileExA, ADDR tempName, ADDR scoreName, 9
    test eax, eax
    jz discardTemp
    mov eax, gold
    mov best, eax
saveOK:
    mov eax, 1
    ret
discardTemp:
    invoke DeleteFileA, ADDR tempName
saveFailed:
    xor eax, eax
    ret
SaveBest ENDP
END
