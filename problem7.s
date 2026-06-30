# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 7: Text Transformations
# Name:Muhammad Mahad Ashfaq
# Roll#: BSSE-24040
# a little bit explaination of the question:
# ============================================================
#reads a line of text (max 200 chars).
#version A: Toggle case (upper->lower, lower->upper)
#version B: Replace vowels with next vowel in sequence
#            (a->e, e->i, i->o, o->u, u->a), preserving case
# ============================================================

.section .data
prompt: .asciz "Enter a line of text: "
label_orig: .asciz "Original: "
label_A: .asciz "Version A: "
label_B: .asciz "Version B: "
newline: .asciz "\n"

# Vowel lookup tables (null-terminated)
vowels_lo: .byte 'a','e','i','o','u',0
next_lo: .byte 'e','i','o','u','a',0
vowels_up: .byte 'A','E','I','O','U',0
next_up: .byte 'E','I','O','U','A',0

buffer: .space 204
bufA: .space 204
bufB: .space 204

.section .text
.global _start

_start:
# -----printing the  prompt -----
la a1, prompt
li a2, 22
li a0, 1
li a7, 64
ecall

# -----read text -----
li a0, 0
la a1, buffer
li a2, 202
li a7, 63
ecall
mv s0, a0

# -----finding actual length  -----
la t0, buffer
li s1, 0

find_len:
bge s1, s0, len_done
lbu t1, 0(t0)
beqz t1, len_done
li t2, 10
beq t1, t2, len_done
li t2, 13
beq t1, t2, len_done
addi t0, t0, 1
addi s1, s1, 1
j find_len

len_done:

# ---transformation loop -----
la s2, buffer
la s3, bufA
la s4, bufB
li s5, 0

transform_loop:
bge s5, s1, transform_done

lbu s6, 0(s2)

# ============version A:Toggle case ============
li t0, 65
li t1, 90
blt s6, t0, vA_check_lower
bgt s6, t1, vA_check_lower
addi t2, s6, 32
j vA_store

vA_check_lower:
li t0, 97
li t1, 122
blt s6, t0, vA_other
bgt s6, t1, vA_other
addi t2, s6, -32
j vA_store

vA_other:
mv t2, s6

vA_store:
sb t2, 0(s3)

# ============version B:vowel replacement ============
la a0, vowels_lo
la a1, next_lo
mv a2, s6
jal ra, find_vowel
mv t2, a0

bne t2, s6, vB_store
la a0, vowels_up
la a1, next_up
mv a2, s6
jal ra, find_vowel
mv t2, a0

vB_store:
sb t2, 0(s4)

addi s2, s2, 1
addi s3, s3, 1
addi s4, s4, 1
addi s5, s5, 1
j transform_loop

transform_done:
sb zero, 0(s3)
sb zero, 0(s4)

# -----printing the Original statement-----
la a1, label_orig
li a2, 10
li a0, 1
li a7, 64
ecall

li a0, 1
la a1, buffer
mv a2, s1
li a7, 64
ecall

la a1, newline  #printing new line 
li a2, 1
li a0, 1
li a7, 64
ecall

# -----printing the  Version A -----
la a1, label_A
li a2, 11
li a0, 1
li a7, 64
ecall

li a0, 1
la a1, bufA
mv a2, s1
li a7, 64
ecall

la a1, newline  #printing new line 
li a2, 1
li a0, 1
li a7, 64
ecall

# -----printing the Version B -----
la a1, label_B
li a2, 11
li a0, 1
li a7, 64
ecall

li a0, 1
la a1, bufB
mv a2, s1
li a7, 64
ecall

la a1, newline   #printing new line 
li a2, 1
li a0, 1
li a7, 64
ecall

li a0, 0
li a7, 93
ecall


#description about what is present in which register
# ============================================================
# Arguments:
#   a0=vowel table pointer
#   a1=next-vowel table ptr
#   a2=character to search
# Returns:
#   a0=next vowel if match found else a2
# ============================================================
find_vowel:
mv t0, a0
mv t1, a1

fv_loop:
lbu t2, 0(t0)
beqz t2, fv_no_match
beq t2, a2, fv_match
addi t0, t0, 1
addi t1, t1, 1
j fv_loop

fv_match:
lbu a0, 0(t1)
ret

fv_no_match:
mv a0, a2
ret

