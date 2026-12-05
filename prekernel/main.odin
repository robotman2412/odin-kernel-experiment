package prekernel

import "base:runtime"
import "core:fmt"
import "core:io"
import "efi"

foreign _ {
	__image_base: u8
}

stdout_backing: efi.EfiTextOutputWriter
stdout: io.Writer

printf :: proc(format: string, args: ..any, flush := true, newline := false) {
	fmt.wprintf(stdout, format, ..args, flush = flush, newline = newline)
}

printfln :: proc(format: string, args: ..any, flush := true) {
	fmt.wprintf(stdout, format, ..args, flush = flush, newline = true)
}

print :: proc(message: cstring16) {
	stdout_backing.output->output_string(message)
}

println :: proc(message: cstring16) {
	stdout_backing.output->output_string(message)
	stdout_backing.output->output_string("\r\n")
}

@(export)
efi_handover :: proc "c" (efi_handle: rawptr, efi_system_table: ^efi.EfiSystemTable) -> ! {
	context = runtime.default_context()

	efi_system_table.con_out->clear_screen()
	stdout = efi.EfiTextOutputWriter_init(&stdout_backing, efi_system_table.con_out)

	println("Loki prekernel")
	printf("Load offset: 0x%016x\n", uintptr(&__image_base))

	for {}
}
