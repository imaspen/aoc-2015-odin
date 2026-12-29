package day00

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
	return 0
}

part_2 :: proc(input: string) -> int {
	unimplemented("part 2 unimplemented")
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1(""), 0)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	// testing.expect_value(t, part_2(""), 0)
}
