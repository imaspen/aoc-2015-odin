package day16

import "core:fmt"
import "core:strconv"
import "core:strings"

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
	it := input
	for aunt in aunt_iter(&it) {
		if is_target(aunt) do return aunt.id
	}
	panic("match not found")
}

part_2 :: proc(input: string) -> int {
	it := input
	for aunt in aunt_iter(&it) {
		if is_retro_target(aunt) do return aunt.id
	}
	panic("match not found")
}

is_retro_target :: proc(aunt: Aunt) -> bool {
	return(
		(aunt.cats.? or_else 8) > 7 &&
		(aunt.trees.? or_else 4) > 3 &&
		(aunt.pomeranians.? or_else 2) < 3 &&
		(aunt.goldfish.? or_else 4) < 5 &&
		is_valid(aunt.children, TARGET.children) &&
		is_valid(aunt.samoyeds, TARGET.samoyeds) &&
		is_valid(aunt.akitas, TARGET.akitas) &&
		is_valid(aunt.vizslas, TARGET.vizslas) &&
		is_valid(aunt.cars, TARGET.cars) &&
		is_valid(aunt.perfumes, TARGET.perfumes) \
	)
}

is_target :: proc(aunt: Aunt) -> bool {
	return(
		is_valid(aunt.children, TARGET.children) &&
		is_valid(aunt.cats, TARGET.cats) &&
		is_valid(aunt.samoyeds, TARGET.samoyeds) &&
		is_valid(aunt.pomeranians, TARGET.pomeranians) &&
		is_valid(aunt.akitas, TARGET.akitas) &&
		is_valid(aunt.vizslas, TARGET.vizslas) &&
		is_valid(aunt.goldfish, TARGET.goldfish) &&
		is_valid(aunt.trees, TARGET.trees) &&
		is_valid(aunt.cars, TARGET.cars) &&
		is_valid(aunt.perfumes, TARGET.perfumes) \
	)
}

is_valid :: proc(lhs: Maybe(int), rhs: Maybe(int)) -> bool {
	switch lhs in lhs {
	case int:
		rhs := rhs.? or_else panic("target field missing")
		return lhs == rhs
	case:
		return true
	}
}

aunt_iter :: proc(input: ^string) -> (aunt: Aunt, ok := true) {
	line := strings.split_lines_iterator(input) or_return
	_, _ = strings.fields_iterator(&line) // skip "Sue"
	aunt.id = parse_int(strings.fields_iterator(&line) or_else panic("failed to parse aunt"))

	field_name := ""
	for field in strings.fields_iterator(&line) {
		if field_name == "" {
			field_name = field
			continue
		}

		v := parse_int(field)
		switch field_name {
		case "children:":
			aunt.children = v
		case "cats:":
			aunt.cats = v
		case "samoyeds:":
			aunt.samoyeds = v
		case "pomeranians:":
			aunt.pomeranians = v
		case "akitas:":
			aunt.akitas = v
		case "vizslas:":
			aunt.vizslas = v
		case "goldfish:":
			aunt.goldfish = v
		case "trees:":
			aunt.trees = v
		case "cars:":
			aunt.cars = v
		case "perfumes:":
			aunt.perfumes = v
		case:
			panic("unrecognized aunt field")
		}
		field_name = ""
	}

	assert(field_name == "")

	return
}

parse_int :: proc(str: string) -> int {
	return strconv.parse_int(strings.trim_right(str, ",:")) or_else panic("failed to parse int")
}

Aunt :: struct {
	id:          int,
	children:    Maybe(int),
	cats:        Maybe(int),
	samoyeds:    Maybe(int),
	pomeranians: Maybe(int),
	akitas:      Maybe(int),
	vizslas:     Maybe(int),
	goldfish:    Maybe(int),
	trees:       Maybe(int),
	cars:        Maybe(int),
	perfumes:    Maybe(int),
}

TARGET :: Aunt {
	children    = 3,
	cats        = 7,
	samoyeds    = 2,
	pomeranians = 3,
	akitas      = 0,
	vizslas     = 0,
	goldfish    = 5,
	trees       = 3,
	cars        = 2,
	perfumes    = 1,
}
