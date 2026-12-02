namespace Aoc.Input

open System (FilePath)

def dayDigits (day : Nat) : String :=
  if day < 10 then s!"0{day}" else toString day

def path (day : Nat) : FilePath :=
  "inputs" / s!"day{dayDigits day}"

private def dotenvSession (text : String) : Option String :=
  (text.splitOn "\n").findSome? fun line =>
    if line.startsWith "AOC_SESSION=" then
      some <| (line.drop "AOC_SESSION=".length).trimAscii.toString
    else none

private def session : IO (Option String) := do
  if let some value← IO.getEnv "AOC_SESSION" then
    return some value
  try
    return dotenvSession (← IO.FS.readFile ".env")
  catch
  | .noFileOrDirectory .. =>
    return none
  | e =>
    throw e

private def validCookie (cookie : String) : Bool :=
  cookie.toList.all fun c =>
    ('a' ≤ c && c ≤ 'z') || ('A' ≤ c && c ≤ 'Z') || c.isDigit || "-_.~%".contains c

private def download (day : Nat) (cookie : String) : IO String := do
  unless validCookie cookie do
    throw <| IO.userError "AOC_SESSION must contain the raw session cookie value."
  -- Pass the credential over stdin, not on the command line. Ignore ~/.curlrc and redirects.
  let result ←
    IO.Process.output
        { cmd := "curl"
          env := #[("AOC_SESSION", none)]
          args :=
            #["-q", "--config", "-", "--fail", "--silent", "--show-error", "--location",
              "--max-redirs", "0", "--max-time", "30", "--proto", "=https", "--user-agent",
              "github.com/Meisterlala/advent-of-code-2026 (contact: github.com/Meisterlala)",
              s!"https://adventofcode.com/2026/day/{day}/input"] }
        (some s!"cookie = \"session={cookie}\"\n")
  if result.exitCode != 0 then
    throw <| IO.userError s!"Could not download {path day} (curl exit code {result.exitCode})."
  if result.stdout.trimAscii.isEmpty then
    throw <| IO.userError s!"Could not download {path day}: empty response."
  return result.stdout

/-- Read the local input, or download and cache it if it is missing. -/
def read (day : Nat) : IO String := do
  let file := path day
  try
    return ← IO.FS.readFile file
  catch
  | .noFileOrDirectory .. => pure ()
  | e => throw e
  let missing := s!"Missing {file}."
  let some cookie ←
    session | throw <| IO.userError s!"{missing} Save the input there or set AOC_SESSION."
  if cookie.isEmpty then
    throw <| IO.userError s!"{missing} AOC_SESSION is empty."
  let text ← download day cookie
  IO.FS.createDirAll "inputs"
  IO.FS.writeFile file text
  return text

/-- Run a pure solver, reporting any failure with its day number. -/
def solveText (day : Nat) (solve : String → Except String α) (text : String) : IO α :=
  match solve text with
  | .ok answer => pure answer
  | .error msg => throw <| IO.userError s!"Day {dayDigits day}: {msg}"

/-- Read and solve a day's input. -/
def run (day : Nat) (solve : String → Except String α) : IO α := do
  let text ← try
    read day
  catch e =>
    throw <| IO.userError s!"Day {dayDigits day}: {e}"
  solveText day solve text

end Aoc.Input
