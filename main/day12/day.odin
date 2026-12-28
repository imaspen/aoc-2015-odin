package day12

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:unicode/utf8"

import "../util"

run :: proc(part: util.Part, input: string) -> string {
	switch part {
	case .One:
		return fmt.tprint(part_1(input))
	case .Two:
		return part_2(input)
	case:
		panic("unexpected part")
	}
}

part_1 :: proc(input: string) -> int {
	rest := input
	total := 0
	for num in num_iter(&rest) do total += num
	return total
}

part_2 :: proc(input: string) -> string {
	return "part 2 unimplemented"
}

num_iter :: proc(str: ^string) -> (rem: int, ok := true) {
	num_start_pos := 0
	for ch in str {
		if is_num_char(ch) {
			str^ = str[num_start_pos:]
			return extract_num(str), true
		}
		num_start_pos += utf8.rune_size(ch)
	}
	return 0, false
}

extract_num :: proc(str: ^string) -> int {
	num_end_pos := 0
	for ch in str {
		if !is_num_char(ch) do break
		num_end_pos += utf8.rune_size(ch)
	}
	num := strconv.parse_int(str[:num_end_pos]) or_else panic("failed to parse int")
	str^ = str[num_end_pos:]
	return num
}

is_num_char :: proc(ch: rune) -> bool {
	return ch == '-' || (ch >= '0' && ch <= '9')
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1(`[1,2,3]`), 6)
	testing.expect_value(t, part_1(`{"a":2,"b":4}`), 6)
	testing.expect_value(t, part_1(`[[[3]]]`), 3)
	testing.expect_value(t, part_1(`{"a":{"b":4},"c":-1}`), 3)
	testing.expect_value(t, part_1(`{"a":[-1,1]}`), 0)
	testing.expect_value(t, part_1(`[-1,{"a":1}]`), 0)
	testing.expect_value(t, part_1(`[]`), 0)
	testing.expect_value(t, part_1(`{}`), 0)
}
