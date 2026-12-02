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

-- Example inputs
#guard solvePart1 "obbvb" == 16

#guard solvePart1 "roygbv" == 11

#guard solvePart1 "vbgyor" == 30

#guard solvePart1 "vvvvvv" == 35

end Tests.Day02
