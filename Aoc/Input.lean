namespace Aoc.Input

open System (FilePath)

def dayDigits (day : Nat) : String :=
  if day < 10 then s!"0{day}" else toString day

def path (day : Nat) : FilePath := "inputs" / s!"day{dayDigits day}"

private def dotenvSession (text : String) : Option String :=
  (text.splitOn "\n").findSome? fun line =>
    if line.startsWith "AOC_SESSION=" then
      some <| (line.drop "AOC_SESSION=".length).trimAscii.toString
    else
      none

private def session : IO (Option String) := do
  if let some value ← IO.getEnv "AOC_SESSION" then
    return some value
  try
    return dotenvSession (← IO.FS.readFile ".env")
  catch
    | .noFileOrDirectory .. => return none
    | e => throw e

private def validCookie (cookie : String) : Bool :=
  cookie.toList.all fun c =>
    ('a' ≤ c && c ≤ 'z') || ('A' ≤ c && c ≤ 'Z') || c.isDigit || "-_.~%".contains c

private def download (day : Nat) (cookie : String) : IO String := do
  unless validCookie cookie do
    throw <| IO.userError "AOC_SESSION must contain the raw session cookie value."
  -- Pass the credential over stdin, not on the command line. Ignore ~/.curlrc and redirects.
  let result ← IO.Process.output {
    cmd := "curl"
    env := #[("AOC_SESSION", none)]
    args := #["-q", "--config", "-", "--fail", "--silent", "--show-error", "--location",
      "--max-redirs", "0", "--max-time", "30", "--proto", "=https", "--user-agent",
      "github.com/Meisterlala/advent-of-code-2026 (contact: github.com/Meisterlala)",
      s!"https://adventofcode.com/2026/day/{day}/input"]
  } (some s!"cookie = \"session={cookie}\"\n")
  if result.exitCode != 0 then
    throw <| IO.userError s!"Could not download {path day} (curl exit code {result.exitCode})."
  if result.stdout.trimAscii.isEmpty then
    throw <| IO.userError s!"Could not download {path day}: empty response."
  return result.stdout

/-- Read cached input first. Benchmarks can opt out of credential lookup and downloads. -/
def read (day : Nat) (allowDownload := true) : IO String := do
  let file := path day
  try
    return ← IO.FS.readFile file
  catch
    | .noFileOrDirectory .. => pure ()
    | e => throw e
  let missing := s!"Missing {file}."
  unless allowDownload do
    throw <| IO.userError missing
  let some cookie ← session
    | throw <| IO.userError s!"{missing} Save the input there or set AOC_SESSION."
  if cookie.isEmpty then
    throw <| IO.userError s!"{missing} AOC_SESSION is empty."
  let text ← download day cookie
  IO.FS.createDirAll "inputs"
  IO.FS.writeFile file text
  return text

end Aoc.Input
