#================================================================
# File: CE119_Lab04_25521361_TN2.asm
# Ho va ten: Le Viet Phat - MSSV: 25521361 (d = 1, N = 25521361)
# Mo ta: Thi nghiem 2 - Phep nhan dich-cong 32 x 32 -> 64 bit (multu_sw, mult_sw)
#================================================================

.data
# 5 cap kiem thu theo Bang 10 (N = 25521361 = 0x01856CD1, -N = -25521361 = 0xFE7A932F)
test_pairs:
        .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25521361,   25521361
        .word -25521361,  25521361

.text
.globl main

main:
        la    $s0, test_pairs
        li    $s1, 5

loop_tn2:
        lw    $s2, 0($s0)           # A
        lw    $s3, 4($s0)           # B

        # 1. Nhan khong dau phan mem (multu_sw)
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1              # nua cao (HI)
        move  $a1, $v0              # nua thap (LO)
        jal   print_pair

        # 2. Nhan khong dau phan cung (multu) de doi chieu
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        # 3. Nhan co dau phan mem (mult_sw)
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1              # nua cao (HI)
        move  $a1, $v0              # nua thap (LO)
        jal   print_pair

        # 4. Nhan co dau phan cung (mult) de doi chieu
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, loop_tn2

        li    $v0, 10               # thoat chuong trinh
        syscall

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit theo giai thuat dich-cong
#   vao: $a0 = so bi nhan, $a1 = so nhan
#   ra : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
#   dung: $t0-$t3 (so bi nhan 64 bit = $t1:$t0, dem vong = $t2)
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0              # so bi nhan, nua thap
        move  $t1, $zero            # so bi nhan, nua cao
        move  $v0, $zero            # tich, nua thap
        move  $v1, $zero            # tich, nua cao
        li    $t2, 32               # lap dung 32 vong
mu_loop:
        andi  $t3, $a1, 1           # kiem tra bit 0 cua so nhan
        beq   $t3, $zero, mu_shift
        addu  $v0, $v0, $t0         # tich = tich + so bi nhan (64 bit)
        sltu  $t3, $v0, $t0         # lay bit nho tu nua thap
        addu  $v1, $v1, $t1
        addu  $v1, $v1, $t3
mu_shift:
        srl   $t3, $t0, 31          # lay bit 31 cua nua thap truoc khi dich
        sll   $t1, $t1, 1           # dich trai nua cao so bi nhan
        or    $t1, $t1, $t3         # dua bit 31 cua nua thap sang bit 0 nua cao
        sll   $t0, $t0, 1           # dich trai nua thap so bi nhan
        srl   $a1, $a1, 1           # dich phai so nhan 1 bit
        addi  $t2, $t2, -1
        bne   $t2, $zero, mu_loop
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau 32 x 32 -> 64 bit (tach dau, goi multu_sw)
#   vao: $a0, $a1 (bu 2) ; ra: $v0 = 32 bit thap, $v1 = 32 bit cao
#   dung: $s0, $ra (luu tren stack 8 byte)
#----------------------------------------------------------------
mult_sw:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        xor   $s0, $a0, $a1         # bit 31 cua $s0 = dau cua tich
        bgez  $a0, ms_a
        subu  $a0, $zero, $a0       # |A| (dung subu de khong tran voi -2^31)
ms_a:   bgez  $a1, ms_b
        subu  $a1, $zero, $a1       # |B|
ms_b:   jal   multu_sw
        bgez  $s0, ms_done          # neu tich duong thi giu nguyen
        nor   $v0, $v0, $zero       # doi dau tich 64 bit: bu 1 + 1
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        bne   $v0, $zero, ms_done   # chi nho len nua cao khi nua thap tran ve 0
        addiu $v1, $v1, 1
ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
