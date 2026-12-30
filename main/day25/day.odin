package day25

import "core:fmt"
import "core:strconv"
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

part_1 :: proc(input: string) -> u64 {
	target_x, target_y := parse_input(input)

	curr, x, y: u64 = 20151125, 1, 1

	for x != target_x || y != target_y {
		curr *= 252533
		curr %= 33554393

		x += 1
		y -= 1
		if y == 0 do x, y = 1, x
	}

	return curr
}

part_2 :: proc(input: string) -> string {
	return "Merry Christmas! 🎄"
}

parse_input :: proc(input: string) -> (u64, u64) {
	n_1, n := "", ""

	it := input[80:len(input) - 1]
	for field in strings.split_iterator(&it, ", column ") {
		n_1, n = n, field
	}

	col := strconv.parse_u64(n) or_else panic("failed to parse input")
	row := strconv.parse_u64(n_1) or_else panic("failed to parse input")

	return col, row
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(
		t,
		part_1(
			"To continue, please consult the code grid in the manual.  Enter the code at row 6, column 6.",
		),
		27995004,
	)
}
