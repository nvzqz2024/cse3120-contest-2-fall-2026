INCLUDE Irvine32.inc

; splash.asm: This is the first program that should run for the player
; Display a visually interesting splash screen in the terminal
; Wait for player input. Q -> quit, else -> start game

.data
	splashScreen BYTE "A visually interesting splash screen should go here!"

.code
main proc
	call Clrscr
	mov edx, OFFSET splashScreen	; Load splash screen
    call WriteString				; Display splash screen
    call ReadChar					; Wait for a key; character goes in AL

	invoke ExitProcess,0
main endp
end main