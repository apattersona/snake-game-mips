.include "macros.asm"
.include "constants.asm"

.data

snake_length:      .word 1
snake_direction:   .word 3
snake_growth:      .word 0
snake_goal_count:  .word 0

snake_x: .space 4096
snake_y: .space 4096

move_timer: .word 0
move_delay: .word 8

.text

# Finds the starting tile 's' in the current level and places the snake there.
# Also resets the snake length, direction, speed, and per-level progress.

.globl snake_initialize
snake_initialize:
	enter s0, s1

	li t0, 1
	sw t0, snake_length
	li t0, 3
	sw t0, snake_direction
	sw zero, snake_growth
	sw zero, snake_goal_count
	sw zero, move_timer
	li t0, 8
	sw t0, move_delay

	lw s0, current_level_ptr
	li s1, 0

snake_find_start:
	li t0, 4096
	beq s1, t0, snake_init_done

	add t1, s0, s1
	lb t2, 0(t1)

	li t3, 's'
	beq t2, t3, snake_found_start

	addi s1, s1, 1
	j snake_find_start

snake_found_start:
	andi t4, s1, 63
	srl t5, s1, 6

	la t6, snake_x
	sw t4, 0(t6)

	la t6, snake_y
	sw t5, 0(t6)

snake_init_done:
	leave s0, s1

# Updates snake direction from player input.
# Opposite-direction input is ignored so the snake cannot reverse into itself.

snake_update_direction:
	lw t0, snake_direction

	lw t1, up_pressed
	beqz t1, snake_check_down
	li t2, 1
	beq t0, t2, snake_check_down
	sw zero, snake_direction
	jr ra

snake_check_down:
	lw t1, down_pressed
	beqz t1, snake_check_left
	beqz t0, snake_check_left
	li t2, 1
	sw t2, snake_direction
	jr ra

snake_check_left:
	lw t1, left_pressed
	beqz t1, snake_check_right
	li t2, 3
	beq t0, t2, snake_check_right
	li t2, 2
	sw t2, snake_direction
	jr ra

snake_check_right:
	lw t1, right_pressed
	beqz t1, snake_update_direction_done
	li t2, 2
	beq t0, t2, snake_update_direction_done
	li t2, 3
	sw t2, snake_direction

snake_update_direction_done:
	jr ra

# Returns 1 if the snake currently occupies (x, y), otherwise returns 0.
# Used to stop apples from spawning on the snake.

.globl snake_contains
snake_contains:
	enter s0, s1, s2

	move s0, a0
	move s1, a1
	lw s2, snake_length
	li t0, 0

snake_contains_loop:
	beq t0, s2, snake_contains_no

	la t1, snake_x
	sll t2, t0, 2
	add t1, t1, t2
	lw t3, 0(t1)
	bne t3, s0, snake_contains_next

	la t1, snake_y
	add t1, t1, t2
	lw t4, 0(t1)
	bne t4, s1, snake_contains_next

	li v0, 1
	leave s0, s1, s2

snake_contains_next:
	addi t0, t0, 1
	j snake_contains_loop

snake_contains_no:
	move v0, zero
	leave s0, s1, s2

# Returns 1 if the next head position would collide with the snake body.
# If the snake is not growing this move, the tail is ignored because it moves away.

snake_hits_self:
	enter s0, s1, s2, s3

	move s0, a0
	move s1, a1
	move s2, a2

	lw s3, snake_length
	beqz s2, snake_ignore_tail
	j snake_hits_loop_setup

snake_ignore_tail:
	addi s3, s3, -1

snake_hits_loop_setup:
	li t0, 0

snake_hits_loop:
	beq t0, s3, snake_hits_no

	la t1, snake_x
	sll t2, t0, 2
	add t1, t1, t2
	lw t3, 0(t1)
	bne t3, s0, snake_hits_next

	la t1, snake_y
	add t1, t1, t2
	lw t4, 0(t1)
	bne t4, s1, snake_hits_next

	li v0, 1
	leave s0, s1, s2, s3

snake_hits_next:
	addi t0, t0, 1
	j snake_hits_loop

snake_hits_no:
	move v0, zero
	leave s0, s1, s2, s3

# Moves every snake segment forward and places the new head position.
# If a2 = 1, the tail is not removed, which makes the snake grow by one segment.

snake_shift_and_move:
	enter s0, s1, s2

	move s0, a0
	move s1, a1
	lw s2, snake_length

	beqz a2, snake_shift_loop_setup
	addi s2, s2, 1
	sw s2, snake_length

snake_shift_loop_setup:
	addi t0, s2, -1

