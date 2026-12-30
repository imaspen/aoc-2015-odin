package day20

import "core:fmt"
import "core:math"
import "core:strconv"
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
	target := strconv.parse_int(input) or_else panic("failed to parse input")
	target /= 10
	seen := make(map[int]struct{})
	defer delete(seen)
	for i in 1 ..< target {
		if factor_sum(i, &seen) >= target do return i
	}
	panic("failed to find target")
}

part_2 :: proc(input: string) -> int {
	input := strconv.parse_int(input) or_else panic("failed to parse input")
	target := input / 11
	if input % 11 != 0 do target += 1

	seen := make(map[int]struct{})
	defer delete(seen)

	for i in 1 ..= target {
		if factor_sum_lim(i, &seen) >= target do return i
	}

	panic("failed to find target")
}

factor_sum_lim :: proc(n: int, seen: ^map[int]struct{}) -> (sum := 0) {
	clear(seen)
	start := 1
	step := n & 1 == 0 ? 1 : 2
	lim := int(math.sqrt(f64(n)))
	for i := start; i <= lim; i += step {
		if (n % i == 0) {
			if check_factor(i, n, seen) {
				sum += i
			}
			x := n / i
			if check_factor(x, n, seen) {
				sum += x
			}
		}
	}
	return
}

check_factor :: proc(factor, of: int, seen: ^map[int]struct{}) -> bool {
	if factor in seen do return false
	seen[factor] = {}
	return factor * 50 >= of
}

factor_sum :: proc(n: int, seen: ^map[int]struct{}) -> (sum := 0) {
	clear(seen)
	step := n & 1 == 0 ? 1 : 2
	lim := int(math.sqrt(f64(n)))
	for i := 1; i <= lim; i += step {
		if (n % i == 0) {
			if i not_in seen {
				sum += i
				seen[i] = {}
			}
			x := n / i
			if x not_in seen {
				sum += x
				seen[x] = {}
			}
		}
	}
	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("70"), 4)
}
