
// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 Evalyn Goemer & EvalynOS Contributors
// https://git.evalyngoemer.com/evalynOS/evalynOS/src/commit/755312860184835ed4ce9842bce7f210c6ebd987/prekernel/src/efi/pehdr/reloc_riscv64.S

.section .text
.globl _start

.weak __global_pointer$
.hidden __global_pointer$

# a0 = ImageHandle
# a1 = SystemTable
_start:
    # setup gp
    .option push
    .option norelax
        lla gp, __global_pointer$
    .option pop

    # get the base address and relocations
    lla t0, mz_hdr       # t0 = base addr
    lla t1, __rela_start # t1 = reloc start
    lla t2, __rela_end   # t2 = reloc end
    li  t3, 3            # t3 = correct reloc type

# t0 = base addr
# t1 = reloc start
# t2 = reloc end
# t3 = correct reloc type
# t4 = current reloc type
# t5 = target addr
# t6 = target value
.Lreloc_loop:
    # check for more relocations
    bgeu t1, t2, .Lreloc_end

    # check if reloc type is correct
    lwu t4, 8(t1)
    bne t4, t3, .Lreloc_abort

    # compute target addr
    ld t5, 0(t1)
    add t5, t0, t5

    # compute target value
    ld t6, 16(t1)
    add t6, t0, t6

    # apply the reloc
    sd t6, 0(t5)

    # loop
    addi t1, t1, 24
    j .Lreloc_loop

.Lreloc_end:
    # get bss start and end
    lla t0, __bss_start # t0 = bss start
    lla t1, __bss_end   # t1 = bss end
    li t2, 2048         # t2 = half page

    # zero .bss
.Lzero_bss_loop:
    beq t0, t1, .Lzero_bss_end
    add t0, t0, t2      # advance to middle of page
    .set offset, -2048
    .rept 512
        sd zero, offset(t0)
        .set offset, offset + 8
    .endr
    add t0, t0, t2      # advance to next page
    j .Lzero_bss_loop
.Lzero_bss_end:

    # call into C
    call efi_handover
    unimp

.Lreloc_abort:
    # return EFI_LOAD_ERROR
    li a0, 0x8000000000000001
    ret
