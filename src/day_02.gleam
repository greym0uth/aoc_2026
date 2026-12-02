import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/result
import gleam/string
import simplifile as file

const example1 =
  "
roygbv
"

const example2 =
  "
vbgyor
"

const example3 =
  "
vvvvvv
"

const example4 =
  "
  vrvbvg
"

const example5 =
  "
  groovyyoyo
"

const example6 =
  "
  roygbvroygbvroygbv
"

pub fn main() {
  let assert 11 = part1(example1)
  let assert 30 = part1(example2)
  let assert 35 = part1(example3)
  let assert Ok(input) = file.read("src/day_02.input")
  part1(input) |> int.to_string |> io.println

  let assert 33 = part2(example4)
  let assert 55 = part2(example5)
  let assert 103 = part2(example6)
  part2(input) |> int.to_string |> io.println
}

const red = 0

const orange = 1

const yellow = 2

const green = 3

const blue = 4

const violet = 5

const waypoint_count = 6

fn parse_input(input: String) -> List(Int) {
  let lines =
    input
    |> string.trim
    |> string.lowercase
    |> string.split("")
    |> list.map(fn(char) {
      case char {
        "r" -> red
        "o" -> orange
        "y" -> yellow
        "g" -> green
        "b" -> blue
        "v" -> violet
        _ -> panic as "Invalid waypoint"
      }
    })

  lines
}

fn distance(from: Int, to: Int) {
  case int.compare(from, to) {
    order.Lt -> to - from
    _ -> to - from + waypoint_count
  }
}

fn part1(input: String) -> Int {
  let lines = parse_input(input)
  let starting_position = 0
  let distance =
    lines
    |> list.fold(starting_position, fn(current_position, next_waypoint) {
      let current_waypoint = current_position % waypoint_count
      current_position + distance(current_waypoint, next_waypoint)
    })
  distance
}

fn part2(input: String) -> Int {
  let lines =
    parse_input(input)
    |> list.sort(int.compare)

  let starting_position = 0
  let distance =
    lines
    |> list.fold(#(starting_position, lines), fn(pair, _) {
      let #(current_position, available_waypoints) = pair
      let current_waypoint = current_position % waypoint_count
      let assert [furthest, ..rest] =
        available_waypoints
        |> list.sort(fn(a, b) {
          let distance_to_a = distance(current_waypoint, a)
          let distance_to_b = distance(current_waypoint, b)

          int.compare(distance_to_b, distance_to_a)
        })
      #(current_position + distance(current_waypoint, furthest), rest)
    })
  distance.0
}
