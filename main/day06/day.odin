package day06

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:text/regex"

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
	input := input

	parser := create_parser()
	defer destroy_parser(&parser)

	state := make([][1000]bool, 1000)
	defer delete(state)

	for line in strings.split_lines_iterator(&input) {
		parse_instr(&parser, line)

		for &row in state[parser.nums[1]:parser.nums[3] + 1] {
			for &cell in row[parser.nums[0]:parser.nums[2] + 1] {
				switch parser.instr {
				case "turn on":
					cell = true
				case "turn off":
					cell = false
				case "toggle":
					cell ~= true
				case:
					panic("failed to parse input")
				}
			}
		}
	}

	total := 0
	for &row in state do total += slice.count(row[:], true)
	return total
}

part_2 :: proc(input: string) -> string {
	return "part 2 unimplemented"
}

Parser :: struct {
	pattern: regex.Regular_Expression,
	capture: regex.Capture,
	instr:   string,
	nums:    [4]int,
}

create_parser :: proc() -> Parser {
	return Parser {
		pattern = regex.create(
			`(toggle|turn (?:off|on)) (\d+),(\d+) through (\d+),(\d+)`,
		) or_else panic("creating regex failed"),
		capture = regex.preallocate_capture(),
	}
}

destroy_parser :: proc(p: ^Parser) {
	regex.destroy(p.capture)
	regex.destroy(p.pattern)
}

parse_instr :: proc(p: ^Parser, line: string) {
	num_groups, success := regex.match_with_preallocated_capture(p.pattern, line, &p.capture)
	if num_groups != 6 || !success {
		panic("unexpected input format")
	}

	p.instr = p.capture.groups[1]

	#unroll for i in 0 ..< 4 {
		p.nums[i] =
			strconv.parse_int(p.capture.groups[i + 2]) or_else panic("unexpected input format")
	}

	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	input := """
		turn on 0,0 through 999,999
		toggle 0,0 through 999,0
		turn off 499,499 through 500,500
		"""


	testing.expect_value(t, part_1(input), 998_996)
}
