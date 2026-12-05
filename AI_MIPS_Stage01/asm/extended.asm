.text
.globl main
main:
addi $s1,$0,4
addi $s2,$s1,-1
andi $s3,$s2,0
ori $s4,$s3,5
xori $s5,$s4,2
slti $s6,$s5,-1
slti $s7,$s5,7
slti $7,$s5,8
addiu $t0,$s5,-2
sltiu $t1,$s5,-1
