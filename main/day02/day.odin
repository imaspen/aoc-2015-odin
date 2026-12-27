package day02

import "core:fmt"
import "core:math"
import "core:slice"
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

part_1 :: proc(input: string) -> int {
	total := 0
	input := input
	for row in strings.split_lines_iterator(&input) {
		row := row
		dims := [3]int{}
		i := 0
		for part in strings.split_by_byte_iterator(&row, 'x') {
			dims[i] = strconv.parse_int(part) or_else panic("failed to parse input")
			i += 1
		}
		areas := []int{dims[0] * dims[1], dims[0] * dims[2], dims[1] * dims[2]}
		min_area := slice.min(areas)
		surface_area := math.sum(areas)
		total += min_area + surface_area * 2
	}
	return total
}

part_2 :: proc(input: string) -> int {
	total := 0
	input := input
	for row in strings.split_lines_iterator(&input) {
		row := row
		dims := [3]int{}
		i := 0
		for part in strings.split_by_byte_iterator(&row, 'x') {
			dims[i] = strconv.parse_int(part) or_else panic("failed to parse input")
			i += 1
		}
		slice.sort(dims[:])
		ribbon_len := 2 * (dims[0] + dims[1])
		volume := math.prod(dims[:])
		total += ribbon_len + volume
	}
	return total
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("2x3x4"), 58)
	testing.expect_value(t, part_1("1x1x10"), 43)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_2("2x3x4"), 34)
	testing.expect_value(t, part_2("1x1x10"), 14)
}
