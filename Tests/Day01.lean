import Aoc.Day01

namespace Tests.Day01

open Aoc.Day01

private def sample :=
  "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n"

#guard (solve sample).toOption == some (186276, 193050)

end Tests.Day01
