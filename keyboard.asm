
.include "macros.asm"

# Variables to keep track of keyboard key presses
# They are essentially booleans (0/1)
.globl up_pressed
.globl down_pressed
.globl left_pressed
.globl right_pressed
.globl b_pressed
.globl z_pressed
.globl x_pressed
.globl c_pressed


# handle_input()
#   Sets the variable contents according with button states.
#   Should be called ONCE at the beginning of the program
.globl handle_input

#############################################################

# The status of each button I use
.data

up_pressed:	.word	0
down_pressed:	.word	0
left_pressed:	.word	0
right_pressed:	.word	0
b_pressed:	.word	0
z_pressed:	.word	0
x_pressed:	.word	0
c_pressed:	.word	0



.text

# Input Handling Function
# -----------------------------------------------------

# handle_input()
#   Sets the variable contents according with button states.

handle_input:
	enter

	# Get the key state memory
	jal	input_get_keys_held
	move	t1, v0

	# Check for key states
	and	t2, t1, 0x1
	sw	t2, up_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, down_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, left_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, right_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, b_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, z_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, x_pressed

	srl	t1, t1, 1
	and	t2, t1, 0x1
	sw	t2, c_pressed

	move	v0, t2


	leave
