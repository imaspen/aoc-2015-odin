package day13

import "core:fmt"
import "core:slice"
import "core:strconv"
import "core:strings"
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
	dyn_ids, seat_scores := parse_input(input)
	defer delete(dyn_ids)
	defer delete(seat_scores)

	ids := dyn_ids[:]

	it := slice.make_permutation_iterator(ids)
	defer slice.destroy_permutation_iterator(it)

	max_diff := 0
	for slice.permute(&it) {
		total := seat_scores[{slice.last(ids), ids[0]}]
		total += seat_scores[{ids[0], slice.last(ids)}]
		for i := 0; i + 1 < len(ids); i += 1 {
			total += seat_scores[{ids[i], ids[i + 1]}]
			total += seat_scores[{ids[i + 1], ids[i]}]
		}
		max_diff = max(max_diff, total)
	}
	return max_diff
}

part_2 :: proc(input: string) -> int {
	dyn_ids, seat_scores := parse_input(input)
	defer delete(dyn_ids)
	defer delete(seat_scores)

	for id in dyn_ids {
		seat_scores[{id, 'U'}] = 0
		seat_scores[{'U', id}] = 0
	}
	append(&dyn_ids, 'U')

	ids := dyn_ids[:]

	it := slice.make_permutation_iterator(ids)
	defer slice.destroy_permutation_iterator(it)

	max_diff := 0
	for slice.permute(&it) {
		total := seat_scores[{slice.last(ids), ids[0]}]
		total += seat_scores[{ids[0], slice.last(ids)}]
		for i := 0; i + 1 < len(ids); i += 1 {
			total += seat_scores[{ids[i], ids[i + 1]}]
			total += seat_scores[{ids[i + 1], ids[i]}]
		}
		max_diff = max(max_diff, total)
	}
	return max_diff
}

Id_List :: [dynamic]Id
Seat_Scores :: map[[2]Id]int

parse_input :: proc(input: string) -> (ids: Id_List, seat_scores: Seat_Scores) {
	seen_ids: bit_set[u8('A') ..< 'Z']
	it := input
	for line in parsed_line_iter(&it) {
		seat_scores[{line.lhs, line.rhs}] = line.score
		if line.lhs not_in seen_ids {
			append(&ids, line.lhs)
			seen_ids += {line.lhs}
		}
		if line.rhs not_in seen_ids {
			append(&ids, line.rhs)
			seen_ids += {line.rhs}
		}
	}
	return ids, seat_scores
}

parsed_line_iter :: proc(it: ^string) -> (line: Line, ok := true) {
	line = parse_line(strings.split_lines_iterator(it) or_return)
	return
}

parse_line :: proc(line: string) -> Line {
	parts := get_line_parts(line)
	score := strconv.parse_int(parts.score) or_else panic("failed to parse happiness")
	if parts.sign == "lose" do score *= -1
	else do assert(parts.sign == "gain")

	return {parse_id(parts.lhs), parse_id(parts.rhs), score}
}

parse_id :: proc(str: string) -> Id {
	id := utf8.rune_at(str, 0)
	assert('A' <= id && id <= 'Z')
	return u8(id)
}

get_line_parts :: proc(line: string) -> Line_Parts {
	fields := strings.fields(line)
	defer delete(fields)
	assert(len(fields) == 11)
	return {fields[0], fields[2], fields[3], fields[10]}
}

Line_Parts :: struct {
	lhs, sign, score, rhs: string,
}

Id :: u8

Line :: struct {
	lhs, rhs: Id,
	score:    int,
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		Alice would gain 54 happiness units by sitting next to Bob.
		Alice would lose 79 happiness units by sitting next to Carol.
		Alice would lose 2 happiness units by sitting next to David.
		Bob would gain 83 happiness units by sitting next to Alice.
		Bob would lose 7 happiness units by sitting next to Carol.
		Bob would lose 63 happiness units by sitting next to David.
		Carol would lose 62 happiness units by sitting next to Alice.
		Carol would gain 60 happiness units by sitting next to Bob.
		Carol would gain 55 happiness units by sitting next to David.
		David would gain 46 happiness units by sitting next to Alice.
		David would lose 7 happiness units by sitting next to Bob.
		David would gain 41 happiness units by sitting next to Carol.
		```


	testing.expect_value(t, part_1(TEST_INPUT), 330)
}
