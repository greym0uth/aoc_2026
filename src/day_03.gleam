import gleam/dict
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile as file

const example_one_1 =
  "
#...#
.....
.....
.....
#...#
"

const example_one_2 =
  "
.#..#
.....
.....
.#..#
.....
"

const example_one_3 =
  "
.....
.....
.##..
.##..
.....
"

const example_one_4 =
  "
#.###
.##.#
##.##
.#.#.
.##.#
"

const example_two_1 =
  "
#..#
.##.
.##.
#..#
"

const example_two_2 =
  "
#...#
.....
..#.#
.....
#.#.#
"

const example_two_3 =
  "
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
"

const example_two_4 =
  "
.##..
.##.#
.....
#.##.
..##.
"

const example_five_1 =
  "
#.#.#
.....
#.#.#
.....
#.#.#
"

const example_thirty_1 =
  "
#####
#####
#####
#####
#####
"

const example_one_1_part_2 =
  "
#...#
.....
.....
.....
#...#
"

const example_one_2_part_2 =
  "
.#...
....#
.....
#....
...#.
"

const example_one_3_part_2 =
  "
..#..
.....
#...#
.....
..#..
"

const example_one_4_part_2 =
  "
....#..
.......
#......
.......
......#
.......
..#....
"

const example_six_1_part_2 =
  "
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
"

const example_six_2_part_2 =
  "
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
"

const example_five_1_part_2 =
  "
#.###
.##.#
##.##
.#.#.
.##.#
"

const example_filled_part_2 =
  "
#######
#######
#######
#######
#######
#######
#######
"

pub fn main() {
  let assert 1 = part1(example_one_1)
  let assert 1 = part1(example_one_2)
  let assert 1 = part1(example_one_3)
  let assert 1 = part1(example_one_4)
  let assert 2 = part1(example_two_1)
  let assert 2 = part1(example_two_2)
  let assert 2 = part1(example_two_3)
  let assert 2 = part1(example_two_4)
  let assert 5 = part1(example_five_1)
  let assert 30 = part1(example_thirty_1)
  let assert Ok(input) = file.read("src/day_03.input")
  part1(input) |> int.to_string |> io.println

  let assert 1 = part2(example_one_1_part_2)
  let assert 1 = part2(example_one_2_part_2)
  let assert 1 = part2(example_one_3_part_2)
  let assert 1 = part2(example_one_4_part_2)
  let assert 6 = part2(example_six_1_part_2)
  let assert 6 = part2(example_six_2_part_2)
  let assert 5 = part2(example_five_1_part_2)
  let assert 196 = part2(example_filled_part_2)
  part2(input) |> int.to_string |> io.println
}

type Map {
  Map(contents: dict.Dict(Int, String), size: Int)
}

type Position {
  Position(x: Int, y: Int)
}

fn to_index(position: Position, map_size: Int) -> Int {
  case position {
    Position(x, y) if x >= map_size || x < 0 || y >= map_size || y < 0 -> -1
    position -> position.y * map_size + position.x
  }
}

fn to_position(index: Int, map_size) -> Position {
  let y = index / map_size
  let x = index % map_size

  Position(x, y)
}

fn contains_square(map: Map, starting_at: Position, size: Int) -> Bool {
  let scan_indices = [
    Position(starting_at.x + 0, starting_at.y + 0),
    Position(starting_at.x + size, starting_at.y + 0),
    Position(starting_at.x + size, starting_at.y + size),
    Position(starting_at.x + 0, starting_at.y + size),
  ]

  let scan_indices =
    scan_indices
    |> list.map(fn(position) { to_index(position, map.size) })

  scan_indices
  |> list.all(fn(scan_index) {
    dict.get(map.contents, scan_index)
    |> result.map(fn(item) {
      case item {
        "#" -> True
        _ -> False
      }
    })
    |> result.unwrap(False)
  })
}

