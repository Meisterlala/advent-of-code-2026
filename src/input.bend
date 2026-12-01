import Base

def opened(result: Result<&1, &1, U32 & String, File>) -> IO(Bool):
  match result:
    case Fail{_}:
      IO.pure(Bool, False{})
    case Done{file}:
      do IO<Bool>:
        File.close(file)
        return True{}

def exists(path: String) -> IO(Bool):
  do IO<Bool>:
    result : Result<&1, &1, U32 & String, File> <- File.open(path, "r")
    opened(result)

def session_line(found: Bool, line: String, fallback: String) -> String:
  match found:
    case True{}:
      String.trim(String.drop(line, 12n))
    case False{}:
      fallback

def dotenv(lines: List<&2, String>) -> String:
  match lines:
    case Nil{}:
      ""
    case Con{+line, rest}:
      session_line(String.starts_with(line, "AOC_SESSION="), line, dotenv(rest))

def close_dotenv(pair: File & Result<&1, &1, U32 & String, String>) -> IO(String):
  match pair:
    case (handle, text):
      do IO<String>:
        File.close(handle)
        contents : String <- IO.try(String, IO.pure(Result<&1, &1, U32 & String, String>, text))
        return dotenv(String.lines(contents))

def read_dotenv(result: Result<&1, &1, U32 & String, File>) -> IO(String):
  match result:
    case Fail{_}:
      IO.pure(String, "")
    case Done{file}:
      do IO<String>:
        pair : File & Result<&1, &1, U32 & String, String> <- File.read(file, 16384)
        close_dotenv(pair)

def from_env(result: Result<&1, &1, U32 & String, String>) -> IO(String):
  match result:
    case Done{value}:
      IO.pure(String, value)
    case Fail{_}:
      do IO<String>:
        file : Result<&1, &1, U32 & String, File> <- File.open(".env", "r")
        read_dotenv(file)

def session() -> IO(String):
  do IO<String>:
    env : Result<&1, &1, U32 & String, String> <- IO.get_env("AOC_SESSION")
    from_env(env)

def valid_cookie(chars: List<&2, Char>) -> Bool:
  match chars:
    case Nil{}:
      True{}
    case Con{+c, rest}:
      (Char.is_alpha(c) || Char.is_digit(c) || Char.is_eq(c, '-') || Char.is_eq(c, '_') || Char.is_eq(c, '.') || Char.is_eq(c, '~') || Char.is_eq(c, '%')) && valid_cookie(rest)

def close_saved(pair: File & Result<&1, &1, U32 & String, Unit>) -> IO(Unit):
  match pair:
    case (handle, written):
      do IO<Unit>:
        File.close(handle)
        IO.try(Unit, IO.pure(Result<&1, &1, U32 & String, Unit>, written))
        IO.sleep(1000)

def save(ok: Bool, +path: String, body: String, err: String) -> IO(Unit):
  match ok:
    case False{}:
      IO.die(Unit, 1, "Could not download " ++ path ++ ": " ++ err)
    case True{}:
      do IO<Unit>:
        file : File <- IO.try(File, File.open(path, "w"))
        pair : File & Result<&1, &1, U32 & String, Unit> <- File.write(file, body)
        close_saved(pair)

def downloaded(result: U32 & (String & String), path: String) -> IO(Unit):
  match result:
    case (code, (+body, err)):
      save(U32.is_zero(code) && Bool.not(String.is_empty(body)), path, body, err)

def download(valid: Bool, day: U32, path: String, cookie: String) -> IO(Unit):
  match valid:
    case False{}:
      IO.die(Unit, 1, "AOC_SESSION must contain the raw session cookie value.")
    case True{}:
      do IO<Unit>:
        url : String = "https://adventofcode.com/2026/day/" ++ U32.show(day) ++ "/input"
        args : List<String> = ["-q", "--config", "-", "--fail", "--silent", "--show-error", "--location", "--max-redirs", "0", "--max-time", "30", "--user-agent", "github.com/Meisterlala/advent-of-code-2026 (contact: github.com/Meisterlala)", url]
        result : U32 & (String & String) <- IO.try(U32 & (String & String), Process.run("curl", args, "cookie = \"session=" ++ cookie ++ "\"\n", 4194304, 35000))
        downloaded(result, path)

def ensure_missing(skip: Bool, day: U32, path: String, +cookie: String) -> IO(Unit):
  match skip:
    case True{}:
      IO.pure(Unit, Unit{})
    case False{}:
      download(valid_cookie(String.to_list(cookie)), day, path, cookie)

def ensure_day(day: Maybe<&2, U32>, +digits: String, +cookie: String) -> IO(Unit):
  match day:
    case None{}:
      IO.pure(Unit, Unit{})
    case Some{number}:
      do IO<Unit>:
        cached : Bool <- exists("inputs/day" ++ digits)
        ensure_missing(cached || String.is_empty(cookie), number, "inputs/day" ++ digits, cookie)

def ensure(+digits: String, cookie: String) -> IO(Unit):
  ensure_day(U32.read(digits), digits, cookie)
