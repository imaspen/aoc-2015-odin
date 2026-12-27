package day01

import "core:fmt"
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
	floor := 0
	for char in input {
		switch char {
		case '(':
			floor += 1
		case ')':
			floor -= 1
		case:
			panic("unexpected char in input")
		}
	}
	return floor
}

part_2 :: proc(input: string) -> int {
	floor := 0
	for char, index in input {
		switch char {
		case '(':
			floor += 1
		case ')':
			floor -= 1
		case:
			panic("unexpected char in input")
		}
		if floor == -1 {
			return index + 1
		}
	}
	panic("floor -1 never reached")
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect(t, part_1("(())") == 0)
	testing.expect(t, part_1("()()") == 0)
	testing.expect(t, part_1("(((") == 3)
	testing.expect(t, part_1("(()(()(") == 3)
	testing.expect(t, part_1("))(((((") == 3)
	testing.expect(t, part_1("())") == -1)
	testing.expect(t, part_1("))(") == -1)
	testing.expect(t, part_1(")))") == -3)
	testing.expect(t, part_1(")())())") == -3)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	testing.expect(t, part_2(")") == 1)
	testing.expect(t, part_2("()())") == 5)
}
