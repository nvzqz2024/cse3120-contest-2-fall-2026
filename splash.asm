INCLUDE Irvine32.inc

; splash.asm: This is the first program that should run for the player
; Display a visually interesting splash screen in the terminal
; Wait for player input. Q -> quit, else -> start game

.data
	splashScreen BYTE "A visually interesting splash screen should go here!",0
	quitText BYTE "Press Q to quit...",0
	quitting BYTE "Quitting game...",0
	playText BYTE "Press any other key to play!",0

	debugCelebration BYTE "You chose to play the game! Hooray!"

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
	call Crlf

    call ReadChar					; Wait for a key; character goes in AL
	cmp al, 'q'						; Check lowercase quit command
	je quitGame
    cmp al, 'Q'						; Check uppercase quit command
    je quitGame

	jmp gameStart

	quitGame:
		mov edx, OFFSET quitting
		call WriteString
		exit                          ; End the game

	gameStart:
		mov edx, OFFSET debugCelebration
		call WriteString
		; This is where a game loop asm file should come into play

	invoke ExitProcess,0
main endp
end main
