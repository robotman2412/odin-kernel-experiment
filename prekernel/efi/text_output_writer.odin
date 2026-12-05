package efi

import "core:io"
import "core:unicode/utf8"

// A borrowed console writer. Keep this value at a stable address while its
// io.Writer is in use, and use it only while the EFI console is available.
EfiTextOutputWriter :: struct {
	output:      ^EfiSimpleTextOutput,
	status:      EfiStatus,
	pending:     [4]u8,
	pending_len: int,
	previous_cr: bool,
}

// UTF-8 input is converted to UTF-16 without allocating. Incomplete UTF-8 is
// retained across writes; Flush replaces any remaining incomplete sequence.
// Invalid UTF-8 and embedded NUL become U+FFFD. Bare LF becomes CRLF, including
// when CR and LF arrive in separate writes. Closing never closes the console.
EfiTextOutputWriter_init :: proc(
	writer: ^EfiTextOutputWriter,
	output: ^EfiSimpleTextOutput,
) -> io.Writer {
	writer^ = EfiTextOutputWriter {
		output = output,
	}
	return io.Writer{procedure = efi_text_output_stream, data = writer}
}

@(private = "file")
efi_text_output_stream :: proc(
	data: rawptr,
	mode: io.Stream_Mode,
	p: []byte,
	offset: i64,
	whence: io.Seek_From,
) -> (
	n: i64,
	err: io.Error,
) {
	#partial switch mode {
	case .Query:
		return io.query_utility({.Write, .Flush})
	case .Write, .Flush:
	case:
		return 0, .Unsupported
	}

	writer := cast(^EfiTextOutputWriter)data
	if writer == nil || writer.output == nil || writer.output.output_string == nil {
		return 0, .Closed
	}
	p := p
	final := mode == .Flush
	if final {
		p = nil
	}

	for {
		// Commit decoder state and input byte counts only after OutputString
		// succeeds. Firmware cannot report partial progress within one call.
		next := writer^
		buffer: [64]u16
		used := 0
		i := int(n)
		for used < len(buffer) - 2 {
			r: rune
			size: int
			if next.pending_len > 0 {
				for !utf8.full_rune(next.pending[:next.pending_len]) && i < len(p) {
					next.pending[next.pending_len] = p[i]
					next.pending_len += 1
					i += 1
				}
				if !final && !utf8.full_rune(next.pending[:next.pending_len]) {
					break
				}
				r, size = utf8.decode_rune(next.pending[:next.pending_len])
				copy(next.pending[:], next.pending[size:next.pending_len])
				next.pending_len -= size
			} else {
				if i == len(p) {
					break
				}
				if !utf8.full_rune(p[i:]) {
					next.pending_len = copy(next.pending[:], p[i:])
					i = len(p)
					break
				}
				r, size = utf8.decode_rune(p[i:])
				i += size
			}

			if r == 0 {
				r = utf8.RUNE_ERROR
			}
			if r == '\n' && !next.previous_cr {
				buffer[used] = '\r'
				used += 1
			}
			next.previous_cr = r == '\r'
			if r > 0xffff {
				value := u32(r) - 0x10000
				buffer[used] = u16(0xd800 + (value >> 10))
				buffer[used + 1] = u16(0xdc00 + (value & 0x3ff))
				used += 2
			} else {
				buffer[used] = u16(r)
				used += 1
			}
		}

		if used > 0 {
			buffer[used] = 0
			next.status = writer.output->output_string(cast(cstring16)&buffer[0])
			if EfiStatus_err(next.status) {
				writer.status = next.status
				if next.status == EFI_UNSUPPORTED {
					return n, .Unsupported
				}
				return n, .Unknown
			}
		}
		writer^ = next
		n = i64(i)
		if i == len(p) && (!final || next.pending_len == 0) {
			return n, .None
		}
	}
}
