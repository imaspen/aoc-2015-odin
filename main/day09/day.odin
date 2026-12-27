package day09

import pq "core:container/priority_queue"
import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:text/regex"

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

part_1 :: proc(input: string) -> uint {
	routes, locations, loc_mask := parse_input(input)
	defer delete(routes)

	min_dist := MAX_UINT
	for location in locations {
		dist := dijkstra(routes, locations, loc_mask, location)
		min_dist = min(min_dist, dist)
	}
	return min_dist
}

part_2 :: proc(input: string) -> uint {
	routes, locations, loc_mask := parse_input(input)
	defer delete(routes)

	max_dist := uint(0)
	for location in locations {
		dist := dijkstra(routes, locations, loc_mask, location, invert = true)
		max_dist = max(max_dist, dist)
	}
	return max_dist
}

MAX_UINT :: ~uint(0)

dijkstra :: proc(
	routes: Routes,
	locations: Locations,
	loc_mask: Visited,
	start: Location,
	invert: bool = false,
) -> uint {
	default_dist := invert ? 0 : MAX_UINT

	q := create_pq(invert)
	defer pq.destroy(&q)

	dist := make(map[State]uint)
	defer delete(dist)

	start_index := 0
	for location, i in locations {
		if location == start {
			start_index = i
			break
		}
	}

	start_state := State{start, {start_index}}
	pq.push(&q, {start_state, 0})
	dist[start_state] = 0

	for u in pq.pop_safe(&q) {
		if invert {
			if dist[u.state] > u.dist do continue
		} else {
			if dist[u.state] < u.dist do continue
		}

		if u.visited >= loc_mask do return u.dist

		for v, i in locations {
			if i in u.visited do continue

			new_state := State{v, u.visited + {i}}
			new_dist := u.dist + routes[{u.loc, v}]

			curr_best := dist[new_state] or_else default_dist
			if invert && new_dist > curr_best || !invert && new_dist < curr_best {
				dist[new_state] = new_dist
				pq.push(&q, {new_state, new_dist})
			}
		}
	}

	panic("no route found")
}

create_pq :: proc(invert: bool = false) -> (q: pq.Priority_Queue(Queue_Entry)) {
	pq.init(pq = &q, less = less(invert), swap = pq.default_swap_proc(Queue_Entry))
	return
}

less :: proc(invert: bool) -> proc(a, b: Queue_Entry) -> bool {
	if invert {
		return proc(a, b: Queue_Entry) -> bool {return a.dist > b.dist}
	}

	return proc(a, b: Queue_Entry) -> bool {return a.dist < b.dist}
}

State :: struct {
	loc:     Location,
	visited: Visited,
}

Queue_Entry :: struct {
	using state: State,
	dist:        uint,
}

Location :: string
Route :: [2]Location
Routes :: map[Route]uint
Locations :: [dynamic; 8]Location
Locations_Set :: map[Location]struct{}
Visited :: bit_set[0 ..< 8]

Parser :: struct {
	#subtype pattern: regex.Regular_Expression,
	capture:          regex.Capture,
	routes:           Routes,
	locations:        Locations_Set,
}

parse_input :: proc(input: string) -> (routes: Routes, locations: Locations, loc_mask: Visited) {
	p := create_parser()
	defer destroy_parser(&p)

	it := input
	for line in strings.split_lines_iterator(&it) {
		parse_line(&p, line)
	}

	locations, loc_mask = finalize_locations(p)
	routes = p.routes
	p.routes = nil

	return
}

finalize_locations :: proc(p: Parser) -> (locations: Locations, loc_mask: Visited) {
	i := 0
	for loc in p.locations {
		append(&locations, loc)
		loc_mask += {i}
		i += 1
	}
	return
}

parse_line :: proc(p: ^Parser, line: string) {
	num, ok := regex.match(p, line, &p.capture)
	if !ok || num != 4 do panic("failed to parse line")

	p.locations[p.capture.groups[1]] = {}
	p.locations[p.capture.groups[2]] = {}
	dist := strconv.parse_uint(p.capture.groups[3]) or_else panic("failed to parse distance")
	p.routes[{p.capture.groups[1], p.capture.groups[2]}] = dist
	p.routes[{p.capture.groups[2], p.capture.groups[1]}] = dist
}

create_parser :: proc() -> Parser {
	return Parser {
		pattern = regex.create(`(\w+) to (\w+) = (\d+)`) or_else panic("failed to create pattern"),
		capture = regex.preallocate_capture(),
		routes = make(Routes),
		locations = make(Locations_Set),
	}
}

destroy_parser :: proc(p: ^Parser) {
	delete(p.locations)
	delete(p.routes)
	regex.destroy(p.capture)
	regex.destroy(p.pattern)
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		London to Dublin = 464
		London to Belfast = 518
		Dublin to Belfast = 141
		```


	testing.expect_value(t, part_1(TEST_INPUT), 605)
}

@(test)
part_2_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		London to Dublin = 464
		London to Belfast = 518
		Dublin to Belfast = 141
		```


	testing.expect_value(t, part_2(TEST_INPUT), 982)
}
