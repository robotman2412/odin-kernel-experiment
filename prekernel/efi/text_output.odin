package efi

EfiSimpleTextOutput :: struct {
	reset:               type_of(EfiSimpleTextOutput_reset),
	output_string:       type_of(EfiSimpleTextOutput_output_string),
	test_string:         type_of(EfiSimpleTextOutput_test_string),
	query_mode:          type_of(EfiSimpleTextOutput_query_mode),
	set_mode:            type_of(EfiSimpleTextOutput_set_mode),
	set_attribute:       type_of(EfiSimpleTextOutput_set_attribute),
	clear_screen:        type_of(EfiSimpleTextOutput_clear_screen),
	set_cursor_position: type_of(EfiSimpleTextOutput_set_cursor_position),
	enable_cursor:       type_of(EfiSimpleTextOutput_enable_cursor),
	mode:                ^EfiSimpleTextOutputMode,
}

EfiSimpleTextOutputMode :: struct {
	max_mode:       u32,
	mode:           u32,
	attribute:      u32,
	cursor_col:     u32,
	cursor_row:     u32,
	cursor_visible: bool,
}

@(private = "file")
@(default_calling_convention = EFI_CC)
foreign _ {
	EfiSimpleTextOutput_reset :: proc(this: ^EfiSimpleTextOutput, extended_verification: bool) -> EfiStatus ---
	EfiSimpleTextOutput_output_string :: proc(this: ^EfiSimpleTextOutput, string: cstring16) -> EfiStatus ---
	EfiSimpleTextOutput_test_string :: proc(this: ^EfiSimpleTextOutput, string: cstring16) -> EfiStatus ---
	EfiSimpleTextOutput_query_mode :: proc(this: ^EfiSimpleTextOutput, mode: uint, out_col: ^uint, out_row: ^uint) -> EfiStatus ---
	EfiSimpleTextOutput_set_mode :: proc(this: ^EfiSimpleTextOutput, mode: uint) -> EfiStatus ---
	EfiSimpleTextOutput_set_attribute :: proc(this: ^EfiSimpleTextOutput, attribute: uint) -> EfiStatus ---
	EfiSimpleTextOutput_clear_screen :: proc(this: ^EfiSimpleTextOutput) -> EfiStatus ---
	EfiSimpleTextOutput_set_cursor_position :: proc(this: ^EfiSimpleTextOutput, col: uint, row: uint) -> EfiStatus ---
	EfiSimpleTextOutput_enable_cursor :: proc(this: ^EfiSimpleTextOutput, enable: bool) -> EfiStatus ---
}
