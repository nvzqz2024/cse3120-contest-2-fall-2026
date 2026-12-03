.386
.model flat, stdcall
option casemap:none
include rules.inc

PUBLIC terrain, player, hp, gold, potion, layer, outcome, notice, maps, seed
PUBLIC NewRun, LoadLayer, Act
.data
terrain BYTE CELLS dup('.')
maps BYTE (MAP_COUNT * CELLS) dup(0)
player DWORD 0
hp DWORD MAX_HP
gold DWORD 0
potion DWORD 0
layer DWORD 1
outcome DWORD 0             ; 0 playing, 1 escaped, 2 dead
notice DWORD 0              ; index into the HUD message table
seed DWORD 1
mapIndex DWORD 0
zombies DWORD CELLS dup(0)
zCount DWORD 0
.code
; Seed once in main. Return an unsigned pseudo-random value in EAX.
RandomWord PROC
    imul eax, seed, 1664525
    add eax, 1013904223
    mov seed, eax
    shr eax, 16
    ret
RandomWord ENDP

NewRun PROC
    mov hp, MAX_HP
    mov gold, 0
    mov potion, 0
    mov layer, 1
    mov outcome, 0
    mov notice, 0
    call RandomWord
    and eax, MAP_COUNT-1
    mov mapIndex, eax
    call LoadLayer
    ret
NewRun ENDP

LoadLayer PROC uses esi edi ebx
    mov esi, mapIndex
    shl esi, 6
    xor edi, edi
    mov zCount, 0
loadCell:
    mov al, maps[esi+edi]
    cmp al, 'P'
    jne loadZombie
    mov player, edi
    mov al, '.'
loadZombie:
    cmp al, 'Z'
    jne loadGoal
    mov ebx, zCount
    mov zombies[ebx*4], edi
    inc zCount
loadGoal:
    cmp al, 'X'
    jne storeCell
    mov al, 'E'
    cmp layer, LAST_LAYER
    je storeCell
    mov al, 'D'
storeCell:
    mov terrain[edi], al
    inc edi
    cmp edi, CELLS
    jb loadCell
    ret
LoadLayer ENDP

; Each live zombie tries one random cardinal direction per spent turn.
; Z occupies a floor tile. Items, walls and other zombies block its move.
Wander PROC uses esi edi ebx
    xor esi, esi
nextZombie:
    cmp esi, zCount
    jae wanderDone
    mov ebx, zombies[esi*4]
    cmp ebx, -1
    je advanceZombie
    call RandomWord
    and eax, 3
    mov edi, ebx
    cmp eax, 0
    jne tryLeft
    add edi, SIDE
    jmp tryStep
tryLeft:
    cmp eax, 1
    jne tryRight
    dec edi
    jmp tryStep
tryRight:
    cmp eax, 2
    jne tryUp
    inc edi
    jmp tryStep
tryUp:
    sub edi, SIDE
tryStep:
    cmp edi, player
    jne tryFloor
    sub hp, HIT
    mov notice, 3
    cmp hp, 0
    jle wanderDone
    jmp advanceZombie
tryFloor:
    cmp terrain[edi], '.'
    jne advanceZombie
    mov terrain[ebx], '.'
    mov terrain[edi], 'Z'
    mov zombies[esi*4], edi
advanceZombie:
    inc esi
    jmp nextZombie
wanderDone:
    ret
Wander ENDP

; EAX = action: 0 move, 1 attack, 2 drink. EDX = signed cell offset.
Act PROC uses ebx esi
    mov notice, 0
    cmp eax, 2
    je drink
    mov ebx, player
    add ebx, edx
    cmp eax, 1
    je attackCell
    mov al, terrain[ebx]
    cmp al, '#'
    je blocked
    cmp al, ':'
    je dig
    cmp al, 'Z'
    je collide
    mov player, ebx
    cmp al, 'D'
    je ascend
    cmp al, 'E'
    je escapeTomb
    cmp al, 'G'
    je collectGold
    cmp al, 'T'
    je triggerTrap
    cmp al, 'H'
    jne spendTurn
    cmp potion, 0
    jne packFull
    mov potion, 1
    mov notice, 5
    jmp clearCell
packFull:
    mov notice, 6
    jmp spendTurn
collectGold:
    inc gold
    mov notice, 1
    jmp clearCell
triggerTrap:
    sub hp, 20
    mov notice, 2
    jmp clearCell
dig:
    mov notice, 7
clearCell:
    mov terrain[ebx], '.'
    jmp spendTurn
collide:
    sub hp, HIT
    mov notice, 3
    jmp spendTurn
blocked:
    mov notice, 4
    ret
drink:
    cmp potion, 0
    je emptyPack
    cmp hp, MAX_HP
    je fullHealth
    mov potion, 0
    add hp, POTION_HP
    cmp hp, MAX_HP
    jbe healed
    mov hp, MAX_HP
healed:
    mov notice, 8
    jmp spendTurn
emptyPack:
    mov notice, 9
    ret
fullHealth:
    mov notice, 10
    ret
attackCell:
    mov notice, 11
    xor esi, esi
checkTarget:
    cmp esi, zCount
    jae spendTurn
    cmp ebx, zombies[esi*4]
    je slay
    inc esi
    jmp checkTarget
slay:
    mov zombies[esi*4], -1
    mov terrain[ebx], '.'
    mov notice, 12
spendTurn:
    cmp hp, 0
    jle died
    call Wander
    cmp hp, 0
    jg actionDone
died:
    mov hp, 0
    mov outcome, 2
actionDone:
    ret
ascend:
    inc layer
    call RandomWord
    xor edx, edx
    mov ecx, MAP_COUNT-1
    div ecx
    mov eax, mapIndex
    lea eax, [eax+edx+1]
    and eax, MAP_COUNT-1
    mov mapIndex, eax
    call LoadLayer
    mov notice, 13
    ret
escapeTomb:
    mov outcome, 1
    ret
Act ENDP
END
