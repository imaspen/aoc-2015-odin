package day21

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

part_1 :: proc(input: string) -> int {
	loadouts := generate_loadouts()
	defer pq.destroy(&loadouts)

	boss := parse_boss(input)

	for loadout in pq.pop_safe(&loadouts) {
		if wins_fight({100, loadout}, boss) {
			return loadout.cost
		}
	}

	panic("failed to find a winning loadout")
}

part_2 :: proc(input: string) -> int {
	loadouts := generate_loadouts(reverse = true)
	defer pq.destroy(&loadouts)

	boss := parse_boss(input)

	for loadout in pq.pop_safe(&loadouts) {
		if !wins_fight({100, loadout}, boss) {
			return loadout.cost
		}
	}

	panic("failed to find a losing loadout")
}

wins_fight :: proc(player, boss: Combatant) -> bool {
	return ttk(player, boss) <= ttk(boss, player)
}

ttk :: proc(attacker, defender: Combatant) -> (res: int) {
	damage := max(1, attacker.damage - defender.defence)
	res = defender.hp / damage
	if damage * res < defender.hp do res += 1
	return
}

Q :: pq.Priority_Queue(Equipment)

generate_loadouts :: proc(reverse := false) -> (q: Q) {
	pq.init(&q, reverse ? costs_more : costs_less, pq.default_swap_proc(Equipment))

	for weapon in WEAPONS {
		for armor in ARMOR {
			base := combine_equipment(weapon, armor)
			// no ring case
			pq.push(&q, base)
			for ring_1, i in rings[:len(rings) - 1] {
				r1 := combine_equipment(base, ring_1)
				for ring_2 in rings[i + 1:] {
					r2 := combine_equipment(r1, ring_2)
					pq.push(&q, combine_equipment(r1, ring_2))
				}
			}
		}
	}

	return
}

costs_more :: proc(a, b: Equipment) -> bool {return a.cost > b.cost}
costs_less :: proc(a, b: Equipment) -> bool {return a.cost < b.cost}

Combatant :: struct {
	hp:              int,
	using equipment: Equipment,
}

parse_boss :: proc(input: string) -> (res: Combatant) {
	it := input
	res.hp = parse_next_line(&it)
	res.damage = parse_next_line(&it)
	res.defence = parse_next_line(&it)
	return
}

parse_next_line :: proc(iter: ^string) -> int {
	line := strings.split_lines_iterator(iter) or_else panic("failed to parse boss")
	_, _ = strings.split_iterator(&line, ": ")
	str := strings.split_iterator(&line, ": ") or_else panic("failed to parse boss line")
	return strconv.parse_int(str) or_else panic("failed to parse boss int")
}

Equipment :: struct {
	cost, damage, defence: int,
}

NONE_EQUIPMENT :: Equipment{0, 0, 0}
WEAPONS := [?]Equipment{{8, 4, 0}, {10, 5, 0}, {25, 6, 0}, {40, 7, 0}, {74, 8, 0}}
ARMOR := [?]Equipment{NONE_EQUIPMENT, {13, 0, 1}, {31, 0, 2}, {53, 0, 3}, {75, 0, 4}, {102, 0, 5}}
rings := [?]Equipment {
	NONE_EQUIPMENT,
	{25, 1, 0},
	{50, 2, 0},
	{100, 3, 0},
	{20, 0, 1},
	{40, 0, 2},
	{80, 0, 3},
}

combine_equipment :: proc(loadout: ..Equipment) -> (res: Equipment) {
	for e in loadout {
		res.cost += e.cost
		res.damage += e.damage
		res.defence += e.defence
	}
	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	testing.expect(t, wins_fight({8, {0, 5, 5}}, {12, {0, 7, 2}}))
}
