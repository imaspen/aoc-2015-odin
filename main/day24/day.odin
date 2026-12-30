package day24

import "core:container/queue"
import "core:fmt"
import "core:math"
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
	weights := parse_input(input)
	return(
		search(weights[:], math.sum(weights[:]) / 3, 3) or_else panic(
			"failed to find valid permutation",
		) \
	)
}

part_2 :: proc(input: string) -> int {
	weights := parse_input(input)
	return(
		search(weights[:], math.sum(weights[:]) / 4, 4) or_else panic(
			"failed to find valid permutation",
		) \
	)
}

parse_input :: proc(input: string) -> (res: [dynamic; 32]int) {
	it := input
	for line in strings.split_lines_iterator(&it) {
		append(&res, strconv.parse_int(line) or_else panic("failed to parse input"))
	}
	return
}

State :: struct {
	i, sum:   int,
	included: bit_set[0 ..< 32],
}

search :: proc(
	weights: []int,
	target: int,
	groups: int,
	skipped_weights := bit_set[0 ..< 32]{},
) -> (
	int,
	bool,
) {
	q: queue.Queue(State)
	next_q: queue.Queue(State)
	queue.init(&q)
	defer queue.destroy(&q)
	queue.init(&next_q)
	defer queue.destroy(&next_q)

	queue.push(&next_q, {-1, 0, {}})

	for queue.len(next_q) > 0 {
		next_q, q = q, next_q
		queue.clear(&next_q)
		best_state: Maybe(State)
		best_qe: int
		for state in queue.pop_front_safe(&q) {
			if state.sum == target {
				qe := calc_qe(weights, state.included)
				if best, ok := best_state.?; !ok || qe < best_qe {
					best_state = state
					best_qe = qe
				}
			}

			next_i := state.i + 1
			if next_i >= len(weights) do continue
			queue.push_back(&q, {next_i, state.sum, state.included})
			if next_i not_in skipped_weights {
				queue.push_back(
					&next_q,
					{next_i, state.sum + weights[next_i], state.included + {next_i}},
				)
			}
		}
		if best, ok := best_state.?; ok {
			if groups > 2 {
				_, ok := search(weights, target, groups - 1, skipped_weights + best.included)
				if ok {
					return best_qe, true
				}
			} else {
				return best_qe, true
			}
		}
	}

	return {}, false
}

calc_qe :: proc(weights: []int, items: bit_set[0 ..< 32]) -> (res := 1) {
	for i in items do res *= weights[i]
	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("1\n2\n3\n4\n5\n7\n8\n9\n10\n11"), 99)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_2("1\n2\n3\n4\n5\n7\n8\n9\n10\n11"), 44)
}
