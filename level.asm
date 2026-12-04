.include "macros.asm"
.include "constants.asm"

.data
.globl current_level_index
.globl current_level_ptr
.globl door_state

current_level_index: .word 0
current_level_ptr:   .word 0
door_state:          .word 0
door_toggle_timer:   .word 0

.text

.globl level_initialize
# Initializes the game to the first level and resets door state.
level_initialize:
	enter

	la t0, levels
	sw t0, current_level_ptr
	li t1, 0
	sw t1, current_level_index
	sw t1, door_state
	sw t1, door_toggle_timer

	leave

.globl level_update
# Checks for a b-key press and toggles all doors with a small cooldown.
level_update:
	enter

	lw t0, door_toggle_timer
	blez t0, check_b_key
	addi t0, t0, -1
	sw t0, door_toggle_timer

check_b_key:
	jal input_get_keys_pressed
	andi t1, v0, KEY_B
	beq t1, zero, level_update_done

	lw t2, door_toggle_timer
	bgtz t2, level_update_done

	lw t3, door_state
	xori t3, t3, 1
	sw t3, door_state

	li t4, 8
	sw t4, door_toggle_timer

level_update_done:
	leave

# Returns the character stored at (x, y) in the current level.
# Out-of-bounds positions are treated as walls.

.globl level_get_tile
level_get_tile:
	blt a0, 0, level_get_wall
	bge a0, 64, level_get_wall
	blt a1, 0, level_get_wall
	bge a1, 64, level_get_wall

	lw t0, current_level_ptr
	mul t1, a1, 64
	add t1, t1, a0
	add t0, t0, t1
	lb v0, 0(t0)
	jr ra

level_get_wall:
	li v0, 'x'
	jr ra

# Returns 1 if the tile at (x, y) should block the snake.
# Walls always block.
# Lowercase d blocks when doors are closed.
# Uppercase D blocks when doors are open.

.globl level_is_blocked
level_is_blocked:
	enter

	jal level_get_tile

	li t0, 'x'
	beq v0, t0, blocked_yes

	li t0, 'd'
	beq v0, t0, check_door_d

	li t0, 'D'
	beq v0, t0, check_door_D

	move v0, zero
	leave

check_door_d:
	lw t1, door_state
	xori v0, t1, 1
	leave

check_door_D:
	lw v0, door_state
	leave

blocked_yes:
	li v0, 1
	leave

# Moves to the next level.
# Returns v0 = 1 if another level exists, or v0 = 0 if the player finished the last level.

.globl level_advance
level_advance:
	enter

	lw t0, current_level_index
	addi t0, t0, 1
	li t1, 3
	bge t0, t1, no_more_levels

	sw t0, current_level_index
	la t2, levels
	li t3, 4096
	mul t4, t0, t3
	add t2, t2, t4
	sw t2, current_level_ptr

	li t5, 0
	sw t5, door_state
	sw t5, door_toggle_timer

	li v0, 1
	leave

no_more_levels:
	move v0, zero
	leave

# Draws the current 64x64 level.
# Walls and doors are drawn in different colors based on the level data.

.globl level_draw
level_draw:
	enter s0, s1, s2, s3

	lw s0, current_level_ptr
	li s1, 0

draw_loop:
	li t0, 4096
	beq s1, t0, draw_done

	add t1, s0, s1
	lb s2, 0(t1)

	rem t2, s1, 64
	div t3, s1, 64

	li s3, COLOR_BLACK

	li t4, 'x'
	beq s2, t4, draw_wall

	li t4, 'd'
	beq s2, t4, draw_small_d

	li t4, 'D'
	beq s2, t4, draw_big_d

	j draw_pixel

draw_wall:
	li s3, COLOR_BLUE
	j draw_pixel

draw_small_d:
	lw t5, door_state
	beq t5, zero, draw_closed
	li s3, COLOR_BLACK
	j draw_pixel

draw_big_d:
	lw t5, door_state
	beq t5, zero, draw_open
	li s3, COLOR_ORANGE
	j draw_pixel

draw_closed:
	li s3, COLOR_ORANGE
	j draw_pixel

draw_open:
	li s3, COLOR_BLACK

draw_pixel:
	move a0, t2
	move a1, t3
	move a2, s3
	jal display_set_pixel

	addi s1, s1, 1
	j draw_loop

draw_done:
	leave s0, s1, s2, s3
