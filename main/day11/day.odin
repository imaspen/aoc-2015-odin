package day11

import "core:fmt"
import "core:strings"
import "core:testing"

import "../util"

run :: proc(part: util.Part, input: string) -> string {
	switch part {
	case .One:
		return part_1(input)
	case .Two:
		return part_2(input)
	case:
		panic("unexpected part")
	}
}

part_1 :: proc(input: string) -> string {
	pw := parse_password(input)
	increment_password(&pw)
	for invalid_password(&pw) do increment_password(&pw)
	return format_password(pw)
}

part_2 :: proc(input: string) -> string {
	pw := parse_password(input)
	increment_password(&pw)
	for invalid_password(&pw) do increment_password(&pw)
	increment_password(&pw)
	for invalid_password(&pw) do increment_password(&pw)
	return format_password(pw)
}

Password :: [dynamic; 32]u8

format_password :: proc(pw: Password) -> string {
	sb := strings.builder_make(context.temp_allocator)
	#reverse for b in pw {
		fmt.sbprintf(&sb, "%c", b + 'a')
	}
	return strings.to_string(sb)
}

invalid_password :: proc(pw: ^Password) -> bool {
	return !(check_for_straight(pw) && check_for_doubles(pw))
}

check_for_doubles :: proc(pw: ^Password) -> bool {
	first: u8 = 26
	for pw := pw[:]; len(pw) >= 2; pw = pw[1:] {
		if pw[0] == pw[1] {
			if first != 26 && first != pw[0] {
				return true
			}
			first = pw[0]
			pw = pw[1:]
			continue
		}
	}

	return false
}

check_for_straight :: proc(pw: ^Password) -> bool {
	for pw := pw[:]; len(pw) >= 3; {
		first := pw[0]
		pw = pw[1:]
		second := pw[0]
		if first == 0 || first - 1 != second {
			continue
		}

		pw = pw[1:]
		third := pw[0]
		if second == 0 || second - 1 != third {
			continue
		}

		return true
	}

	return false
}

increment_password :: proc(pw: ^Password) {
	for &ch in pw {
		ch += 1
		if ch < 26 do return

		if ch == 'i' - 'a' || ch == 'l' - 'a' || ch == 'o' - 'a' {
			ch += 1
		}

		ch = 0
	}

	panic("password overflow")
}

parse_password :: proc(input: string) -> (pw: Password) {
	#reverse for char in input {
		v := u8(char)
		if v == 'i' || v == 'l' || v == 'o' {
			v += 1
			for &ch in pw {
				ch = 0
			}
		}
		v -= 'a'
		append(&pw, v)
	}
	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("ghijklmn"), "ghjaabcc")
}
