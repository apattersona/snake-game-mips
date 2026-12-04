.include "macros.asm"
.include "constants.asm"

.data
.globl good_x
.globl good_y
.globl bad_x
.globl bad_y

good_x: .word 10
good_y: .word 10
bad_x:  .word 20
bad_y:  .word 20
rand_state: .word 12345

.text

# Generates a pseudo-random number from 0 to 63.
# random apple placement on the 64x64 board.

rand_64:
	enter s0

	lw s0, rand_state

	# state = state * 1103515245 + 12345
	li t0, 1103515245
	multu s0, t0
	mflo s0
	addiu s0, s0, 12345
	sw s0, rand_state

	andi v0, s0, 63

	leave s0
# Returns 1 if an apple can be placed at (x, y).
# appear on open tiles and never on the snake.

apple_position_valid:
	enter s0, s1

	move s0, a0
	move s1, a1

	move a0, s0
	move a1, s1
	jal level_get_tile

	li t0, ' '
	beq v0, t0, apple_check_snake

	li t0, 's'
	bne v0, t0, apple_invalid

apple_check_snake:
	move a0, s0
	move a1, s1
	jal snake_contains
	bnez v0, apple_invalid

	li v0, 1
	leave s0, s1

apple_invalid:
	move v0, zero
	leave s0, s1

# Randomly places one good apple and one bad apple in valid locations.
# bad apple prevented from spawning on top of the good apple.

.globl apple_spawn
apple_spawn:
	enter s0, s1

apple_spawn_good:
	jal rand_64
	move s0, v0
	jal rand_64
	move s1, v0

	move a0, s0
	move a1, s1
	jal apple_position_valid
	beqz v0, apple_spawn_good

	sw s0, good_x
	sw s1, good_y

apple_spawn_bad:
	jal rand_64
	move s0, v0
	jal rand_64
	move s1, v0

	move a0, s0
	move a1, s1
	jal apple_position_valid
	beqz v0, apple_spawn_bad

	lw t0, good_x
	bne s0, t0, apple_store_bad
	lw t1, good_y
	beq s1, t1, apple_spawn_bad

apple_store_bad:
	sw s0, bad_x
	sw s1, bad_y

	leave s0, s1


# Checks whether the snake head moved onto an apple.
# Returns:
# 0 = no apple
# 1 = good apple
# 2 = bad apple

.globl apple_get_collision
apple_get_collision:
	lw t0, good_x
	bne a0, t0, apple_check_bad
	lw t1, good_y
	bne a1, t1, apple_check_bad
	li v0, 1
	jr ra

apple_check_bad:
	lw t0, bad_x
	bne a0, t0, apple_none
	lw t1, bad_y
	bne a1, t1, apple_none
	li v0, 2
	jr ra

apple_none:
	move v0, zero
	jr ra

# Draws the good apple and bad apple in different colors.

.globl apple_draw
apple_draw:
	enter

	lw t0, good_x
	lw t1, good_y
	move a0, t0
	move a1, t1
	li a2, COLOR_RED
	jal display_set_pixel

	lw t0, bad_x
	lw t1, bad_y
	move a0, t0
	move a1, t1
	li a2, COLOR_MAGENTA
	jal display_set_pixel

	leave
