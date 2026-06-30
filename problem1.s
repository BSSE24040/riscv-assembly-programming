# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 1: Basic Arithmetic
#Name:Muhammad Mahad Ashfaq
# Roll#: BSSE-24040
# a little bit explaination of the question:
# ============================================================
#reads two integers,computes sum, difference product, quotient
# ============================================================

# the data section 


.section .data
prompt1: .asciz "Enter first integer: "
prompt2: .asciz "Enter second integer: "
msg_sum: .asciz "Sum: "
msg_diff: .asciz "Difference: "
msg_prod: .asciz "Product: "
msg_quot: .asciz "Quotient: "
newline: .asciz "\n"
buf1: .space 20
buf2: .space 20
outbuf: .space 24

.section .text
.global _start

_start:  
# -----printing the first prompt "Enter first integer: " -----
la a1, prompt1
li a2, 21
li a0, 1
li a7, 64
ecall

# ----reading the  first number string -----
li a0, 0
la a1, buf1
li a2, 20
li a7, 63
ecall
mv t5, a0

#converting buf1 to integer,will be stored in s0
la a0, buf1
mv a1, t5
jal ra, atoi
mv s0, a0

# -----printing the second prompt "Enter second integer: " -----
la a1, prompt2
li a2, 22
li a0, 1
li a7, 64
ecall

# ----reading the second number string -----
li a0, 0
la a1, buf2
li a2, 20
li a7, 63
ecall
mv t5, a0

#converting  buf2 to integer,will be stored in s1
la a0, buf2
mv a1, t5
jal ra, atoi
mv s1, a0

#Sum statement printing
la a1, msg_sum
li a2, 5
li a0, 1
li a7, 64
ecall

add t0, s0, s1
la a0, outbuf
mv a1, t0
jal ra, itoa  #jumping to the integer to string label


#printing the output
li a0, 1
la a1, outbuf
mv a2, t0
li a7, 64
ecall

la a1, newline  #printing newline 
li a2, 1
li a0, 1
li a7, 64
ecall

# ----- now in the same way Difference -----
la a1, msg_diff
li a2, 12
li a0, 1
li a7, 64
ecall

sub t0, s0, s1
la a0, outbuf
mv a1, t0
jal ra, itoa  #itoa jump


#output printing
li a0, 1
la a1, outbuf   
mv a2, t0
li a7, 64
ecall

la a1, newline  #printing newline
li a2, 1
li a0, 1
li a7, 64
ecall

# ----- now Product -----
la a1, msg_prod
li a2, 9
li a0, 1
li a7, 64
ecall

mul t0, s0, s1
la a0, outbuf
mv a1, t0
jal ra, itoa

li a0, 1
la a1, outbuf
mv a2, t0
li a7, 64
ecall

la a1, newline  #printing new line 
li a2, 1
li a0, 1
li a7, 64
ecall

# ----- now Quotient -----
la a1, msg_quot
li a2, 9
li a0, 1
li a7, 64
ecall

div t0, s0, s1
la a0, outbuf
mv a1, t0
jal ra, itoa


li a0, 1
la a1, outbuf
mv a2, t0
li a7, 64
ecall

        #printing newline 
la a1, newline
li a2, 1
li a0, 1
li a7, 64
ecall

# -----exiting -----
li a0, 0
li a7, 93
ecall


# atoi: Convert ASCII string to integer
# arguments: a0 = pointer to string, a1 = length (bytes read)
# returns: a0 = integer value
# handles optional leading '-' for negative numbers

atoi:
mv t0, a0
li t1, 0
li t2, 0
li t3, 0

#check for negative sign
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
li t5, 48
sub t4, t4, t5
li t5, 10
mul t1, t1, t5
add t1, t1, t4
addi t0, t0, 1
addi a1, a1, -1
j atoi_loop

atoi_done:
beqz t2, atoi_positive
neg t1, t1

atoi_positive:
mv a0, t1
ret


#description about what is present in which register
#itoa :convert integer to ASCII string
#arguments: a0=pointer to output buffer, a1=integer
#returns: t0=number of characters written
#handles negative numbers


itoa:
mv t0, a0
mv t1, a1
li t2, 0
li t3, 0

#handling zero
bnez t1, itoa_check_neg
li t4, 48
sb t4, 0(t0)
li t0, 1
ret
  #negative checking
itoa_check_neg:
bgez t1, itoa_convert
li t3, 1
neg t1, t1
li t4, 45
sb t4, 0(t0)
addi t0, t0, 1
li t2, 1

itoa_convert:
addi sp, sp, -24   
mv t4, sp
li t5, 0



#converting from int to string
itoa_digit_loop:
beqz t1, itoa_digit_done
li t6, 10
rem a0, t1, t6  #mod basically(%)
div t1, t1, t6 #dividing to remove the units digit
addi a0, a0, 48  # converting to ASCII
sb a0, 0(t4)   
addi t4, t4, 1
addi t5, t5, 1
j itoa_digit_loop  

itoa_digit_done:
addi t4, t4, -1

   #now reversing the string 
itoa_reverse:
beqz t5, itoa_reverse_done
lbu a0, 0(t4)  #load from stack
sb a0, 0(t0)   #store it
addi t0, t0, 1
addi t4, t4, -1
addi t5, t5, -1
addi t2, t2, 1
j itoa_reverse

itoa_reverse_done:
addi sp, sp, 24
mv t0, t2
ret
