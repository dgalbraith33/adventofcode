import "../inputs/day1.txt" as inputs : Str

run : [One, Two], Str -> U64
run = |part, input| {
	values = input.trim().split_on("\n").map(|l| U64.from_str(l) ?? crash "Invalid line '${l}'")
	final_map = values.fold(
		Dict.empty(),
		|map, value| {
			map.update(
				value,
				|entry|
					match entry {
						Ok(v) => Ok(v + 1)
						Err(Missing) => Ok(1)
					},
			)
		},
	)
	sorted = match part {
		One => final_map.to_list().sort_by_reversed(|(_num, count)| count)
		Two => final_map.to_list().sort_by(|(_num, count)| count)
	}

	sorted.take_first(3).fold(1, |acc, item| acc * item.0)
}

example =
	"57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76"

expect {
	got = run(One, example)
	dbg got
	got == 186276
}
expect {
	got = run(Two, example)
	dbg got
	got == 193050
}

main! = |_args| {
	part1 = run(One, inputs)
	echo!("Part1: ${part1.to_str()}\n")

	part2 = run(Two, inputs)
	echo!("Part2: ${part2.to_str()}\n")
	Ok({})
}
