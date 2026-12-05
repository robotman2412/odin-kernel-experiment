
/*
SPDX-License-Identifier: MIT
SPDX-FileCopyrightText: 2026 Evalyn Goemer & EvalynOS Contributors
https://git.evalyngoemer.com/evalynOS/evalynOS/src/commit/755312860184835ed4ce9842bce7f210c6ebd987/prekernel/support/pe.lds
*/

PHDRS
{
    text PT_LOAD;
    data PT_LOAD;
    dynamic PT_DYNAMIC;
}

SECTIONS
{
    . = 0;

    .text : {
        FILL(0)
        __image_base = .;
        /* DOS header. */
        mz_hdr = .;
        SHORT(0x5a4d)                         /* MZ */
        . += 58;
        LONG(pe_hdr - mz_hdr)

        /* PE signature and COFF header. */
        pe_hdr = .;
        LONG(0x00004550)                      /* PE\0\0 */
        SHORT(__pe_machine)
        SHORT(4)                              /* section count */
        LONG(0)                               /* timestamp */
        LONG(0)                               /* symbol table */
        LONG(0)                               /* symbol count */
        SHORT(text_section - pe32_plus_hdr)
        SHORT(0x022e)                         /* executable, stripped, large-address-aware */

        /* PE32+ optional header. */
        pe32_plus_hdr = .;
        SHORT(0x020b)
        SHORT(0)                              /* linker version */
        LONG(__text_end - __text_start)
        LONG(__data_end - __data_start)
        LONG(__bss_end - __bss_start)
        LONG(_start - mz_hdr)
        LONG(__text_start - mz_hdr)
        QUAD(0)                               /* preferred image base */
        LONG(0x1000)                          /* section alignment */
        LONG(0x1000)                          /* file alignment */
        . += 16;                              /* versions, reserved */
        LONG(__bss_end - mz_hdr)               /* image size */
        LONG(__text_start - mz_hdr)            /* header size */
        LONG(0)                               /* checksum */
        SHORT(10)                             /* EFI application */
        . += 38;                              /* DLL flags, stack/heap sizes, loader flags */
        LONG(6)                               /* data directory count */
        . += 40;                              /* first five data directories */
        LONG(reloc - mz_hdr)
        LONG(12)                              /* base relocation directory size */

        /* Section table; file offsets match RVAs. */
        text_section = .;
        QUAD(0x000000747865742e)               /* .text */
        LONG(__text_end - __text_start)
        LONG(__text_start - mz_hdr)
        LONG(__text_end - __text_start)
        LONG(__text_start - mz_hdr)
        . += 12;
        LONG(0x60000020)                      /* code, execute, read */

        data_section = .;
        QUAD(0x000000617461642e)               /* .data */
        LONG(__data_end - __data_start)
        LONG(__data_start - mz_hdr)
        LONG(__data_end - __data_start)
        LONG(__data_start - mz_hdr)
        . += 12;
        LONG(0xc0000040)                      /* initialized data, read, write */

        reloc_section = .;
        QUAD(0x0000636f6c65722e)               /* .reloc */
        LONG(12)
        LONG(reloc - mz_hdr)
        LONG(reloc_end - reloc)
        LONG(reloc - mz_hdr)
        . += 12;
        LONG(0x42000040)                      /* initialized data, discardable, read */

        bss_section = .;
        QUAD(0x000000007373622e)               /* .bss */
        LONG(__bss_end - __bss_start)
        LONG(__bss_start - mz_hdr)
        LONG(0)
        LONG(0)
        . += 12;
        LONG(0xc0000080)                      /* uninitialized data, read, write */

        . = ALIGN(0x1000);
        __text_start = .;
        *(.text .text.*)
        . = ALIGN(0x1000);
        __text_end = .;
    } :text

    .data : {
        . = ALIGN(0x1000);
        __data_start = .;
        *(.data .data.*)
        *(.rodata .rodata.*)
    } :data

    .got : {
        *(.got)
        *(.got.plt)
        *(.igot.plt)
    }

    .dynsym : { *(.dynsym) } :data
    .dynstr : { *(.dynstr) } :data
    .hash : { *(.hash) } :data
    .gnu.hash : { *(.gnu.hash) } :data

    .rela : {
        __rela_start = .;
        *(.rela .rela.*)
        __rela_end = .;
    } :data

    .dynamic : {
        *(.dynamic)
        . = ALIGN(0x1000);
        __data_end = .;
    } :data :dynamic

    .reloc : {
        . = ALIGN(0x1000);
        __reloc_start = .;
        reloc = .;
        LONG(0)                               /* page RVA */
        LONG(12)                              /* block size */
        LONG(0)                               /* two ABSOLUTE padding entries */
        . = ALIGN(0x1000);
        reloc_end = .;
        __reloc_end = .;
    } :data

    .bss (NOLOAD) : {
        . = ALIGN(0x1000);
        __bss_start = .;
        *(.bss .bss.*)
        *(COMMON)
        . = ALIGN(0x1000);
        __bss_end = .;
    } :data

    __bss_size = ABSOLUTE(__bss_end - __bss_start);

    /DISCARD/ : {
        *(.eh_frame*)
        *(.note .note.*)
    }
}
