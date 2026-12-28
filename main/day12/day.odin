package day12

import "core:encoding/json"
import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:unicode/utf8"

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
	rest := input
	total := 0
	for num in num_iter(&rest) do total += num
	return total
}

part_2 :: proc(input: string) -> int {
	data := json.parse(input) or_else panic("failed to parse input")
	defer json.destroy_value(data)
	return count_value(data)
}

count_value :: proc(val: json.Value) -> int {
	switch v in val {
	case json.Null, json.Boolean, json.String:
		return 0
	case json.Integer:
		return int(v)
	case json.Float:
		return int(v)
	case json.Array:
		return count_array(v)
	case json.Object:
		return count_object(v)
	case:
		panic("unexpected val type")
	}
}

count_array :: proc(val: json.Array) -> int {
	total := 0
	for entry in val do total += count_value(entry)
	return total
}

count_object :: proc(val: json.Object) -> int {
	total := 0
	for _, v in val {
		if (v.(json.String) or_else "") == "red" do return 0
		total += count_value(v)
	}
	return total
}

num_iter :: proc(str: ^string) -> (rem: int, ok := true) {
	num_start_pos := 0
	for ch in str {
		if is_num_char(ch) {
			str^ = str[num_start_pos:]
			return extract_num(str), true
		}
		num_start_pos += utf8.rune_size(ch)
	}
	return 0, false
}

extract_num :: proc(str: ^string) -> int {
	num_end_pos := 0
	for ch in str {
		if !is_num_char(ch) do break
		num_end_pos += utf8.rune_size(ch)
	}
	num := strconv.parse_int(str[:num_end_pos]) or_else panic("failed to parse int")
	str^ = str[num_end_pos:]
	return num
}

is_num_char :: proc(ch: rune) -> bool {
	return ch == '-' || (ch >= '0' && ch <= '9')
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1(`[1,2,3]`), 6)
	testing.expect_value(t, part_1(`{"a":2,"b":4}`), 6)
	testing.expect_value(t, part_1(`[[[3]]]`), 3)
	testing.expect_value(t, part_1(`{"a":{"b":4},"c":-1}`), 3)
	testing.expect_value(t, part_1(`{"a":[-1,1]}`), 0)
	testing.expect_value(t, part_1(`[-1,{"a":1}]`), 0)
	testing.expect_value(t, part_1(`[]`), 0)
	testing.expect_value(t, part_1(`{}`), 0)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_2(`[1,2,3]`), 6)
	testing.expect_value(t, part_2(`[1,{"c":"red","b":2},3]`), 4)
	testing.expect_value(t, part_2(`{"d":"red","e":[1,2,3,4],"f":5}`), 0)
	testing.expect_value(t, part_2(`[1,"red",5]`), 6)
}
