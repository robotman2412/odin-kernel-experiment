// Run with: odin run prekernel/efi/tests
#+build amd64
package efi_tests

import efi ".."
import "core:fmt"
import "core:io"
import "core:unicode/utf16"

Capture :: struct {
	output: efi.EfiSimpleTextOutput,
	units: [4096]u16,
	length, calls, fail_on: int,
	status: efi.EfiStatus,
}

capture_output :: proc "win64" (output: ^efi.EfiSimpleTextOutput, text: cstring16) -> efi.EfiStatus {
	capture := cast(^Capture)output
	capture.calls += 1
	if capture.fail_on == capture.calls {
		return capture.status
	}
	units := cast([^]u16)text
	for i := 0; units[i] != 0; i += 1 {
		capture.units[capture.length] = units[i]
		capture.length += 1
	}
	if capture.fail_on == 0 {
		return capture.status
	}
	return efi.EFI_SUCCESS
}

expect_output :: proc(capture: ^Capture, expected: string) {
	units: [4096]u16
	length := utf16.encode_string(units[:], expected)
	assert(capture.length == length)
	for unit, i in units[:length] {
		assert(capture.units[i] == unit)
	}
}

write :: proc(writer: io.Writer, text: string) {
	n, err := io.write_string(writer, text)
	assert(err == .None)
	assert(n == len(text))
}

unicode_and_newlines :: proc() {
	capture := Capture{output = {output_string = capture_output}}
	state: efi.EfiTextOutputWriter
	writer := efi.EfiTextOutputWriter_init(&state, &capture.output)
	write(writer, "ASCII é 漢 😀\n\r\n")
	write(writer, "\r")
	write(writer, "\n")
	write(writer, "\xf0\x9f")
	write(writer, "\x98")
	write(writer, "\x80")
	assert(io.flush(writer) == .None)
	expect_output(&capture, "ASCII é 漢 😀\r\n\r\n\r\n😀")
	assert(state.pending_len == 0)

	// The adapter replaces invalid bytes and NUL rather than truncating output.
	capture.length = 0
	write(writer, "a\x00b\xff\xe2")
	assert(state.pending_len == 1)
	assert(io.flush(writer) == .None)
	expect_output(&capture, "a�b��")

	// A non-continuation after an incomplete sequence must not be discarded.
	capture.length = 0
	write(writer, "\xe2\x82")
	write(writer, "x")
	expect_output(&capture, "��x")
}

batching_and_errors :: proc() {
	capture := Capture{output = {output_string = capture_output}}
	state: efi.EfiTextOutputWriter
	writer := efi.EfiTextOutputWriter_init(&state, &capture.output)
	input: [1024]u8
	for &b in input[:] { b = 'x' }
	n, err := io.write(writer, input[:])
	assert(n == len(input) && err == .None)
	expect_output(&capture, string(input[:]))
	assert(capture.calls > 1 && capture.calls < len(input))

	// Only bytes in completed firmware calls count as successfully written.
	capture = Capture{output = {output_string = capture_output}, fail_on = 2, status = efi.EFI_DEVICE_ERROR}
	writer = efi.EfiTextOutputWriter_init(&state, &capture.output)
	n, err = io.write(writer, input[:])
	assert(err == .Unknown && n == capture.length && n > 0 && n < len(input))
	assert(state.status == efi.EFI_DEVICE_ERROR)
	capture.status = efi.EFI_SUCCESS
	n2, err2 := io.write(writer, input[n:])
	assert(err2 == .None && n + n2 == len(input))
	expect_output(&capture, string(input[:]))

	capture = Capture{output = {output_string = capture_output}, fail_on = 1, status = efi.EFI_UNSUPPORTED}
	writer = efi.EfiTextOutputWriter_init(&state, &capture.output)
	n, err = io.write_string(writer, "test")
	assert(n == 0 && err == .Unsupported)

	// EFI warnings do not indicate failure.
	capture = Capture{output = {output_string = capture_output}, status = 1}
	writer = efi.EfiTextOutputWriter_init(&state, &capture.output)
	write(writer, "warning")
	expect_output(&capture, "warning")
}

stream_and_formatting :: proc() {
	capture := Capture{output = {output_string = capture_output}}
	state: efi.EfiTextOutputWriter
	writer := efi.EfiTextOutputWriter_init(&state, &capture.output)
	assert(io.query(writer) == {.Query, .Write, .Flush})
	assert(io.close(writer) == .Unsupported)
	buffer: [1]u8
	_, read_err := io.read(writer, buffer[:])
	assert(read_err == .Unsupported)
	fmt.wprintf(writer, "Load offset: 0x%016x\n", uintptr(0x1234))
	expect_output(&capture, "Load offset: 0x0000000000001234\r\n")

	writer = efi.EfiTextOutputWriter_init(&state, nil)
	_, err := io.write_string(writer, "test")
	assert(err == .Closed)
}

main :: proc() {
	unicode_and_newlines()
	batching_and_errors()
	stream_and_formatting()
}
