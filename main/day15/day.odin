package day15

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

part_1 :: proc(input: string) -> int {
	ingredients := parse_ingredients(input)
	n := len(ingredients)

	best := 0
	iter := make_amount_iterator(n)
	amount_loop: for amounts in next_amounts(&iter) {
		sums := identity_ingredient(0)
		for i in 0 ..< n {
			sums += ingredients[i] * identity_ingredient(amounts[i])
		}
		prod := 1
		for amount, key in sums {
			if key == .Calories do continue
			if amount <= 0 do continue amount_loop
			prod *= amount
		}
		best = max(best, prod)
	}

	return best
}

part_2 :: proc(input: string) -> int {
	ingredients := parse_ingredients(input)
	n := len(ingredients)

	best := 0
	iter := make_amount_iterator(n)
	amount_loop: for amounts in next_amounts(&iter) {
		sums := identity_ingredient(0)
		for i in 0 ..< n {
			sums += ingredients[i] * identity_ingredient(amounts[i])
		}
		if sums[.Calories] != 500 do continue
		prod := 1
		for amount, key in sums {
			if key == .Calories do continue
			if amount <= 0 do continue amount_loop
			prod *= amount
		}
		best = max(best, prod)
	}

	return best
}

Amount_Iterator :: struct {
	done:                bool,
	amounts, used_after: [dynamic; 8]int,
	cursor:              int,
}

make_amount_iterator :: proc(n: int) -> (iter: Amount_Iterator) {
	assert(n > 1)
	for i in 0 ..< n {
		append(&iter.amounts, 1)
		append(&iter.used_after, n - i)
	}
	iter.amounts[0] = 102 - n
	iter.amounts[1] = 0
	iter.cursor = n - 1
	iter.done = false
	return
}

next_amounts :: proc(iter: ^Amount_Iterator) -> (amounts: []int, ok := false) {
	if iter.done do return

	for &amount, i in iter.amounts[1:] {
		i := i + 1

		used_after := 0
		for used in iter.amounts[i + 1:] do used_after += used

		max_amount := 100 - i - used_after

		if amount >= max_amount do continue

		amount += 1
		rem := 100 - used_after - amount
		for &prev in iter.amounts[1:i] {
			prev = 1
			rem -= 1
		}
		iter.amounts[0] = rem

		return iter.amounts[:], true
	}

	iter.done = true
	return
}

parse_ingredients :: proc(input: string) -> (res: Ingredients) {
	it := input
	for line in strings.split_lines_iterator(&it) {
		append(&res, parse_ingredient(line))
	}
	return
}

parse_ingredient :: proc(line: string) -> (res: Ingredient) {
	it := line
	_, _ = strings.fields_iterator(&it) // skip ingredient name
	for stat, i in Stat {
		_, _ = strings.fields_iterator(&it) // skip field name
		field := strings.fields_iterator(&it) or_else panic("failed to parse_field")
		res[stat] = parse_ingredient_stat(field)
	}
	return
}

parse_ingredient_stat :: proc(str: string) -> int {
	num_str := strings.trim_suffix(str, ",")
	return strconv.parse_int(num_str) or_else panic("failed to parse ingredient quantity")
}

identity_ingredient :: proc(val: int) -> Ingredient {
	return {.Capacity ..= .Calories = val}
}

Ingredients :: [dynamic; 8]Ingredient
Stat :: enum {
	Capacity,
	Durability,
	Flavor,
	Texture,
	Calories,
}
Ingredient :: [Stat]int

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8
		Cinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3
		```

	testing.expect_value(t, part_1(TEST_INPUT), 62842880)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		Butterscotch: capacity -1, durability -2, flavor 6, texture 3, calories 8
		Cinnamon: capacity 2, durability 3, flavor -2, texture -1, calories 3
		```

	testing.expect_value(t, part_2(TEST_INPUT), 57600000)
}
