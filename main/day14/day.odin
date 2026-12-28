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
		return fmt.tprint(part_2(input))
	case:
		panic("unexpected part")
	}
}

part_1 :: proc(input: string, time: int = 2503) -> int {
	it := input
	best := 0
	for line in strings.split_lines_iterator(&it) {
		reindeer := parse_line(line)
		dist := get_distance_at(reindeer, time)
		best = max(best, dist)
	}
	return best
}

part_2 :: proc(input: string, time: int = 2503) -> int {
	dyn_reindeer := make([dynamic]Reindeer)
	defer delete(dyn_reindeer)

	it := input
	for line in strings.split_lines_iterator(&it) {
		append(&dyn_reindeer, parse_line(line))
	}

	reindeer := dyn_reindeer[:]

	curr := make([]int, len(reindeer))
	defer delete(curr)
	scores := make([]int, len(reindeer))
	defer delete(scores)

	for t in 1 ..= time {
		for r, i in reindeer do curr[i] = get_distance_at(r, t)

		best := 0
		for dist in curr do best = max(dist, best)
		for dist, i in curr {
			if dist == best do scores[i] += 1
		}
	}

	best := 0
	for score in scores do best = max(best, score)
	return best
}

get_distance_at :: proc(reindeer: Reindeer, time: int) -> int {
	cycle_len := reindeer.endurance + reindeer.recovery
	full_cycles := time / cycle_len
	part_cycle := time % cycle_len
	if part_cycle >= reindeer.endurance {
		full_cycles += 1
		part_cycle = 0
	}
	return full_cycles * reindeer.endurance * reindeer.speed + part_cycle * reindeer.speed
}

parse_line :: proc(line: string) -> Reindeer {
	parts := strings.fields(line)
	defer delete(parts)
	return Reindeer {
		strconv.parse_int(parts[3]) or_else panic("failed to parse line"),
		strconv.parse_int(parts[6]) or_else panic("failed to parse line"),
		strconv.parse_int(parts[13]) or_else panic("failed to parse line"),
		0,
	}
}

Reindeer :: struct {
	speed, endurance, recovery, points: int,
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.
		Dancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.
		```

	testing.expect_value(t, part_1(TEST_INPUT, 1000), 1120)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		Comet can fly 14 km/s for 10 seconds, but then must rest for 127 seconds.
		Dancer can fly 16 km/s for 11 seconds, but then must rest for 162 seconds.
		```

	testing.expect_value(t, part_2(TEST_INPUT, 1000), 689)
}
