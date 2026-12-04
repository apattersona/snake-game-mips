.include "constants.asm"
.include "macros.asm"

.data
.globl game_status
game_status: .word 0    # 0 = playing, 1 = win, 2 = lose

.text
.globl game
game:
	enter

	# Set up the first level, snake, and apples.
	jal level_initialize
	jal snake_initialize
	jal apple_spawn

	# Prime the frame/input system before entering the main loop.
	jal wait_for_next_frame

game_loop:
	# Read input and update the game state.
	jal handle_input
	jal level_update
	jal snake_update

	# Stop the loop if the game has been won or lost.
	lw t0, game_status
	bne t0, zero, game_done

	# Draw the current frame.
	jal level_draw
	jal apple_draw
	jal snake_draw

	# Show the frame on the LED display and wait for the next frame.
	jal display_update_and_clear
	jal wait_for_next_frame
	j game_loop

game_done:
	leave