snake_shift_loop:
	blez t0, snake_write_head

	la t1, snake_x
	sll t2, t0, 2
	add t1, t1, t2
	lw t3, -4(t1)
	sw t3, 0(t1)

	la t1, snake_y
	add t1, t1, t2
	lw t3, -4(t1)
	sw t3, 0(t1)

	addi t0, t0, -1
	j snake_shift_loop

snake_write_head:
	la t1, snake_x
	sw s0, 0(t1)
	la t1, snake_y
	sw s1, 0(t1)

	leave s0, s1, s2

snake_lose:
	li t0, 2
	sw t0, game_status
	jr ra

# Shrinks the snake by one segment.
# If the snake is already length 1, the game is lost.

snake_shrink_one:
	lw t0, snake_length
	ble t0, 1, snake_lose
	addi t0, t0, -1
	sw t0, snake_length
	jr ra
	
# Shrinks the snake by two segments for a bad apple.
# If the snake is too short to shrink, the game is lost.

snake_shrink_two:
	lw t0, snake_length
	ble t0, 2, snake_lose
	addi t0, t0, -2
	sw t0, snake_length
	jr ra

# Handles the full snake update for one frame:
# reads movement direction
# moves the snake after enough frames have passed
# checks walls, doors, self-collision, and apples
# grows on good apples
#  shrinks on bad apples and collisions
# speeds up after good apples
# advances to the next level after enough good apples

.globl snake_update
snake_update:
	enter s0, s1, s2, s3, s4, s5

	jal snake_update_direction

	lw t0, move_timer
	addi t0, t0, 1
	sw t0, move_timer

	lw t1, move_delay
	blt t0, t1, snake_update_done

	sw zero, move_timer

	la t2, snake_x
	lw s0, 0(t2)
	la t2, snake_y
	lw s1, 0(t2)

	lw s2, snake_direction

	move s3, s0
	move s4, s1

	beqz s2, snake_move_up
	li t0, 1
	beq s2, t0, snake_move_down
	li t0, 2
	beq s2, t0, snake_move_left
	addi s3, s3, 1
	j snake_move_ready

snake_move_up:
	addi s4, s4, -1
	j snake_move_ready

snake_move_down:
	addi s4, s4, 1
	j snake_move_ready

snake_move_left:
	addi s3, s3, -1

snake_move_ready:
	lw s5, snake_growth
	li t9, 0
	blez s5, snake_growth_ready
	addi s5, s5, -1
	sw s5, snake_growth
	li t9, 1

snake_growth_ready:
	move a0, s3
	move a1, s4
	jal level_is_blocked
	bnez v0, snake_hit_obstacle

	move a0, s3
	move a1, s4
	move a2, t9
	jal snake_hits_self
	bnez v0, snake_hit_obstacle

	move a0, s3
	move a1, s4
	jal apple_get_collision
	move s2, v0

	move a0, s3
	move a1, s4
	move a2, t9
	jal snake_shift_and_move

	li t1, 1
	beq s2, t1, snake_ate_good
	li t1, 2
	beq s2, t1, snake_ate_bad
	j snake_update_done

snake_ate_good:
	lw t2, snake_growth
	addi t2, t2, 2
	sw t2, snake_growth

	lw t2, snake_goal_count
	addi t2, t2, 1
	sw t2, snake_goal_count

	lw t3, move_delay
	ble t3, 2, snake_check_level_goal
	addi t3, t3, -1
	sw t3, move_delay

snake_check_level_goal:
	lw t2, snake_goal_count
	li t3, 5
	blt t2, t3, snake_respawn_apples

	jal level_advance
	beqz v0, snake_win_game

	jal snake_initialize
	jal apple_spawn
	j snake_update_done

snake_respawn_apples:
	jal apple_spawn
	j snake_update_done

snake_ate_bad:
	lw t1, snake_goal_count
	blez t1, snake_bad_shrink
	addi t1, t1, -1
	sw t1, snake_goal_count

snake_bad_shrink:
	jal snake_shrink_two
	lw t0, game_status
	bnez t0, snake_update_done
	jal apple_spawn
	j snake_update_done

snake_hit_obstacle:
	jal snake_shrink_one

snake_update_done:
	leave s0, s1, s2, s3, s4, s5

snake_win_game:
	li t0, 1
	sw t0, game_status
	j snake_update_done

# Draws every segment of the snake on the LED display.

.globl snake_draw
snake_draw:
	enter s0, s1

	lw s0, snake_length
	li s1, 0

snake_draw_loop:
	beq s1, s0, snake_draw_done

	la t0, snake_x
	sll t1, s1, 2
	add t0, t0, t1
	lw t2, 0(t0)

	la t0, snake_y
	add t0, t0, t1
	lw t3, 0(t0)

	move a0, t2
	move a1, t3
	li a2, COLOR_GREEN
	jal display_set_pixel

	addi s1, s1, 1
	j snake_draw_loop

snake_draw_done:
	leave s0, s1
