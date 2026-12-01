import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import simplifile as file

const example =
  "
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
"

pub fn main() {
  let assert 186_276 = part1(example)
  let assert 193_050 = part2(example)
  let assert Ok(input) = file.read("src/day_01.input")
  part1(input) |> int.to_string |> io.println
  part2(input) |> int.to_string |> io.println
}

fn parse_input(input: String) -> List(Int) {
  let lines =
    input
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert Ok(id) = int.parse(line)
      id
    })

  lines
}

fn part1(input: String) -> Int {
  let ids = parse_input(input)
  let result =
    ids
    |> list.group(by: fn(id) { id })
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(list.length(b.1), list.length(a.1)) })
    |> list.map(fn(entry) { entry.0 })
    |> list.take(3)
    |> list.fold(1, int.multiply)

  result
}

fn part2(input: String) -> Int {
  let ids = parse_input(input)
  let result =
    ids
    |> list.group(by: fn(id) { id })
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(list.length(a.1), list.length(b.1)) })
    |> list.map(fn(entry) { entry.0 })
    |> list.take(3)
    |> list.fold(1, int.multiply)

  result
}
