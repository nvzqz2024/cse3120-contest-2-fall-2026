.386
.model flat, stdcall
option casemap:none
include rules.inc
include console.inc
EXTERN hOut:DWORD, player:DWORD, terrain:BYTE, hp:DWORD, gold:DWORD
EXTERN potion:DWORD, layer:DWORD, notice:DWORD, best:DWORD
PUBLIC Clear, Draw, PutText, PutNumber
.data
written DWORD 0
info BYTE 22 dup(0)
digits BYTE 11 dup(0)
cellText BYTE '.', ' ', 0
tiles BYTE 'P','#','Z','T','G','H','D','E',':','.'
colors BYTE 11,8,10,12,14,13,9,15,6,7
titleText BYTE "TERMINAL TOMB+     Layer ",0
layerTotal BYTE " / 3",13,10,13,10,0
nl BYTE 13,10,0
hpText BYTE 13,10,"HP ",0
goldText BYTE "   Gold ",0
packText BYTE "   Potion ",0
recordText BYTE "   Record ",0
controls BYTE "WASD move/dig   Arrows attack   E drink   Q end run",13,10
    BYTE "P you   # wall   : dirt   Z zombie   T trap",13,10
    BYTE "G gold  H potion D door   E exit",13,10,13,10,0
padLine BYTE "          ",13,10,0
clearMsg BYTE 60 dup(' '),0
m0 BYTE "Find the doorway. Watch the zombies.",0
m1 BYTE "Picked up one gold.",0
m2 BYTE "Trap! Lost 20 HP.",0
m3 BYTE "A zombie hit you for 15 HP.",0
m4 BYTE "Stone wall. Choose another direction.",0
m5 BYTE "Stored one potion. Press E to drink.",0
m6 BYTE "Your pack is full. The potion stays here.",0
m7 BYTE "Dug through soft dirt. The way is open.",0
m8 BYTE "Drank your potion.",0
m9 BYTE "Your pack is empty.",0
m10 BYTE "Already at full health.",0
m11 BYTE "Your attack hit empty air.",0
m12 BYTE "You defeated a zombie.",0
m13 BYTE "You climbed to the next layer.",0
messages DWORD OFFSET m0, OFFSET m1, OFFSET m2, OFFSET m3, OFFSET m4
    DWORD OFFSET m5, OFFSET m6, OFFSET m7, OFFSET m8, OFFSET m9
    DWORD OFFSET m10, OFFSET m11, OFFSET m12, OFFSET m13
.code
; EDX points to a zero-terminated string.
PutText PROC
    xor ecx, ecx
measure:
    cmp BYTE PTR [edx+ecx], 0
    je emit
    inc ecx
    jmp measure
emit:
    invoke WriteConsoleA, hOut, edx, ecx, ADDR written, 0
    ret
PutText ENDP

; Convert the unsigned integer in EAX to decimal, right to left.
PutNumber PROC uses edi ebx
    mov edi, OFFSET digits+10
    mov ebx, 10
nextDigit:
    xor edx, edx
    div ebx
    add dl, '0'
    dec edi
    mov [edi], dl
    test eax, eax
    jnz nextDigit
    mov edx, edi
    call PutText
    ret
PutNumber ENDP

Clear PROC uses ebx
    invoke SetConsoleTextAttribute, hOut, 7
    invoke GetConsoleScreenBufferInfo, hOut, ADDR info
    test eax, eax
    jz homeCursor
    movzx ebx, WORD PTR info
    movzx eax, WORD PTR info[2]
    imul ebx, eax
    invoke FillConsoleOutputCharacterA, hOut, ' ', ebx, 0, ADDR written
    invoke FillConsoleOutputAttribute, hOut, 7, ebx, 0, ADDR written
homeCursor:
    invoke SetConsoleCursorPosition, hOut, 0
    ret
Clear ENDP

Draw PROC uses esi edi
    invoke SetConsoleCursorPosition, hOut, 0
    mov edx, OFFSET titleText
    call PutText
    mov eax, layer
    call PutNumber
    mov edx, OFFSET layerTotal
    call PutText
    xor esi, esi
drawTile:
    mov al, terrain[esi]
    cmp esi, player
    jne pickColor
    mov al, 'P'
pickColor:
    mov cellText, al
    xor edi, edi
matchTile:
    cmp al, tiles[edi]
    je applyColor
    inc edi
    cmp edi, LENGTHOF tiles
    jb matchTile
    mov edi, LENGTHOF tiles-1
applyColor:
    movzx eax, colors[edi]
    invoke SetConsoleTextAttribute, hOut, eax
    mov edx, OFFSET cellText
    call PutText
    inc esi
    test esi, SIDE-1
    jnz drawTile
    mov edx, OFFSET nl
    call PutText
    cmp esi, CELLS
    jb drawTile
    invoke SetConsoleTextAttribute, hOut, 7
    mov edx, OFFSET hpText
    call PutText
    mov eax, hp
    call PutNumber
    mov edx, OFFSET goldText
    call PutText
    mov eax, gold
    call PutNumber
    mov edx, OFFSET packText
    call PutText
    mov eax, potion
    call PutNumber
    mov edx, OFFSET recordText
    call PutText
    mov eax, best
    call PutNumber
    mov edx, OFFSET padLine
    call PutText
    mov edx, OFFSET controls
    call PutText
    mov edx, OFFSET clearMsg
    call PutText
    mov eax, notice
    mov edx, messages[eax*4]
    ; Reset the cursor to the start of the message row.
    push edx
    mov edx, OFFSET carriage
    call PutText
    pop edx
    call PutText
    ret
Draw ENDP
.data
carriage BYTE 13,0
END
