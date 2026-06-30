# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 6: Character Frequency Counter
# Name:Muhammad Mahad Ashfaq
# Roll#: BSSE-24040
# a little bit explaination of the question:
# ============================================================
#reads a string (max 200 chars), counts lowercase letter
# frequencies, prints frequency table for non-zero counts.
# ============================================================

.section .data
prompt: .asciz "Enter a string: "
msg_freq: .asciz "Frequency:\n"
colon_sp: .asciz ": "
newline: .asciz "\n"
buffer: .space 204
freq: .space 104
outbuf: .space 20

.section .text
.global _start

_start:
# -----frequency array being initialized by 0-----
la t0, freq
li t1, 26
li t2, 0

zero_loop:
beqz t1, zero_done
sw t2, 0(t0)
addi t0, t0, 4
addi t1, t1, -1
j zero_loop

zero_done:

# ----- Printing the  prompt -----
la a1, prompt
li a2, 16
li a0, 1
li a7, 64
ecall

# ----- Reading the  string -----
li a0, 0
la a1, buffer
li a2, 202
li a7, 63
ecall
mv s0, a0

# -----counting  lowercase letters -----
la s1, buffer
mv s2, s0

count_loop:
beqz s2, count_done
lbu t0, 0(s1)

li t1, 97
blt t0, t1, skip_char

li t1, 122
bgt t0, t1, skip_char

li t1, 97
sub t2, t0, t1
slli t3, t2, 2
la t4, freq
add t4, t4, t3
lw t5, 0(t4)    
addi t5, t5, 1
sw t5, 0(t4)

skip_char:
addi s1, s1, 1
addi s2, s2, -1
j count_loop

count_done:

# ----- Printing the  "Frequency:" header -----
la a1, msg_freq
li a2, 11
li a0, 1
li a7, 64
ecall

# -----printing the  freq table -----
li s3, 0

print_loop:
li t0, 26
bge s3, t0, print_done

slli t1, s3, 2
la t2, freq
add t2, t2, t1
lw t3, 0(t2)

beqz t3, skip_print

addi t4, s3, 97
la t5, outbuf
sb t4, 0(t5)

li a0, 1
la a1, outbuf
li a2, 1
li a7, 64
ecall

la a1, colon_sp
li a2, 2
li a0, 1
li a7, 64
ecall

la a0, outbuf
mv a1, t3
jal ra, itoa

li a0, 1
la a1, outbuf
mv a2, t0
li a7, 64
ecall

la a1, newline
li a2, 1
li a0, 1
li a7, 64
ecall

skip_print:
addi s3, s3, 1
j print_loop

print_done:
li a0, 0
li a7, 93
ecall


#description about what is present in which register
# ============================================================
# itoa: integer -> string
# a0 = buffer ptr, a1 = integer -> t0 = length
# ============================================================
itoa:
mv t0, a0
mv t1, a1
li t2, 0
li t3, 0

bnez t1, itoa_chk
li t4, 48
sb t4, 0(t0)
li t0, 1
ret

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
