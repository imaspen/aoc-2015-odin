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
		return fmt.tprint(part_2(input))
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

part_2 :: proc(input: string) -> int {
	input := input
	total := 0
	lines: for line in strings.split_lines_iterator(&input) {
		pair_buf := [20][2]rune{}
		pairs := pair_buf[:0]
		prev := [2]rune{}
		has_repeat_pair := false
		has_aba := false
		for char in line {
			if prev[0] == char {
				has_aba = true
			}

			if !has_repeat_pair {
				for pair in pairs {
					if pair[0] == prev[1] && pair[1] == char {
						has_repeat_pair = true
						break
					}
				}
			}

			pairs = pair_buf[:len(pairs) + 1]
			pair := &pairs[len(pairs) - 1]
			pair[0] = prev[0]
			pair[1] = prev[1]

			prev[0] = prev[1]
			prev[1] = char
		}

		if has_repeat_pair && has_aba {
			total += 1
		}
	}
	return total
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

@(test)
part_2_test :: proc(t: ^testing.T) {
	input := """
		qjhvhtzxzqqjkmpb
		xxyxx
		uurcxstgmygtbstg
		ieodomkazucvgmuy
		"""


	testing.expect_value(t, part_2(input), 2)
}
