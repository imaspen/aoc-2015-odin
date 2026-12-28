package day14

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
		return part_2(input)
	case:
		panic("unexpected part")
	}
}

part_1 :: proc(input: string, time: int = 2503) -> int {
	it := input
	best := 0
	for line in strings.split_lines_iterator(&it) {
		reindeer := parse_line(line)
		cycle_len := reindeer.endurance + reindeer.recovery
		full_cycles := time / cycle_len
		part_cycle := time % cycle_len
		if part_cycle >= reindeer.endurance {
			full_cycles += 1
			part_cycle = 0
		}
		dist := full_cycles * reindeer.endurance * reindeer.speed + part_cycle * reindeer.speed
		best = max(best, dist)
	}
	return best
}

part_2 :: proc(input: string) -> string {
	return "part 2 unimplemented"
}

parse_line :: proc(line: string) -> Reindeer {
	parts := strings.fields(line)
	defer delete(parts)
	return Reindeer {
		strconv.parse_int(parts[3]) or_else panic("failed to parse line"),
		strconv.parse_int(parts[6]) or_else panic("failed to parse line"),
		strconv.parse_int(parts[13]) or_else panic("failed to parse line"),
	}
}

Reindeer :: struct {
	speed, endurance, recovery: int,
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.
		Dancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.
		```

	testing.expect_value(t, part_1(TEST_INPUT, 1000), 1120)
}
