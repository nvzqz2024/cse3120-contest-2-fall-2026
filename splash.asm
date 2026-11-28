INCLUDE Irvine32.inc

; splash.asm: This is the first program that should run for the player
; Display a visually interesting splash screen in the terminal
; Wait for player input. Q -> quit, else -> start game

.data
	splashScreen BYTE "A visually interesting splash screen should go here!",0
	quitText BYTE "Press Q to quit...",0
	playText BYTE "Press any other key to play!",0

.code
main proc
	call Clrscr

	; Load and display 3 messages
	mov edx, OFFSET splashScreen	; Load splash screen
    call WriteString				; Display splash screen
	call Crlf			; Newline \
	call Crlf
	mov edx, OFFSET quitText
    call WriteString
	call Crlf
	mov edx, OFFSET playText
    call WriteString
	call Crlf

    call ReadChar					; Wait for a key; character goes in AL
	cmp al, 'q'                   ; Check lowercase quit command

	invoke ExitProcess,0
main endp
end main
