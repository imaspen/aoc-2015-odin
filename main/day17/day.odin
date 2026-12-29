package day17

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

part_1 :: proc(input: string, store := 150) -> int {
	buckets := parse_input(input)

	matches := 0
	for n in 1 ..< (1 << uint(len(buckets))) {
		n := n
		total := 0
		for val in buckets {
			if (n & 1) == 1 do total += val
			n >>= 1
		}
		if total == store do matches += 1
	}

	return matches
}

part_2 :: proc(input: string, store := 150) -> int {
	buckets := parse_input(input)

	matches := make(map[int]int)
	defer delete(matches)
	for n in 1 ..< (1 << uint(len(buckets))) {
		n := n
		total := 0
		used := 0
		for val in buckets {
			if (n & 1) == 1 {
				total += val
				used += 1
			}
			n >>= 1
		}
		if total == store {
			matches[used] += 1
		}
	}

	best_key := len(matches)
	for k in matches do best_key = min(k, best_key)
	return matches[best_key]
}

parse_input :: proc(input: string) -> (res: Ints) {
	it := input
	for line in strings.split_lines_iterator(&it) {
		val := strconv.parse_int(line) or_else panic("failed to parse input")
		append(&res, val)
	}
	return
}

Ints :: [dynamic; 32]int

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("20\n15\n10\n5\n5", 25), 4)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_2("20\n15\n10\n5\n5", 25), 3)
}