fn parse_input(input: String) -> Map {
  let rows =
    input
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) { string.split(line, "") })

  let map_size = list.length(rows)
  let map_contents =
    rows
    |> list.flatten
    |> list.index_map(fn(item, index) { #(index, item) })
    |> dict.from_list
  Map(contents: map_contents, size: map_size)
}

fn part1(input: String) -> Int {
  let map = parse_input(input)
  let square_count =
    map.contents
    |> dict.keys()
    |> list.fold(0, fn(count, index) {
      let position = to_position(index, map.size)

      let lower_scan_bound = 1
      // Squares must span at least two cells
      let upper_scan_bound = map.size - position.x
      let scan_distances =
        int.range(lower_scan_bound, upper_scan_bound, [], list.prepend)
      // |> list.reverse // this shouldn't be needed since we dont care about order to count squares

      let square_count =
        scan_distances
        |> list.count(fn(distance) { contains_square(map, position, distance) })

      count + square_count
    })

  square_count
}

fn square_count(map: Map, starting_at: Position, size: Int) -> Int {
  // Change this shift to determine shift needed for rotated square, this is not correct
  let vertical =
    int.range(0, size + 1, [], list.prepend)
    |> list.reverse
    |> list.map(fn(y) { Position(size, y) })
  let horizontal =
    int.range(1, size, [], list.prepend)
    |> list.reverse
    |> list.map(fn(x) { Position(size - x, size) })

  let scan_positions =
    list.append(vertical, horizontal)
    |> list.map(fn(position) {
      let top_left = Position(0, 0)
      let top_right = position
      let bottom_left = Position(-position.y, position.x)
      let bottom_right =
        Position(top_right.x + bottom_left.x, top_right.y + bottom_left.y)

      [top_left, top_right, bottom_left, bottom_right]
      |> list.map(fn(offset) {
        Position(starting_at.x + offset.x, starting_at.y + offset.y)
      })
    })

  let scan_indices =
    scan_positions
    |> list.map(fn(squares) {
      list.map(squares, fn(position) { to_index(position, map.size) })
    })

  // case starting_at {
  //   Position(x, y) if x == 4 && y == 0 && map.size == 7 -> {
  //     echo "starting_at"
  //     echo starting_at
  //     echo "size"
  //     echo size
  //     echo "Positions:"
  //     echo scan_positions
  //     echo "Indices:"
  //     echo scan_indices
  //     echo "Trees:"
  //     let trees =
  //       map.contents
  //       |> dict.to_list()
  //       |> list.filter(fn(pair) {
  //         let #(_, value) = pair
  //         value == "#"
  //       })
  //       |> list.map(fn(pair) { #(pair.0, to_position(pair.0, map.size)) })
  //     echo trees
  //     Nil
  //   }
  //   _ -> Nil
  // }

  scan_indices
  |> list.count(fn(rotated_square) {
    list.all(rotated_square, fn(scan_index) {
      dict.get(map.contents, scan_index)
      |> result.map(fn(item) {
        case item {
          "#" -> True
          _ -> False
        }
      })
      |> result.unwrap(False)
    })
  })
}

fn part2(input: String) -> Int {
  let map = parse_input(input)

  let square_count =
    map.contents
    |> dict.keys()
    |> list.fold(0, fn(count, index) {
      let position = to_position(index, map.size)

      let lower_scan_bound = 1
      // Squares must span at least two cells
      let upper_scan_bound =
        float.round(result.unwrap(
          float.square_root(float.add(
            result.unwrap(
              int.power(int.subtract(map.size, position.x), 2.0),
              0.0,
            ),
            result.unwrap(
              int.power(int.subtract(map.size, position.y), 2.0),
              0.0,
            ),
          )),
          0.0,
        ))
      let scan_distances =
        int.range(lower_scan_bound, upper_scan_bound, [], list.prepend)
      // |> list.reverse // this shouldn't be needed since we dont care about order to count squares

      let square_count =
        scan_distances
        |> list.map(fn(distance) { square_count(map, position, distance) })
        |> int.sum

      count + square_count
    })

  square_count
}
