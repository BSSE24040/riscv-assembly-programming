# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 5: Matrix Multiplication (3x3)
# Name:Muhammad Mahad Ashfaq
# Roll#: BSSE-24040
# a little bit explaination of the question:
# ============================================================
#pre-initialized 3x3 matrices A and B, computes C = A x B,
# prints all three matrices.
# ============================================================

.section .data
# Matrix A (row-major)
matA: .word 1, 2, 3
.word 4, 5, 6
.word 7, 8, 9

# Matrix B (row-major)
matB: .word 9, 8, 7
.word 6, 5, 4
.word 3, 2, 1

# Matrix C result (36 bytes)
matC: .space 36

msg_A: .asciz "Matrix A:\n"
msg_B: .asciz "Matrix B:\n"
msg_C: .asciz "Product (A x B):\n"
space: .asciz " "
newline:.asciz "\n"
outbuf: .space 20

.section .text
.global _start

_start:
# ----- Computing  C = A * B basically-----

li s0, 0

outer_i:
li t0, 3
bge s0, t0, print_matrices

li s1, 0

outer_j:
li t0, 3
bge s1, t0, next_i

li s2, 0
li s3, 0

inner_k:
li t0, 3
bge s2, t0, store_c

# A[i][k]: offset=(i*3 + k) * 4
li t0, 3
mul t1, s0, t0
add t1, t1, s2
slli t1, t1, 2
la t2, matA
add t2, t2, t1
lw t3, 0(t2)

# B[k][j]: offset=(k*3 + j) * 4
mul t4, s2, t0
add t4, t4, s1
slli t4, t4, 2
la t5, matB
add t5, t5, t4
lw t6, 0(t5)

mul t3, t3, t6
add s3, s3, t3

addi s2, s2, 1
j inner_k

store_c:
# C[i][j]: offset=(i*3 + j) * 4
li t0, 3
mul t1, s0, t0
add t1, t1, s1
slli t1, t1, 2
la t2, matC
add t2, t2, t1
sw s3, 0(t2)

addi s1, s1, 1
j outer_j

next_i:
addi s0, s0, 1
j outer_i

# -----printing all three matrices -----
print_matrices:

# print Matrix A
la a1, msg_A
li a2, 10
li a0, 1
li a7, 64
ecallq

la a0, matA  #loading the address of matrix a 
jal ra, print_matrix  #jumping to the print function 

# Print Matrix B
la a1, msg_B
li a2, 10
li a0, 1
li a7, 64
ecall

la a0, matB
jal ra, print_matrix

# Print Matrix C
la a1, msg_C
li a2, 17
li a0, 1
li a7, 64
ecall

la a0, matC
jal ra, print_matrix

li a0, 0
li a7, 93
ecall


# print_matrix: Print a 3x3 matrix row by row
# Arguments: a0=pointer to matrix (9 words)
# ============================================================

print_matrix:
addi sp, sp, -16
sw ra, 0(sp)
sw s0, 4(sp)
sw s1, 8(sp)

mv s0, a0
li s1, 0

pm_loop:
li t0, 9
bge s1, t0, pm_done

 #Loading the  element
slli t1, s1, 2
add t1, s0, t1
lw a1, 0(t1)

#printing the number
la a0, outbuf
jal ra, itoa
li a0, 1
la a1, outbuf
mv a2, t0
li a7, 64
ecall

#after every 3rd element, print newline else print space
addi t2, s1, 1
li t3, 3
rem t4, t2, t3
bnez t4, pm_space

la a1, newline
li a2, 1
li a0, 1
li a7, 64
ecall
j pm_next

pm_space:
la a1, space
li a2, 1
li a0, 1
li a7, 64
ecall

pm_next:
addi s1, s1, 1
j pm_loop

pm_done:
lw ra, 0(sp)
lw s0, 4(sp)
lw s1, 8(sp)
addi sp, sp, 16
ret

#description about what is present in which register
# ============================================================
# itoa: integer->string
# a0=buffer ptr, a1=integer ->t0= length
# ============================================================
itoa:
mv t0, a0
mv t1, a1
li t2, 0
li t3, 0

# 0 case 

bnez t1, itoa_chk
li t4, 48
sb t4, 0(t0)
li t0, 1
ret
 #negative check 
itoa_chk:
bgez t1, itoa_cvt
li t3, 1
neg t1, t1
li t4, 45
sb t4, 0(t0)
addi t0, t0, 1
li t2, 1

itoa_cvt:
addi sp, sp, -24
mv t4, sp
li t5, 0


# the modulus and division stuff
itoa_dl:
beqz t1, itoa_dd
li t6, 10
rem a0, t1, t6
div t1, t1, t6
addi a0, a0, 48
sb a0, 0(t4)
addi t4, t4, 1
addi t5, t5, 1
j itoa_dl

itoa_dd:
addi t4, t4, -1

itoa_rv:
beqz t5, itoa_rvd
lbu a0, 0(t4)
sb a0, 0(t0)
addi t0, t0, 1
addi t4, t4, -1
addi t5, t5, -1
addi t2, t2, 1
j itoa_rv

itoa_rvd:
addi sp, sp, 24
mv t0, t2
ret
