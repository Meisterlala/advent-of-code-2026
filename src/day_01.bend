import Base

### Input
def finish_read(pair: File & Result<&1, &1, U32 & String, String>) -> IO(String):
  (handle, result) = pair
  do IO<String>:
    File.close(handle)
    IO.pass(String, result)

def read_input() -> IO(String):
  do IO<String>:
    file : File <- IO.try(File, File.open("inputs/day01", "r"))
    pair : File & Result<&1, &1, U32 & String, String> <- File.read(file, 16384)
    finish_read(pair)

def parse_lines(lines: List<&2, String>) -> Maybe<&2, List<&2, Nat>>:
  match lines:
    case Nil{}:
      Some{[]}
    case Con{line, rest}:
      do Maybe<&2, List<&2, Nat>>:
        n : Nat <- Nat.read(line)
        ns : List<&2, Nat> <- parse_lines(rest)
        return n <> ns

def parse_input(text: String) -> Maybe<&2, List<&2, Nat>>:
  parse_lines(String.lines(String.trim_end(text)))

### Solution
type IdCount is Data:
  Count{+id: Nat, +count: Nat}

def tally_one(+id: Nat, counts: List<&2, IdCount>) -> List<&2, IdCount>:
  match counts:
    case Nil{}:
      [Count{id, 1n}]
    case Con{Count{+existing_id, +existing_count}, +rest}:
      next = Bool.pick(Unit -> List<&2, IdCount>, Nat.is_eq(id, existing_id),
        _ => Count{existing_id, Nat.add(existing_count, 1n)} <> rest,
        _ => Count{existing_id, existing_count} <> tally_one(id, rest))
      next(Unit{})

def tally_all(numbers: List<&2, Nat>, counts: List<&2, IdCount>) -> List<&2, IdCount>:
  match numbers:
    case Nil{}:
      counts
    case Con{id, rest}:
      tally_all(rest, tally_one(id, counts))

def higher_count_first(a: IdCount, b: IdCount) -> Bool:
  Count{_, count_a} = a
  Count{_, count_b} = b
  Nat.is_ge(count_a, count_b)

def lower_count_first(a: IdCount, b: IdCount) -> Bool:
  higher_count_first(b, a)

type IdTriple is Data:
  Picked{first: Nat, second: Nat, third: Nat}

def take_three(sorted: List<&2, IdCount>) -> Maybe<&2, IdTriple>:
  match sorted:
    case Count{a, _} <> Count{b, _} <> Count{c, _} <> _:
      Some{Picked{a, b, c}}
    case _:
      None{}

def most_common(counts: List<&2, IdCount>) -> Maybe<&2, IdTriple>:
  take_three(List.sort(~IdCount, ~higher_count_first, counts))

def least_common(counts: List<&2, IdCount>) -> Maybe<&2, IdTriple>:
  take_three(List.sort(~IdCount, ~lower_count_first, counts))

def id_product(picked: IdTriple) -> U32:
  Picked{a, b, c} = picked
  U32.mul(U32.from_nat(a), U32.mul(U32.from_nat(b), U32.from_nat(c)))

### Specification
# Check the solver's picks independently, by counting in the original input.

def count_id(+id: Nat, numbers: List<&2, Nat>) -> Nat:
  match numbers:
    case Nil{}:
      0n
    case Con{n, rest}:
      Nat.add(Bool.pick(Nat, Nat.is_eq(id, n), 1n, 0n), count_id(id, rest))

def is_picked(+id: Nat, picked: IdTriple) -> Bool:
  Picked{a, b, c} = picked
  Bool.or(Nat.is_eq(id, a), Bool.or(Nat.is_eq(id, b), Nat.is_eq(id, c)))

def three_present(+numbers: List<&2, Nat>, picked: IdTriple) -> Bool:
  Picked{+a, +b, +c} = picked
  Bool.and(
    Bool.and(Nat.is_ne(a, b), Bool.and(Nat.is_ne(a, c), Nat.is_ne(b, c))),
    Bool.and(Nat.is_gt(count_id(a, numbers), 0n),
      Bool.and(Nat.is_gt(count_id(b, numbers), 0n), Nat.is_gt(count_id(c, numbers), 0n))))

