import Aoc.Day02

namespace Tests.Day02

open Aoc.Day02

#guard
  parse "roybgv" == [Color.red, Color.orange, Color.yellow, Color.blue, Color.green, Color.violet]

#guard
  parse "vbgyor" == [Color.violet, Color.blue, Color.green, Color.yellow, Color.orange, Color.red]

#guard distance Color.red Color.orange == 1

#guard distance Color.red Color.green == 3

#guard distance Color.violet Color.red == 1

#guard distance Color.blue Color.red == 2

#guard distances [] == []

#guard distances [Color.red] == []

-- The first red is the starting waypoint; the remaining colors are from "obbvb".
#guard
  distances [Color.red, Color.orange, Color.blue, Color.blue, Color.violet, Color.blue] ==
    [1, 3, 6, 1, 5]

#guard next_best_color Color.red [Color.orange, Color.blue, Color.blue, Color.violet, Color.blue] ==
  some Color.violet
#guard next_best_color Color.red [Color.orange, Color.red, Color.blue, Color.violet, Color.blue] ==
  some Color.red

-- Part 1 examples
#guard (solve "obbvb").1 == 16

#guard (solve "roygbv").1 == 11

#guard (solve "vbgyor").1 == 30

#guard (solve "vvvvvv").1 == 35

-- Part 2 examples
#guard (solve "rybryb").2 == 32 -- Rearranges to rrbbyy.

#guard (solve "vrvbvg").2 == 33 -- Rearranges to rvvvbg.

#guard (solve "groovyyoyo").2 == 55

#guard (solve "roygbvroygbvroygbv").2 == 103

end Tests.Day02
