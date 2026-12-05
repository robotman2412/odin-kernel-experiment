package efi


EfiSystemTable_SIGNATURE :: 0x54535953_20494249
EfiSystemTable :: struct {
	header:            EfiTableHeader,
	vendor:            cstring16,
	firmware_revision: u32,
	con_in_handle:     rawptr,
	con_in:            rawptr, // ^EfiSimpleTextInput,
	con_out_handle:    rawptr,
	con_out:           ^EfiSimpleTextOutput,
	con_err_handle:    rawptr,
	con_err:           ^EfiSimpleTextOutput,
	runtime_services:  rawptr, // ^EfiRuntimeServices,
	boot_services:     ^EfiBootServices,
	table_length:      uint,
	table:             [^]EfiConfigTable,
}

EfiConfigTable :: struct {
	vendor_guid:  EfiGuid,
	vendor_table: rawptr,
}
