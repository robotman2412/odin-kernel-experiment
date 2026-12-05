
// SPDX-License-Identifier: MIT
// SPDX-FileCopyrightText: 2026 Evalyn Goemer & EvalynOS Contributors
// https://git.evalyngoemer.com/evalynOS/evalynOS/src/commit/755312860184835ed4ce9842bce7f210c6ebd987/prekernel/src/efi/pehdr/reloc_x86_64.S

.intel_syntax noprefix
.section .text
.globl _start

# rcx = ImageHandle
# rdx = SystemTable
_start:
    cld

    # get the base address and relocations
    lea rax, [rip + mz_hdr]      # rax = base addr
    lea r8, [rip + __rela_start] # r8 = reloc start
    lea r9, [rip + __rela_end]   # r9 = reloc end

# rax = base addr
# r8 = reloc start
# r9 = reloc end
# r10 = target addr
# r11 = target value
.Lreloc_loop:
    # check for more relocations
    cmp r8, r9
    jae .Lreloc_end

    # check if reloc type is correct
    cmp dword ptr [r8 + 8], 8
    jne .Lreloc_abort

    # calculate target addr (base addr + reloc offset)
    mov r10, qword ptr [r8 + 0]
    add r10, rax

    # compute target value
    mov r11, qword ptr [r8 + 16]
    add r11, rax

    # apply the reloc
    mov qword ptr [r10], r11

    # loop
    add r8, 24
    jmp .Lreloc_loop

.Lreloc_end:
    # save registers and align the stack
    push rdi
    push rsi
    sub rsp, 8

    # save efi args
    push rcx
    push rdx

    # zero .bss
    lea rdi, [rip + __bss_start]
    lea rcx, [rip + __bss_end]
    sub rcx, rdi
    xor eax, eax
    rep stosb

    # restore efi args and call into C
    pop rsi
    pop rdi
    call efi_handover
    ud2

.Lreloc_abort:
    # return EFI_LOAD_ERROR
    mov rax, 0x8000000000000001
    ret
