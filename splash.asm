.386
.model flat, stdcall
option casemap:none
Clear PROTO STDCALL
PutText PROTO STDCALL
PUBLIC Splash
.data
banner BYTE "           TERMINAL TOMB+",13,10,13,10
    BYTE "#####..........______.........#####",13,10
    BYTE "#####.........|......|........#####",13,10
    BYTE "#####.........|.0..0.|-(Grr!).#####",13,10
    BYTE "#####..........VVVVVV.........#####",13,10
    BYTE "#####..........__||__.........#####",13,10
    BYTE "#####........./|....|\........#####",13,10
    BYTE "#####......../.|____|.\.......#####",13,10
    BYTE "#####..........L....L.........#####",13,10
    BYTE "#####.........................#####",13,10,13,10
    BYTE "Find two doorways, then reach the exit alive.",13,10
    BYTE "Press any key to enter, or Q to quit.",13,10,0
.code
Splash PROC
    call Clear
    mov edx, OFFSET banner
    call PutText
    ret
Splash ENDP
END
