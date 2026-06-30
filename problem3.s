# ============================================================
# SE-204T: Computer Organization and Assembly Language
# Assignment #4 - Problem 3: Palindrome Checker
# Name:Muhammad Mahad Ashfaq
#Roll#: BSSE-24040
# ============================================================
#a little bit explaination of the question:
#reads a string (max 100 chars) and checks if it's a palindrome
# ============================================================

.section .data
prompt: .asciz "Enter a string: "
msg_yes: .asciz "Palindrome\n"
msg_no: .asciz "Not a palindrome\n"
buffer: .space 104          # 100 chars + newline 

.section .text
.global _start

_start:
# -----printing the  prompt -----
la a1, prompt
li a2, 16
li a0, 1
li a7, 64
ecall

# ----- reading the  string -----
li a0, 0
la a1, buffer
li a2, 102
li a7, 63
ecall
mv s0, a0

#finding the  actual length (stop at'\n' or '\r')
la t0, buffer
li t1, 0

find_end:
lbu t2, 0(t0)
beqz t2, end_found
li t3, 10
beq t2, t3, end_found
li t3, 13
beq t2, t3, end_found
addi t0, t0, 1
addi t1, t1, 1
j find_end

end_found:
       # t1=actual string length (without newline)
#handle empty string -> palindrome

beqz t1, is_palindrome

# -----two pointer palindrome check -----
la s1, buffer
la s2, buffer
add s2, s2, t1
addi s2, s2, -1

check_loop:
bge s1, s2, is_palindrome  #if all were same from start end jump to is_palindrome
lbu t0, 0(s1)
lbu t1, 0(s2)
bne t0, t1, not_palindrome   #if any single mistmatch jump to not_palindrome
addi s1, s1, 1
addi s2, s2, -1
j check_loop

is_palindrome:   #printing palindrome
la a1, msg_yes
li a2, 11
li a0, 1
li a7, 64
ecall
j exit_prog
         #printing the not palindrome statement
not_palindrome:
la a1, msg_no
li a2, 17
li a0, 1
li a7, 64
ecall

    #exiting
exit_prog:
li a0, 0
li a7, 93
ecall
