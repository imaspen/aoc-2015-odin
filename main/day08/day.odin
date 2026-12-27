package day08

import "core:fmt"
import "core:strings"
import "core:testing"

import "../util"

run :: proc(part: util.Part, input: string) -> string {
	switch part {
	case .One:
		return fmt.tprint(part_1(input))
	case .Two:
		return fmt.tprint(part_2(input))
	case:
		panic("unexpected part")
	}
}

part_1 :: proc(input: string) -> int {
	total := 0
	it := input

	for line in strings.split_lines_iterator(&it) {
		it := line
		for diff in str_decode_diff_iterator(&it) {
			total += diff
		}
	}

	return total
}

part_2 :: proc(input: string) -> int {
	total := 0
	it := input

	for line in strings.split_lines_iterator(&it) {
		it := line
		for diff in str_encode_diff_iterator(&it) {
			total += diff
		}
	}

	return total
}

str_decode_diff_iterator :: proc(str: ^string) -> (diff: int, ok: bool = true) {
	if len(str) == 0 do return 0, false
	ch := str[0]
	str^ = str[1:]

	if ch == '"' do return 1, true
	if ch != '\\' do return 0, true

	if str[0] == 'x' {
		str^ = str[3:]
		diff = 3
	} else {
		str^ = str[1:]
		diff = 1
	}

	return
}

str_encode_diff_iterator :: proc(str: ^string) -> (diff: int = 0, ok: bool = true) {
	if len(str) == 0 do return 0, false
	ch := str[0]
	str^ = str[1:]

	switch ch {
	case '"':
		diff = 2
	case '\\':
		if str[0] == 'x' {
			diff = 1
			str^ = str[3:]
		} else {
			diff = 2
			str^ = str[1:]
		}
	}

	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		""
		"abc"
		"aaa\"aaa"
		"\x27"
		```


	testing.expect_value(t, part_1(TEST_INPUT), 12)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		""
		"abc"
		"aaa\"aaa"
		"\x27"
		```


	testing.expect_value(t, part_2(TEST_INPUT), 19)
}
