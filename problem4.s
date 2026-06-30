# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 4: Bubble Sort
# Name:Muhammad Mahad Ashfaq
# Roll#: BSSE-24040
#a little bit explaination of the question:
# ============================================================
#reads N integers (max 20), sorts ascending via Bubble Sort,
# prints the sorted array.
# ============================================================

.section .data
prompt_n: .asciz "Enter number of elements (max 20): "
prompt_el: .asciz "Enter element: "
msg_sorted: .asciz "Sorted array: "
space: .asciz " "
newline: .asciz "\n"
array: .space 80
inbuf: .space 24
outbuf: .space 24

.section .text
.global _start

_start:
# -----printing the prompt for N -----
la a1, prompt_n
li a2, 35
li a0, 1
li a7, 64
ecall

# -----reading N -----
li a0, 0
la a1, inbuf
li a2, 4
li a7, 63
ecall

mv t0, a0

la a0, inbuf
mv a1, t0
jal ra, atoi  #converting to integer
mv s0, a0

#set N to 20 even if greater then 20
li t0, 20
blt s0, t0, read_elements
li s0, 20

read_elements:
li s1, 0
la s2, array

read_loop:
bge s1, s0, sort_start

#printing the statement  "Enter element: "
la a1, prompt_el
li a2, 16
li a0, 1
li a7, 64
ecall

#reading the value
li a0, 0
la a1, inbuf
li a2, 12
li a7, 63
ecall
mv t0, a0

la a0, inbuf
mv a1, t0
jal ra, atoi  #conversion to int 

#store in array[i]
slli t1, s1, 2
add t2, s2, t1
sw a0, 0(t2)

addi s1, s1, 1
j read_loop

# -----bubble Sort -----
sort_start:
li s3, 0

outer_loop:
addi t0, s0, -1
bge s3, t0, print_result

li s4, 0

inner_loop:
addi t0, s0, -1
sub t0, t0, s3
bge s4, t0, outer_done

#computing the index
slli t1, s4, 2
add t2, s2, t1
addi t3, t2, 4

lw t4, 0(t2)  
lw t5, 0(t3)

ble t4, t5, no_swap #if already less then no change

#swapping point 
sw t5, 0(t2)
sw t4, 0(t3)

no_swap:
addi s4, s4, 1
j inner_loop

outer_done:
addi s3, s3, 1
j outer_loop

# -----printing the sorted array -----
print_result:
la a1, msg_sorted
li a2, 14
li a0, 1
li a7, 64
ecall

li s1, 0

print_loop:
bge s1, s0, print_done

slli t0, s1, 2
add t0, s2, t0
lw a1, 0(t0)

la a0, outbuf
jal ra, itoa
li a0, 1
la a1, outbuf
mv a2, t0
li a7, 64
ecall

#printing the space
la a1, space
li a2, 1
li a0, 1
li a7, 64
ecall

addi s1, s1, 1
j print_loop

print_done:  #printing new line
la a1, newline
li a2, 1
li a0, 1
li a7, 64
ecall

        #exit 
li a0, 0
li a7, 93
ecall

# ============================================================
# atoi:string to integer
# a0=string pointer,a1=length,a0=integer
# ============================================================
atoi:
mv t0, a0
li t1, 0
li t2, 0

lbu t4, 0(t0)
li t5, 45
bne t4, t5, atoi_loop
li t2, 1
addi t0, t0, 1
addi a1, a1, -1

atoi_loop:
beqz a1, atoi_done
lbu t4, 0(t0)
li t5, 10
beq t4, t5, atoi_done
li t5, 13
beq t4, t5, atoi_done
li t5, 32
beq t4, t5, atoi_done
li t5, 48
sub t4, t4, t5
li t5, 10
mul t1, t1, t5
add t1, t1, t4
addi t0, t0, 1
addi a1, a1, -1
j atoi_loop

atoi_done:
beqz t2, atoi_pos
neg t1, t1

atoi_pos:
mv a0, t1
ret

#description about what is present in which register
# ============================================================
# itoa: integer -> string
# a0 = output buffer ptr, a1 = integer -> t0 = length
# ============================================================
itoa:
mv t0, a0
mv t1, a1
li t2, 0
li t3, 0


     # 0 handling case
bnez t1, itoa_chk_neg    
li t4, 48
sb t4, 0(t0)
li t0, 1
ret

     #negative check 
itoa_chk_neg:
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

itoa_dloop:
beqz t1, itoa_ddone
li t6, 10
rem a0, t1, t6  #modulus
div t1, t1, t6   #removing the tens unit digit 
addi a0, a0, 48
sb a0, 0(t4)
addi t4, t4, 1
addi t5, t5, 1
j itoa_dloop

itoa_ddone:
addi t4, t4, -1

#reversing the string as we did in other problems as well
itoa_rev:
beqz t5, itoa_revdone
lbu a0, 0(t4)
sb a0, 0(t0)
addi t0, t0, 1
addi t4, t4, -1
addi t5, t5, -1
addi t2, t2, 1
j itoa_rev

itoa_revdone:
addi sp, sp, 24
mv t0, t2
ret