def no_better_unpicked(+least: Bool, +numbers: List<&2, Nat>, candidates: List<&2, Nat>, +picked: IdTriple, +cutoff: Nat) -> Bool:
  match candidates:
    case Nil{}:
      True{}
    case Con{+id, rest}:
      +count = count_id(id, numbers)
      within_cutoff = Bool.pick(Bool, least, Nat.is_ge(count, cutoff), Nat.is_le(count, cutoff))
      Bool.and(Bool.or(is_picked(id, picked), within_cutoff),
        no_better_unpicked(least, numbers, rest, picked, cutoff))

# For least common, even the most frequent pick must beat or tie all omissions.
def three_common_spec(+least: Bool, +numbers: List<&2, Nat>, +picked: IdTriple) -> Bool:
  Picked{a, b, c} = picked
  +x = count_id(a, numbers)
  +y = count_id(b, numbers)
  +z = count_id(c, numbers)
  cutoff = Bool.pick(Nat, least, Nat.max(x, Nat.max(y, z)), Nat.min(x, Nat.min(y, z)))
  Bool.and(three_present(numbers, picked), no_better_unpicked(least, numbers, numbers, picked, cutoff))

### Tests
def sample_input() -> String:
  "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n"


# The official sample as numbers, independent of the parser.
def sample_numbers() -> List<&2, Nat>:
  [57n, 57n, 55n, 57n, 76n, 78n, 57n, 45n, 43n, 78n, 43n,
    76n, 43n, 78n, 57n, 45n, 57n, 76n, 43n, 43n, 76n]

def sample_ids() -> IdTriple:
  Picked{57n, 43n, 76n}

law sample_picks_expected_ids:
  {most_common(tally_all(sample_numbers(), [])) == Some{sample_ids()} : Maybe<&2, IdTriple>}

def sample_picks_expected_ids():
  {==}

law sample_accepts_top_three:
  {three_common_spec(False{}, sample_numbers(), sample_ids()) == True{} : Bool}

def sample_accepts_top_three():
  {==}

law sample_rejects_fewer_occurrences:
  {three_common_spec(False{}, sample_numbers(), Picked{57n, 43n, 78n}) == False{} : Bool}

def sample_rejects_fewer_occurrences():
  {==}

law sample_parses:
  {parse_input(sample_input()) == Some{sample_numbers()} : Maybe<&2, List<&2, Nat>>}

def sample_parses():
  {==}

law bad_input_is_rejected:
  {parse_input("57\nnot a number\n") == None{} : Maybe<&2, List<&2, Nat>>}

def bad_input_is_rejected():
  {==}

law sample_answer:
  {id_product(sample_ids()) == 186276 : U32}

def sample_answer():
  {==}

def sample_least_ids() -> IdTriple:
  Picked{55n, 45n, 78n}

law sample_picks_least_ids:
  {least_common(tally_all(sample_numbers(), [])) == Some{sample_least_ids()} : Maybe<&2, IdTriple>}

def sample_picks_least_ids():
  {==}

law sample_least_check:
  {three_common_spec(True{}, sample_numbers(), sample_least_ids()) == True{} : Bool}

def sample_least_check():
  {==}

law sample_part2_answer:
  {id_product(sample_least_ids()) == 193050 : U32}

def sample_part2_answer():
  {==}

### Command line

def require_numbers(parsed: Maybe<&2, List<&2, Nat>>) -> IO(List<&2, Nat>):
  match parsed:
    case None{}:
      IO.die(List<&2, Nat>, 1, "Invalid input: expected one numeric ID per line.")
    case Some{numbers}:
      IO.pure(List<&2, Nat>, numbers)

def print_checked_answer(valid: Bool, picked: IdTriple) -> IO(Unit):
  match valid:
    case True{}:
      IO.print(U32.show(id_product(picked)))
    case False{}:
      IO.die(Unit, 1, "The selected IDs failed the frequency check.")

def check_and_print(least: Bool, numbers: List<&2, Nat>, result: Maybe<&2, IdTriple>) -> IO(Unit):
  match result:
    case None{}:
      IO.die(Unit, 1, "Expected at least three distinct IDs.")
    case Some{+picked}:
      print_checked_answer(three_common_spec(least, numbers, picked), picked)

def print_answers(+numbers: List<&2, Nat>) -> IO(Unit):
  +counts = tally_all(numbers, [])
  do IO<Unit>:
    check_and_print(False{}, numbers, most_common(counts))
    check_and_print(True{}, numbers, least_common(counts))

def main() -> IO(Unit):
  do IO<Unit>:
    text : String <- read_input()
    numbers : List<&2, Nat> <- require_numbers(parse_input(text))
    print_answers(numbers)
