# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 2: Digit to Square (Loop Practice)
# Name:Muhammad Mahad Ashfaq
# Roll#: BSSE-24040
#a little bit explaination of the question:
# ============================================================
#reads a single digit (0-9), prints i^2 for i = 0..digit
# ============================================================

.section .data
prompt: .asciz "Enter a digit (0-9): "
err_msg: .asciz "Error: Input is not a digit (0-9).\n"
caret: .asciz "^2 = "
newline: .asciz "\n"
outbuf: .space 12

.section .text
.global _start

_start:
   # ----- printing the  prompt -----
la a1, prompt
li a2, 21
li a0, 1
li a7, 64
ecall

   # -----reading  the character -----
la a1, outbuf
li a2, 4
li a0, 0
li a7, 63
ecall

   # -----validating part: should must be between 0 and 9 -----
la t0, outbuf
lbu t1, 0(t0)

li t2, 48
li t3, 57
blt t1, t2, invalid_input
bgt t1, t3, invalid_input

    # -----converting char to integer -----
sub s0, t1, t2

     # -----loop: i from 0 to s0 -----
li s1, 0

loop:
bgt s1, s0, done

    # printing i
addi t0, s1, 48
la t1, outbuf
sb t0, 0(t1)
li a0, 1
la a1, outbuf
li a2, 1
li a7, 64
ecall

    # printing  "^2 = "
la a1, caret
li a2, 5
li a0, 1
li a7, 64
ecall

    # Computing  i^2
mul t0, s1, s1

# Print i^2 (handle two-digit numbers: max 9^2=81)
la t1, outbuf
li t2, 10
blt t0, t2, single_digit

   # for two digit number
div t3, t0, t2
rem t4, t0, t2
addi t3, t3, 48
addi t4, t4, 48
sb t3, 0(t1)
sb t4, 1(t1)
li a0, 1
la a1, outbuf
li a2, 2
li a7, 64
ecall
j print_newline


   # for single digit

single_digit:
addi t0, t0, 48
sb t0, 0(t1)
li a0, 1
la a1, outbuf
li a2, 1
li a7, 64
ecall

    #for printing the newline
print_newline:
la a1, newline
li a2, 1
li a0, 1
li a7, 64
ecall

addi s1, s1, 1
j loop

done:
li a0, 0
li a7, 93
ecall

# printing the invalid statement

invalid_input:
la a1, err_msg
li a2, 36
li a0, 1
li a7, 64
ecall


  # exiting
li a0, 1
li a7, 93
ecall
