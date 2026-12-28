package day10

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

part_1 :: proc(input: string, iterations: uint = 40) -> int {
	sb_a := strings.builder_make() or_else panic("failed to create string builder")
	defer strings.builder_destroy(&sb_a)
	sb_b := strings.builder_make() or_else panic("failed to create string builder")
	defer strings.builder_destroy(&sb_b)

	strings.write_string(&sb_b, input)

	for _ in 0 ..< iterations {
		count_str(&sb_a, strings.to_string(sb_b))
		sb_a, sb_b = sb_b, sb_a
	}

	return strings.builder_len(sb_b)
}

part_2 :: proc(input: string) -> int {
	return part_1(input, 50)
}

count_str :: proc(sb: ^strings.Builder, input: string) {
	strings.builder_reset(sb)
	prev := ' '
	count := 0
	for char in input {
		if prev == char {
			count += 1
			continue
		}

		if count > 0 {
			fmt.sbprint(sb, count, prev, sep = "")
		}

		count = 1
		prev = char
	}
	if count > 0 {
		fmt.sbprint(sb, count, prev, sep = "")
	}
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	sb := strings.builder_make() or_else panic("failed to create string builder")
	defer strings.builder_destroy(&sb)
	count_str(&sb, "111221")
	testing.expect_value(t, strings.to_string(sb), "312211")
	testing.expect_value(t, part_1("111221", 1), len("312211"))
}
