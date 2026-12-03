import Aoc.Day03

namespace Tests.Day03

open Aoc.Day03

#guard !(Char.isTree 's')
#guard Char.isTree '#'
#guard parse "##..#" == #[#[true, true, false, false, true]]
#guard parse "##\n.#" == #[#[true, true], #[false, true]]

-- Check one candidate at a time.
#guard isAxisAlignedSquare (parse "##\n##") 0 0 1
#guard isAxisAlignedSquare (parse ".....\n.#.#.\n.....\n.#.#.") 1 1 2

-- All four corners are required; the interior is not.
#guard !(isAxisAlignedSquare (parse ".#\n##") 0 0 1)
#guard !(isAxisAlignedSquare (parse "#.\n##") 0 0 1)
#guard !(isAxisAlignedSquare (parse "##\n.#") 0 0 1)
#guard !(isAxisAlignedSquare (parse "##\n#.") 0 0 1)

-- A candidate must fit and have positive side length.
#guard !(isAxisAlignedSquare (parse "###\n###") 0 0 2)
#guard !(isAxisAlignedSquare (parse "##\n##\n##") 0 0 2)
#guard !(isAxisAlignedSquare (parse "#") 0 0 0)

-- Official Part 1 examples.
#guard (solve "#...#\n.....\n.....\n.....\n#...#").1 == 1
#guard (solve ".#..#\n.....\n.....\n.#..#\n.....").1 == 1
#guard (solve ".....\n.....\n.##..\n.##..\n.....").1 == 1
#guard (solve "#.###\n.##.#\n##.##\n.#.#.\n.##.#").1 == 1

#guard (solve "#..#\n.##.\n.##.\n#..#").1 == 2
#guard (solve "#...#\n.....\n..#.#\n.....\n#.#.#").1 == 2
#guard (solve "#...#..\n.......\n..#...#\n.......\n#...#..\n.......\n..#...#").1 == 2
#guard (solve ".##..\n.##.#\n.....\n#.##.\n..##.").1 == 2

#guard (solve "#.#.#\n.....\n#.#.#\n.....\n#.#.#").1 == 5
#guard (solve "#####\n#####\n#####\n#####\n#####").1 == 30

-- Official Part 2 examples.
#guard (solve "#...#\n.....\n.....\n.....\n#...#").2 == 1
#guard (solve ".#...\n....#\n.....\n#....\n...#.").2 == 1
#guard (solve "..#..\n.....\n#...#\n.....\n..#..").2 == 1
#guard (solve "....#..\n.......\n#......\n.......\n......#\n.......\n..#....").2 == 1

#guard (solve "#..#..#\n.......\n.......\n#..#..#\n.......\n.......\n#..#..#").2 == 6
#guard (solve "..#....\n....#..\n.#....#\n...#...\n#....#.\n..#....\n....#..").2 == 6

#guard (solve "#.###\n.##.#\n##.##\n.#.#.\n.##.#").2 == 5
#guard (solve "#######\n#######\n#######\n#######\n#######\n#######\n#######").2 == 196

end Tests.Day03
