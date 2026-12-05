package efi


// UEFI uses the Microsoft ABI on x86-64 and the platform C ABI elsewhere.
when ODIN_ARCH == .amd64 {
	EFI_CC :: "win64"
} else {
	EFI_CC :: "c"
}

EfiHandle :: uintptr
EfiEvent :: uintptr
EfiTpl :: uint
EfiPhysicalAddress :: u64
EfiVirtualAddress :: u64

EfiGuid :: struct {
	data1: u32,
	data2: u16,
	data3: u16,
	data4: [8]u8,
}

EfiTime :: struct {
	year:                                   u16,
	month, day, hour, minute, second, pad1: u8,
	nanosecond:                             u32,
	time_zone:                              i16,
	daylight, pad2:                         u8,
}

EfiDevicePath :: struct {
	type:    u8,
	subtype: u8,
	length:  [2]u8,
}

EfiTableHeader :: struct {
	signature:   u64,
	revision:    u32,
	header_size: u32,
	crc32:       u32,
	reserved:    u32,
}

EfiStatus :: u64
EfiStatus_ok :: proc(status: EfiStatus) -> bool {
	return status < EFI_ERROR_BASE
}
EfiStatus_err :: proc(status: EfiStatus) -> bool {
	return status >= EFI_ERROR_BASE
}

EFI_SUCCESS :: 0

EFI_ERROR_BASE :: u64(1 << 63)
EFI_LOAD_ERROR :: EFI_ERROR_BASE + 1
EFI_INVALID_PARAMETER :: EFI_ERROR_BASE + 2
EFI_UNSUPPORTED :: EFI_ERROR_BASE + 3
EFI_BAD_BUFFER_SIZE :: EFI_ERROR_BASE + 4
EFI_BUFFER_TOO_SMALL :: EFI_ERROR_BASE + 5
EFI_NOT_READY :: EFI_ERROR_BASE + 6
EFI_DEVICE_ERROR :: EFI_ERROR_BASE + 7
EFI_WRITE_PROTECTED :: EFI_ERROR_BASE + 8
EFI_OUT_OF_RESOURCES :: EFI_ERROR_BASE + 9
EFI_VOLUME_CORRUPTED :: EFI_ERROR_BASE + 10
EFI_VOLUME_FULL :: EFI_ERROR_BASE + 11
EFI_NO_MEDIA :: EFI_ERROR_BASE + 12
EFI_MEDIA_CHANGED :: EFI_ERROR_BASE + 13
EFI_NOT_FOUND :: EFI_ERROR_BASE + 14
EFI_ACCESS_DENIED :: EFI_ERROR_BASE + 15
EFI_NO_RESPONSE :: EFI_ERROR_BASE + 16
EFI_NO_MAPPING :: EFI_ERROR_BASE + 17
EFI_TIMEOUT :: EFI_ERROR_BASE + 18
EFI_NOT_STARTED :: EFI_ERROR_BASE + 19
EFI_ALREADY_STARTED :: EFI_ERROR_BASE + 20
EFI_ABORTED :: EFI_ERROR_BASE + 21
EFI_ICMP_ERROR :: EFI_ERROR_BASE + 22
EFI_TFTP_ERROR :: EFI_ERROR_BASE + 23
EFI_PROTOCOL_ERROR :: EFI_ERROR_BASE + 24
EFI_INCOMPATIBLE_VERSION :: EFI_ERROR_BASE + 25
EFI_SECURITY_VIOLATION :: EFI_ERROR_BASE + 26
EFI_CRC_ERROR :: EFI_ERROR_BASE + 27
EFI_END_OF_MEDIA :: EFI_ERROR_BASE + 28
EFI_END_OF_FILE :: EFI_ERROR_BASE + 31
EFI_INVALID_LANGUAGE :: EFI_ERROR_BASE + 32
EFI_COMPROMISED_DATA :: EFI_ERROR_BASE + 33
EFI_IP_ADDRESS_CONFLICT :: EFI_ERROR_BASE + 34
EFI_HTTP_ERROR :: EFI_ERROR_BASE + 35
