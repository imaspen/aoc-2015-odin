package day03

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
	visited := make(map[[2]int]struct{})
	defer delete(visited)

	pos := [2]int{0, 0}
	visited[pos] = {}

	for char in input {
		move(&pos, char)
		visited[pos] = {}
	}

	return len(visited)
}

part_2 :: proc(input: string) -> int {
	visited := make(map[[2]int]struct{})
	defer delete(visited)

	pos_1 := [2]int{0, 0}
	pos_2 := [2]int{0, 0}
	visited[pos_1] = {}

	for char, i in input {
		pos := i & 1 == 0 ? &pos_1 : &pos_2
		move(pos, char)
		visited[pos^] = {}
	}

	return len(visited)
}

move :: proc(pos: ^[2]int, char: rune) {
	switch char {
	case '^':
		pos[1] -= 1
	case 'v':
		pos[1] += 1
	case '<':
		pos[0] -= 1
	case '>':
		pos[0] += 1
	case:
		panic("unexpected input value")
	}
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1(">"), 2)
	testing.expect_value(t, part_1("^>v<"), 4)
	testing.expect_value(t, part_1("^v^v^v^v^v"), 2)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_2("^v"), 3)
	testing.expect_value(t, part_2("^>v<"), 3)
	testing.expect_value(t, part_2("^v^v^v^v^v"), 11)
}
