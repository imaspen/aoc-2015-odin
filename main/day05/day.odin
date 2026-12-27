package day05

import "core:fmt"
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

part_1 :: proc(input: string) -> int {
	input := input
	total := 0
	lines: for line in strings.split_lines_iterator(&input) {
		prev := '\u0000'
		has_double := false
		vowels := 0
		for char in line {
			if prev == char {
				has_double = true
			}
			if is_vowel(char) {
				vowels += 1
			}
			if is_naughty(prev, char) {
				continue lines
			}
			prev = char
		}
		if has_double && vowels >= 3 {
			total += 1
		}
	}
	return total
}

part_2 :: proc(input: string) -> string {
	return "part 2 unimplemented"
}

is_vowel :: proc(ch: rune) -> bool {
	switch ch {
	case 'a':
		return true
	case 'e':
		return true
	case 'i':
		return true
	case 'o':
		return true
	case 'u':
		return true
	case:
		return false
	}
}

is_naughty :: proc(prev: rune, curr: rune) -> bool {
	switch prev {
	case 'a':
	case 'c':
	case 'p':
	case 'x':
	case:
		return false
	}
	return prev + 1 == curr
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	input := """
		ugknbfddgicrmopn
		aaa
		jchzalrnumimnmhp
		haegwjzuvuyypxyu
		dvszwmarrgswjxmb
		"""


	testing.expect_value(t, part_1(input), 2)
}
