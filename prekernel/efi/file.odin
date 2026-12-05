package efi

// UEFI specification, sections 9.1, 13.4 and 13.5.
EFI_LOADED_IMAGE_PROTOCOL_GUID :: EfiGuid{0x5b1b31a1, 0x9562, 0x11d2, {0x8e, 0x3f, 0x00, 0xa0, 0xc9, 0x69, 0x72, 0x3b}}
EFI_SIMPLE_FILE_SYSTEM_PROTOCOL_GUID :: EfiGuid{0x964e5b22, 0x6459, 0x11d2, {0x8e, 0x39, 0x00, 0xa0, 0xc9, 0x69, 0x72, 0x3b}}
EFI_FILE_INFO_ID :: EfiGuid{0x09576e92, 0x6d3f, 0x11d2, {0x8e, 0x39, 0x00, 0xa0, 0xc9, 0x69, 0x72, 0x3b}}

EFI_LOADED_IMAGE_PROTOCOL_REVISION :: 0x1000
EFI_SIMPLE_FILE_SYSTEM_PROTOCOL_REVISION :: 0x00010000
EFI_FILE_PROTOCOL_REVISION :: 0x00010000
EFI_FILE_PROTOCOL_REVISION2 :: 0x00020000

EFI_FILE_MODE_READ :: u64(0x0000000000000001)
EFI_FILE_MODE_WRITE :: u64(0x0000000000000002)
EFI_FILE_MODE_CREATE :: u64(0x8000000000000000)

EFI_FILE_READ_ONLY :: u64(0x01)
EFI_FILE_HIDDEN :: u64(0x02)
EFI_FILE_SYSTEM :: u64(0x04)
EFI_FILE_RESERVED :: u64(0x08)
EFI_FILE_DIRECTORY :: u64(0x10)
EFI_FILE_ARCHIVE :: u64(0x20)
EFI_FILE_VALID_ATTR :: u64(0x37)
EFI_FILE_POSITION_END :: u64(0xffffffffffffffff)

// HandleProtocol(image_handle, LOADED_IMAGE) exposes device_handle; use that
// handle with SIMPLE_FILE_SYSTEM, then OpenVolume to obtain the root directory.
EfiLoadedImage :: struct {
	revision:          u32,
	parent_handle:     EfiHandle,
	system_table:      ^EfiSystemTable,
	device_handle:     EfiHandle,
	file_path:         ^EfiDevicePath,
	reserved:          rawptr,
	load_options_size: u32,
	load_options:      rawptr,
	image_base:        rawptr,
	image_size:        u64,
	image_code_type:   EfiMemoryType,
	image_data_type:   EfiMemoryType,
	unload:            type_of(EfiLoadedImage_unload),
}

EfiSimpleFileSystem :: struct {
	revision:    u64,
	open_volume: type_of(EfiSimpleFileSystem_open_volume),
}

EfiFile :: struct {
	revision:     u64,
	open:         type_of(EfiFile_open),
	close:        type_of(EfiFile_close),
	delete:       type_of(EfiFile_delete),
	read:         type_of(EfiFile_read),
	write:        type_of(EfiFile_write),
	get_position: type_of(EfiFile_get_position),
	set_position: type_of(EfiFile_set_position),
	get_info:     type_of(EfiFile_get_info),
	set_info:     type_of(EfiFile_set_info),
	flush:        type_of(EfiFile_flush),
	// Access these four fields only if revision >= EFI_FILE_PROTOCOL_REVISION2.
	open_ex:  type_of(EfiFile_open_ex),
	read_ex:  type_of(EfiFile_read_ex),
	write_ex: type_of(EfiFile_write_ex),
	flush_ex: type_of(EfiFile_flush_ex),
}

EfiFileIoToken :: struct {
	event:       EfiEvent,
	status:      EfiStatus,
	buffer_size: uint,
	buffer:      rawptr,
}

EfiFileInfo :: struct {
	size:              u64,
	file_size:         u64,
	physical_size:     u64,
	create_time:       EfiTime,
	last_access_time:  EfiTime,
	modification_time: EfiTime,
	attribute:         u64,
	// Variable-length, null-terminated UTF-16 name. Allocate using GetInfo's
	// returned buffer_size; size_of(EfiFileInfo) is not the allocation size.
	file_name: [1]u16,
}

@(private = "file")
@(default_calling_convention = EFI_CC)
foreign _ {
	EfiLoadedImage_unload :: proc(image_handle: EfiHandle) -> EfiStatus ---
	EfiSimpleFileSystem_open_volume :: proc(this: ^EfiSimpleFileSystem, root: ^^EfiFile) -> EfiStatus ---
	EfiFile_open :: proc(this: ^EfiFile, new_handle: ^^EfiFile, file_name: cstring16, open_mode: u64, attributes: u64) -> EfiStatus ---
	EfiFile_close :: proc(this: ^EfiFile) -> EfiStatus ---
	EfiFile_delete :: proc(this: ^EfiFile) -> EfiStatus ---
	// buffer_size is in/out: bytes available on entry, bytes read on return.
	// A successful read returning zero bytes marks EOF for a regular file.
	EfiFile_read :: proc(this: ^EfiFile, buffer_size: ^uint, buffer: rawptr) -> EfiStatus ---
	EfiFile_write :: proc(this: ^EfiFile, buffer_size: ^uint, buffer: rawptr) -> EfiStatus ---
	EfiFile_get_position :: proc(this: ^EfiFile, position: ^u64) -> EfiStatus ---
	EfiFile_set_position :: proc(this: ^EfiFile, position: u64) -> EfiStatus ---
	// Pass nil buffer and size 0 to query the required allocation size.
	EfiFile_get_info :: proc(this: ^EfiFile, information_type: ^EfiGuid, buffer_size: ^uint, buffer: rawptr) -> EfiStatus ---
	EfiFile_set_info :: proc(this: ^EfiFile, information_type: ^EfiGuid, buffer_size: uint, buffer: rawptr) -> EfiStatus ---
	EfiFile_flush :: proc(this: ^EfiFile) -> EfiStatus ---
	EfiFile_open_ex :: proc(this: ^EfiFile, new_handle: ^^EfiFile, file_name: cstring16, open_mode: u64, attributes: u64, token: ^EfiFileIoToken) -> EfiStatus ---
	EfiFile_read_ex :: proc(this: ^EfiFile, token: ^EfiFileIoToken) -> EfiStatus ---
	EfiFile_write_ex :: proc(this: ^EfiFile, token: ^EfiFileIoToken) -> EfiStatus ---
	EfiFile_flush_ex :: proc(this: ^EfiFile, token: ^EfiFileIoToken) -> EfiStatus ---
}

#assert(size_of(EfiGuid) == 16)
#assert(size_of(EfiTime) == 16)
#assert(offset_of(EfiFileInfo, file_name) == 80)
when size_of(uintptr) == 8 {
	#assert(offset_of(EfiLoadedImage, device_handle) == 24)
	#assert(offset_of(EfiLoadedImage, unload) == 88)
	#assert(size_of(EfiLoadedImage) == 96)
	#assert(size_of(EfiSimpleFileSystem) == 16)
	#assert(offset_of(EfiFile, read) == 32)
	#assert(offset_of(EfiFile, get_info) == 64)
	#assert(offset_of(EfiFile, open_ex) == 88)
	#assert(size_of(EfiFile) == 120)
	#assert(size_of(EfiFileIoToken) == 32)
}
