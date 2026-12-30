package day19

import "core:fmt"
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
	reactions, start_molecule := parse_input(input)
	defer delete(reactions)
	defer delete(start_molecule)

	iter := make_reacted_molecule_iter(start_molecule, reactions)
	defer destroy_reacted_molecule_iter(iter)

	seen := make(map[string]struct{})
	defer {
		for k in seen do delete(k)
		delete(seen)
	}

	for molecule in next_molecule(&iter) {
		str := stringify_molecule(molecule)
		if str not_in seen do seen[str] = {}
		else do delete(str)
	}

	return len(seen)
}

part_2 :: proc(input: string) -> int {
	it := input
	for line in strings.split_lines_iterator(&it) {
		if line == "" do break
	}
	target := it

	count := -1
	for i in 0 ..< len(target) {
		char := target[i]
		if !('A' <= char && char <= 'Z') do continue
		count += 1
		if char == 'A' && target[i + 1] == 'r' do count -= 1
		if char == 'R' && target[i + 1] == 'n' do count -= 1
		if char == 'Y' do count -= 2
	}
	return count
}

stringify_molecule :: proc(molecule: []Reacted_Atom) -> string {
	builder := strings.builder_make()

	for atom in molecule {
		switch a in atom {
		case Atom:
			strings.write_string(&builder, a)
		case Reaction_Molecule:
			for str in a do strings.write_string(&builder, str)
		}
	}

	return strings.to_string(builder)
}

next_molecule :: proc(iter: ^Reacted_Molecule_Iter) -> (res: []Reacted_Atom, ok: bool) {
	if iter.atom_index >= len(iter.molecule) do return {}, false
	res = iter.molecule[:]
	ok = true

	if iter.atom_index == -1 {
		iter.atom_index = 0
		iter.product_index = -1
	}

	atom := iter.initial_molecule[iter.atom_index]
	products := iter.reactions[atom]

	iter.product_index += 1
	for (atom not_in iter.reactions || iter.product_index >= len(products)) {
		iter.product_index = 0
		iter.molecule[iter.atom_index] = atom
		iter.atom_index += 1
		if iter.atom_index >= len(iter.molecule) do return {}, false

		atom = iter.initial_molecule[iter.atom_index]
		products = iter.reactions[atom]
	}

	_, products_ptr, _ := map_entry(&iter.reactions, atom) or_else panic("failed to find entry")

	iter.molecule[iter.atom_index] = products_ptr[iter.product_index]

	return
}

make_reacted_molecule_iter :: proc(
	molecule: Molecule,
	reactions: Reactions,
) -> (
	iter: Reacted_Molecule_Iter,
) {
	iter.atom_index = -1
	iter.reactions = reactions
	iter.initial_molecule = molecule[:]
	reserve(&iter.molecule, len(molecule))
	for atom in molecule do append(&iter.molecule, atom)
	return
}

destroy_reacted_molecule_iter :: proc(iter: Reacted_Molecule_Iter) {
	delete(iter.molecule)
}

Reacted_Atom :: union {
	Atom,
	Reaction_Molecule,
}
Reacted_Molecule :: [dynamic]Reacted_Atom
Reacted_Molecule_Iter :: struct {
	atom_index, product_index: int,
	initial_molecule:          []Atom,
	molecule:                  Reacted_Molecule,
	reactions:                 Reactions,
}

Atom :: string
Molecule :: [dynamic]Atom
Reaction_Molecule :: [dynamic; 16]Atom
Reaction_Molecules :: [dynamic; 16]Reaction_Molecule
Reactions :: map[Atom]Reaction_Molecules

parse_input :: proc(input: string) -> (reactions: Reactions, start_molecule: Molecule) {
	it := input

	for line in strings.split_lines_iterator(&it) {
		if line == "" do break
		from, to := parse_reaction(line)
		molecule: Reaction_Molecule
		for atom in molecule_iter(&to) {
			append(&molecule, atom)
		}
		_, molecules, _ := map_entry(&reactions, from) or_else panic("failed to get molecules")
		append(molecules, molecule)
	}

	start_str := strings.split_lines_iterator(&it) or_else panic("failed to get start molecule")
	start_molecule = make(Molecule)
	for atom in molecule_iter(&start_str) {
		append(&start_molecule, atom)
	}

	return
}

parse_reaction :: proc(line: string) -> (from, to: string) {
	it := line
	from = strings.fields_iterator(&it) or_else panic("failed to parse reaction")
	_, _ = strings.fields_iterator(&it)
	to = strings.fields_iterator(&it) or_else panic("failed to parse reaction")
	return
}

molecule_iter :: proc(str: ^string) -> (res: Atom, ok := true) {
	n := len(str)
	if n == 0 do return str^, false

	if n == 1 {
		res = str^
		str^ = str[1:]
		return
	}

	next := str[1]
	if 'A' <= next && next <= 'Z' {
		res = str[:1]
		str^ = str[1:]
	} else {
		res = str[:2]
		str^ = str[2:]
	}

	return
}

@(test)
part_1_test :: proc(t: ^testing.T) {
	TEST_INPUT :: ```
		H => HO
		H => OH
		O => HH

		HOH
		```

	testing.expect_value(t, part_1(TEST_INPUT), 4)
}
