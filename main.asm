.386
.model flat, stdcall
option casemap:none
include rules.inc
include console.inc
NewRun PROTO STDCALL
Act PROTO STDCALL
ReadMaps PROTO STDCALL
ReadBest PROTO STDCALL
SaveBest PROTO STDCALL
Splash PROTO STDCALL
Draw PROTO STDCALL
Clear PROTO STDCALL
PutText PROTO STDCALL
PutNumber PROTO STDCALL
EXTERN seed:DWORD, outcome:DWORD, gold:DWORD, best:DWORD
PUBLIC hOut
.data
hOut DWORD 0
oldOut DWORD 0
hIn DWORD 0
eventData BYTE 20 dup(0)
eventsRead DWORD 0
mapError BYTE "Cannot load grids.ini. Check the four 8x8 maps in the project folder.",13,10,0
wonText BYTE "YOU ESCAPED THE TOMB!",13,10,0
lostText BYTE "THE TOMB CLAIMED YOU.",13,10,0
quitText BYTE "You left the expedition.",13,10,0
goldText BYTE "Gold collected: ",0
bestText BYTE "   Record: ",0
againText BYTE 13,10,13,10,"R  Play again     Q  Quit",13,10,0
saveError BYTE 13,10,"Could not save your new record.",13,10,0
.code
; Return a virtual-key code. Letters arrive uppercase regardless of Shift.
ReadKey PROC
readAgain:
    invoke ReadConsoleInputA, hIn, ADDR eventData, 1, ADDR eventsRead
    test eax, eax
    jz inputClosed
    cmp WORD PTR eventData, 1
    jne readAgain
    cmp DWORD PTR eventData[4], 0
    je readAgain
    movzx eax, WORD PTR eventData[10]
    ret
inputClosed:
    mov eax, 'Q'
    ret
ReadKey ENDP

main PROC
    invoke GetStdHandle, -11
    mov oldOut, eax
    mov hOut, eax
    invoke GetStdHandle, -10
    mov hIn, eax
    call ReadMaps
    test eax, eax
    jnz mapsReady
    mov edx, OFFSET mapError
    call PutText
    invoke ExitProcess, 1
mapsReady:
    invoke CreateConsoleScreenBuffer, 0C0000000h, 3, 0, 1, 0
    cmp eax, -1
    je screenReady
    mov ebx, eax
    invoke SetConsoleActiveScreenBuffer, ebx
    test eax, eax
    jnz useScreen
    invoke CloseHandle, ebx
    jmp screenReady
useScreen:
    mov hOut, ebx
screenReady:
    invoke GetTickCount
    mov seed, eax
    call ReadBest
    call Splash
    call ReadKey
    cmp eax, 'Q'
    je leaveGame
startRun:
    call NewRun
    call Clear
render:
    call Draw
getCommand:
    call ReadKey
    cmp eax, 'Q'
    je endRun
    cmp eax, 'E'
    je usePotion
    mov edx, -SIDE
    cmp eax, 'W'
    je moveHero
    cmp eax, 26h
    je swing
    mov edx, SIDE
    cmp eax, 'S'
    je moveHero
    cmp eax, 28h
    je swing
    mov edx, -1
    cmp eax, 'A'
    je moveHero
    cmp eax, 25h
    je swing
    mov edx, 1
    cmp eax, 'D'
    je moveHero
    cmp eax, 27h
    jne getCommand
swing:
    mov eax, 1
    jmp doAction
usePotion:
    mov eax, 2
    jmp doAction
moveHero:
    xor eax, eax
doAction:
    call Act
    cmp outcome, 0
    je render
endRun:
    call Clear
    mov edx, OFFSET quitText
    cmp outcome, 0
    je printResult
    mov edx, OFFSET wonText
    cmp outcome, 1
    je printResult
    mov edx, OFFSET lostText
printResult:
    call PutText
    call SaveBest
    test eax, eax
    jnz printScore
    mov edx, OFFSET saveError
    call PutText
printScore:
    mov edx, OFFSET goldText
    call PutText
    mov eax, gold
    call PutNumber
    mov edx, OFFSET bestText
    call PutText
    mov eax, best
    call PutNumber
    mov edx, OFFSET againText
    call PutText
endKey:
    call ReadKey
    cmp eax, 'R'
    je startRun
    cmp eax, 'Q'
    jne endKey
leaveGame:
    mov eax, oldOut
    cmp eax, hOut
    je quitProcess
    invoke SetConsoleActiveScreenBuffer, oldOut
    invoke CloseHandle, hOut
quitProcess:
    invoke ExitProcess, 0
main ENDP
END main
