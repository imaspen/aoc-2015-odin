package day18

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

part_1 :: proc(input: string, steps := 100) -> int {
	lights, dim := parse_input(input)
	defer delete(lights)
	next_lights := make([]bool, 100 * 100)
	defer delete(next_lights)

	for _ in 0 ..< steps {
		step(lights, next_lights, dim)
		lights, next_lights = next_lights, lights
	}

	total := 0
	for y in 0 ..< dim {
		for x in 0 ..< dim {
			if light_on(lights, x, y) do total += 1
		}
	}
	return total
}

part_2 :: proc(input: string) -> int {
	unimplemented("part 2 unimplemented")
}

step :: proc(lights, result: []bool, dim: int) {
	for y in 0 ..< dim {
		for x in 0 ..< dim {
			on := light_on(lights, x, y)
			nbors := neighbors_on(lights, x, y)
			next_on := nbors == 3 || (on && nbors == 2)
			set_light(result, x, y, next_on)
		}
	}
}

neighbors_on :: proc(lights: []bool, x, y: int) -> (total := 0) {
	if light_on(lights, x - 1, y - 1) do total += 1
	if light_on(lights, x + 0, y - 1) do total += 1
	if light_on(lights, x + 1, y - 1) do total += 1
	if light_on(lights, x - 1, y + 0) do total += 1
	if light_on(lights, x + 1, y + 0) do total += 1
	if light_on(lights, x - 1, y + 1) do total += 1
	if light_on(lights, x + 0, y + 1) do total += 1
	if light_on(lights, x + 1, y + 1) do total += 1
	return
}

light_on :: proc(lights: []bool, x, y: int) -> bool {
	return 0 <= x && x < 100 && 0 <= y && y < 100 && lights[y * 100 + x]
}

set_light :: proc(lights: []bool, x, y: int, to_val: bool) {
	assert(0 <= x && x < 100 && 0 <= y && y < 100)
	lights[y * 100 + x] = to_val
}

parse_input :: proc(input: string) -> ([]bool, int) {
	light_map := make([]bool, 100 * 100)

	it := input
	y := 0
	for line in strings.split_lines_iterator(&it) {
		for ch, x in line {
			light_map[y * 100 + x] = ch == '#'
		}
		y += 1
	}

	return light_map, y
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		.#.#.#
		...##.
		#....#
		..#...
		#.#..#
		####..
		```

	testing.expect_value(t, part_1(TEST_INPUT, 4), 4)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	// testing.expect_value(t, part_2(""), 0)
}
