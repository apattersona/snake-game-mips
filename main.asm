.text
.globl main
main:
	# Start the snake game.
	jal game

	# Exit program cleanly.
	li v0, 10
	syscall


