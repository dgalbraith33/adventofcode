import "../inputs/day2.txt" as inputs : Str

waypoints : List(U8)
waypoints = "roygbv".to_utf8()

indexof : U8 -> U64
indexof = |instr| {
	waypoints.find_first_index(|c| c == instr) ?? crash "Instruction ${Str.inspect(Str.from_utf8([instr]))} not found"
}

run1 : Str -> U64
run1 = |program| {
	program.iter_utf8().fold(
		(0, 0),
		|(cnt, loc), next_instr| {
			next = indexof(next_instr)

			dist = (next.to_i64_wrap() - loc.to_i64_wrap())
			to_add = if dist.is_lte(0) {
				dist + waypoints.len().to_i64_wrap()
			} else {
				dist
			}
			(cnt + to_add.to_u64_wrap(), next)
		},
	).0
}

run1_redux : Str -> U64
run1_redux = |program| {
	program.iter_utf8().map(indexof).fold(
		(0, 0),
		|(cnt, loc), next| {
			dist = if next > loc {
				next - loc
			} else {
				(next + 6) - loc
			}
			(cnt + dist, next)
		},
	).0
}

expect {
	got = run1_redux("obbvb")
	dbg got
	got == 16
}

expect {
	got = run1_redux("roygbv")
	dbg got
	got == 11
}
expect {
	got = run1_redux("vbgyor")
	dbg got
	got == 30
}

run2 : Str -> U64
run2 = |program| {
	counts = program.iter_utf8().fold(
		Dict.empty(),
		|dict, next| {
			dict.update(
				next,
				|entry|
					match entry {
						Ok(v) => Ok(v + 1)
						Err(Missing) => Ok(1)
					},
			)
		},
	)

	total = program.count_utf8_bytes()

	first_non_zero = "oygbvr".to_utf8().iter().with_index().fold(
		Err(NotFound),
		|first, (ind, char)| {
			match first {
				Ok(i) => Ok(i)
				Err(NotFound) => match counts.get(char) {
					Ok(0) => Err(NotFound)
					Err(_) => Err(NotFound)
					Ok(_) => Ok(ind)
				}
			}
		},
	) ?? crash "all zeroes"

	(total * waypoints.len()) - (waypoints.len() - 1) + first_non_zero
}

expect {
	got = run2("vrvbvg")
	dbg got
	got == 33
}

expect {
	got = run2("groovyyoyo")
	dbg got
	got == 55
}

expect {
	got = run2("roygbvroygbvroygbv")
	dbg got
	got == 103
}

main! = |_args| {
	part1 = run1_redux(inputs.trim())
	echo!("Part1: ${part1.to_str()}\n")

	part2 = run2(inputs.trim())
	echo!("Part2: ${part2.to_str()}\n")

	Ok({})
}
