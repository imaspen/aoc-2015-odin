package day22

import pq "core:container/priority_queue"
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

part_1 :: proc(input: string, player_hp := 50, player_mp := 500) -> int {
	state := make_initial_state(input, player_hp, player_mp)
	return search(state)
}

part_2 :: proc(input: string) -> int {
	state := make_initial_state(input, 50, 500)
	return search(state, true)
}

// 1309 too high

search :: proc(start_state: State, hard_mode := false) -> int {
	q := make_queue()
	defer pq.destroy(&q)
	dist := make(map[State]int)
	defer delete(dist)

	dist[start_state] = 0
	pq.push(&q, {start_state, 0})

	for state in pq.pop_safe(&q) {
		if best, ok := dist[state.state]; ok && best < state.mp_spent {
			continue
		}
		if state.boss.hp <= 0 do return state.mp_spent

		next_state := state

		if hard_mode && next_state.next_turn == .Player {
			next_state.player.hp -= 1
		}
		if next_state.player.hp <= 0 do continue

		player_armor := 0
		if state.player.shield_durr > 0 {
			player_armor = 7
			next_state.player.shield_durr -= 1
		}

		if state.player.poison_durr > 0 {
			next_state.player.poison_durr -= 1
			next_state.boss.hp -= 3
			if next_state.boss.hp <= 0 {
				return state.mp_spent
			}
		}

		if state.player.recharge_durr > 0 {
			next_state.player.recharge_durr -= 1
			next_state.player.mp += 101
		}

		switch state.next_turn {
		case .Boss:
			next_state.next_turn = .Player
			damage := max(1, next_state.boss.damage - player_armor)
			next_state.player.hp -= damage
			if next_state.player.hp <= 0 do continue
			maybe_add_state(&q, &dist, next_state)
		case .Player:
			next_state.next_turn = .Boss

			if next_state.player.mp < 53 do continue
			maybe_add_state(&q, &dist, make_missile_state(next_state))

			if next_state.player.mp < 73 do continue
			maybe_add_state(&q, &dist, make_drain_state(next_state))

			if next_state.player.mp < 113 do continue
			if next_state.player.shield_durr == 0 {
				maybe_add_state(&q, &dist, make_shield_state(next_state))
			}

			if next_state.player.mp < 173 do continue
			if next_state.player.poison_durr == 0 {
				maybe_add_state(&q, &dist, make_poison_state(next_state))
			}

			if next_state.player.mp < 229 do continue
			if next_state.player.recharge_durr == 0 {
				maybe_add_state(&q, &dist, make_recharge_state(next_state))
			}
		}
	}

	panic("failed to find winning route")
}

make_missile_state :: proc(state: Q_State) -> Q_State {
	res := state
	res.mp_spent += 53
	res.player.mp -= 53
	res.boss.hp -= 4
	return res
}

make_drain_state :: proc(state: Q_State) -> Q_State {
	res := state
	res.mp_spent += 73
	res.player.mp -= 73
	res.boss.hp -= 2
	res.player.hp += 2
	return res
}

make_shield_state :: proc(state: Q_State) -> Q_State {
	res := state
	res.mp_spent += 113
	res.player.mp -= 113
	res.player.shield_durr = 6
	return res
}

make_poison_state :: proc(state: Q_State) -> Q_State {
	res := state
	res.mp_spent += 173
	res.player.mp -= 173
	res.player.poison_durr = 6
	return res
}

make_recharge_state :: proc(state: Q_State) -> Q_State {
	res := state
	res.mp_spent += 229
	res.player.mp -= 229
	res.player.recharge_durr = 5
	return res
}

maybe_add_state :: proc(q: ^Q, dist: ^map[State]int, state: Q_State) {
	curr, ok := dist[state.state]
	if ok && curr <= state.mp_spent do return
	dist[state.state] = state.mp_spent
	pq.push(q, state)
}

Next_Turn :: enum {
	Player,
	Boss,
}
Player :: struct {
	hp, mp, shield_durr, poison_durr, recharge_durr: int,
}
Boss :: struct {
	hp, damage: int,
}
State :: struct {
	next_turn: Next_Turn,
	player:    Player,
	boss:      Boss,
}
Q_State :: struct {
	using state: State,
	mp_spent:    int,
}
Q :: pq.Priority_Queue(Q_State)

make_queue :: proc() -> (q: Q) {
	pq.init(
		&q,
		proc(a, b: Q_State) -> bool {return a.mp_spent < b.mp_spent},
		pq.default_swap_proc(Q_State),
	)
	return
}

make_initial_state :: proc(input: string, hp, mp: int) -> State {
	return {.Player, {hp, mp, 0, 0, 0}, parse_boss(input)}
}

parse_boss :: proc(input: string) -> (res: Boss) {
	it := input
	res.hp = parse_next_line(&it)
	res.damage = parse_next_line(&it)
	return
}

parse_next_line :: proc(iter: ^string) -> int {
	line := strings.split_lines_iterator(iter) or_else panic("failed to parse boss")
	_, _ = strings.split_iterator(&line, ": ")
	str := strings.split_iterator(&line, ": ") or_else panic("failed to parse boss line")
	return strconv.parse_int(str) or_else panic("failed to parse boss int")
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect_value(t, part_1("hp: 13\ndmg: 8", 10, 250), 226)
	testing.expect_value(t, part_1("hp: 14\ndmg: 8", 10, 250), 641)
}
