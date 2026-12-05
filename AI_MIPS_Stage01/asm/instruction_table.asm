.text
.globl main
main:
sll $t0,$s1,4
srl $t0,$s1,4
sra $s3,$s1,31
sllv $s3,$s1,$s2
srlv $s3,$s1,$s2
srav $s3,$s1,$s2
jr $s1
jalr $ra,$s1
add $s0,$s1,$s2
addu $s0,$s1,$s2
sub $t0,$t3,$t5
subu $t0,$t3,$t5
and $s0,$s1,$s2
or $s0,$s1,$s2
xor $s0,$s1,$s2
nor $s0,$s1,$s2
slt $s0,$s1,$s2
sltu $s0,$s1,$s2
beq $s1,$s2,target
bne $s1,$s2,target
blez $s1,target
bgtz $s1,target
addi $s0,$s1,5
addiu $s0,$s1,-5
slti $s0,$s1,-1
sltiu $s0,$s1,-1
andi $s0,$s1,15
ori $s0,$s1,5
xori $s0,$s1,2
lui $s0,0x1234
lw $t2,32($0)
sw $s1,4($t1)
j target
jal target
target: sll $0,$0,0
