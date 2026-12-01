import Base
import ./input.bend as Input

def exit_on_error(ok: Bool, code: U32) -> IO(Unit):
  match ok:
    case True{}:
      IO.pure(Unit, Unit{})
    case False{}:
      IO.exit(code)

def print_error(empty: Bool, text: String) -> IO(Unit):
  match empty:
    case True{}:
      IO.pure(Unit, Unit{})
    case False{}:
      IO.print_err(text)

def output(pair: String & String) -> IO(Unit):
  match pair:
    case (out, +err):
      do IO<Unit>:
        IO.write(out)
        print_error(String.is_empty(err), err)

def finished(result: U32 & (String & String)) -> IO(Unit):
  match result:
    case (+code, pair):
      do IO<Unit>:
        output(pair)
        exit_on_error(U32.is_zero(code), code)

def run_bend(args: List<String>) -> IO(Unit):
  do IO<Unit>:
    result : U32 & (String & String) <- IO.try(U32 & (String & String), Process.run("bend", args, "", 4194304, 600000))
    finished(result)

def format_day(single: Bool, day: U32) -> String:
  match single:
    case True{}:
      "0" ++ U32.show(day)
    case False{}:
      U32.show(day)

def run_day(found: Bool, path: String, digits: String, cookie: String) -> IO(Unit):
  match found:
    case False{}:
      IO.pure(Unit, Unit{})
    case True{}:
      do IO<Unit>:
        Input.ensure(digits, cookie)
        run_bend([path])

def run_number(+path: String, digits: String, cookie: String) -> IO(Unit):
  do IO<Unit>:
    found : Bool <- Input.exists(path)
    run_day(found, path, digits, cookie)

def run_padded(+digits: String, cookie: String) -> IO(Unit):
  run_number("src/day_" ++ digits ++ ".bend", digits, cookie)

def run_days(left: Nat, +day: U32, +cookie: String) -> IO(Unit):
  match left:
    case 0n:
      IO.pure(Unit, Unit{})
    case 1n+rest:
      do IO<Unit>:
        run_padded(format_day(U32.is_lt(day, 10), day), cookie)
        run_days(rest, (day + 1 : U32), cookie)

def run_file(is_day: Bool, +path: String, args: List<String>, cookie: String) -> IO(Unit):
  match is_day:
    case False{}:
      run_bend(path <> args)
    case True{}:
      do IO<Unit>:
        Input.ensure(String.take(String.drop(path, 8n), 2n), cookie)
        run_bend(path <> args)

def run(args: List<String>, cookie: String) -> IO(Unit):
  match args:
    case Nil{}:
      run_days(25n, 1, cookie)
    case Con{+path, rest}:
      run_file(String.starts_with(path, "src/day_") && String.ends_with(path, ".bend") && Nat.is_eq(String.length(path), 15n), path, rest, cookie)

def dispatch(args: List<String>, cookie: String) -> IO(Unit):
  match args:
    case Nil{}:
      run([], cookie)
    case Con{_, rest}:
      run(rest, cookie)

def main() -> IO(Unit):
  do IO<Unit>:
    args : List<String> <- IO.args()
    cookie : String <- Input.session()
    dispatch(args, cookie)
