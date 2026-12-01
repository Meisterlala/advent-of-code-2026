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

def bounded_id(+id: Nat) -> Maybe<&2, Nat>:
  Bool.pick(Maybe<&2, Nat>, Nat.is_lt(id, 1024n), Some{id}, None{})

def parse_lines(lines: List<&2, String>) -> Maybe<&2, List<&2, Nat>>:
  match lines:
    case Nil{}:
      Some{[]}
    case Con{line, rest}:
      do Maybe<&2, List<&2, Nat>>:
        raw : Nat <- Nat.read(line)
        n : Nat <- bounded_id(raw)
        ns : List<&2, Nat> <- parse_lines(rest)
        return n <> ns

def parse_input(text: String) -> Maybe<&2, List<&2, Nat>>:
  parse_lines(String.lines(String.trim_end(text)))

### Solution
type IdCount is Data:
  Count{id: Nat, count: U32}

def increment_bin(+index: U32, entry: Array<U32> & U32) -> Array<U32>:
  (bins, count) = entry
  bins[index] <- U32.add(count, 1)

# Parsing checks the range first: Bend array indexes wrap around.
def fill_bins(numbers: List<&2, Nat>, bins: Array<U32>) -> Array<U32>:
  match numbers:
    case Nil{}:
      bins
    case Con{id, rest}:
      +index = U32.from_nat(id)
      fill_bins(rest, increment_bin(index, bins[index]))

def keep_bin(index: U32, +count: U32, +rows: List<&2, IdCount>) -> List<&2, IdCount>:
  Bool.pick(List<&2, IdCount>, U32.is_zero(count), rows, Count{U32.to_nat(index), count} <> rows)

def occupied_bins(left: Nat, +index: U32, entry: Array<U32> & U32, rows: List<&2, IdCount>) -> List<&2, IdCount>:
  match left:
    case 0n:
      (_, count) = entry
      keep_bin(index, count, rows)
    case 1n+rest:
      (bins, count) = entry
      +previous = U32.sub(index, 1)
      occupied_bins(rest, previous, bins[previous], keep_bin(index, count, rows))

def histogram(numbers: List<&2, Nat>) -> List<&2, IdCount>:
  bins = fill_bins(numbers, [0 : U32*1024n])
  occupied_bins(1023n, 1023, bins[1023], [])

def higher_count_first(a: IdCount, b: IdCount) -> Bool:
  Count{_, count_a} = a
  Count{_, count_b} = b
  U32.is_ge(count_a, count_b)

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

# Maintain only the best three rows; no full sort is needed.
def insert_ranked(~before: IdCount -> IdCount -> Bool, slots: Nat, +row: IdCount, ranked: List<&2, IdCount>) -> List<&2, IdCount>:
  match slots ranked:
    case 0n _:
      []
    case 1n+_ Nil{}:
      [row]
    case 1n++rest Count{+id, +count} <> +tail:
      +head = {Count{id, count} : IdCount}
      # Bins visit IDs in ascending order, so put existing ties first.
      next = Bool.pick(Unit -> List<&2, IdCount>, before(head, row),
        _ => head <> insert_ranked(~before, rest, row, tail),
        _ => row <> List.take(&2, IdCount, head <> tail, rest))
      next(Unit{})

def rank_three(~before: IdCount -> IdCount -> Bool, counts: List<&2, IdCount>, best: List<&2, IdCount>) -> List<&2, IdCount>:
  match counts:
    case Nil{}:
      best
    case Con{row, rest}:
      rank_three(~before, rest, insert_ranked(~before, 3n, row, best))

def most_common(counts: List<&2, IdCount>) -> Maybe<&2, IdTriple>:
  take_three(rank_three(~higher_count_first, counts, []))

def least_common(counts: List<&2, IdCount>) -> Maybe<&2, IdTriple>:
  take_three(rank_three(~lower_count_first, counts, []))

type Ranks is Data:
  Best{most: List<&2, IdCount>, least: List<&2, IdCount>}

def merge_ranks(left: Ranks, right: Ranks) -> Ranks:
  Best{lm, ll} = left
  Best{rm, rl} = right
  Best{rank_three(~higher_count_first, rm, lm), rank_three(~lower_count_first, rl, ll)}

# Split by workload size, not a fixed number of tasks. For small leaves,
# rank both parts locally; each merge only considers each child's best three.
def rank_split(budget: Nat, size: Nat, +counts: List<&2, IdCount>) -> Ranks:
  match budget size:
    case 1n++next 32n+extra:
      +size_here = {32n+extra : Nat}
      +half = Nat.div(size_here, 2n)
      left = List.take(&2, IdCount, counts, half)
      right = List.drop(&2, IdCount, counts, half)
      a b = rank_split(next, half, left) rank_split(next, Nat.sub(size_here, half), right)
      merge_ranks(a, b)
    case _ _:
      Best{rank_three(~higher_count_first, counts, []), rank_three(~lower_count_first, counts, [])}

def picked_ranks(ranks: Ranks) -> Maybe<&2, IdTriple> & Maybe<&2, IdTriple>:
  Best{most, least} = ranks
  (take_three(most), take_three(least))

def rank_both(+counts: List<&2, IdCount>) -> Maybe<&2, IdTriple> & Maybe<&2, IdTriple>:
  +size = List.length(&2, IdCount, counts)
  picked_ranks(rank_split(size, size, counts))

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

law sample_histogram:
  {histogram(sample_numbers()) == [Count{43n, 5}, Count{45n, 2}, Count{55n, 1}, Count{57n, 6}, Count{76n, 4}, Count{78n, 3}] : List<&2, IdCount>}

def sample_histogram():
  {==}

def tied_rows(left: Nat, +id: Nat) -> List<&2, IdCount>:
  match left:
    case 0n:
      []
    case 1n+rest:
      Count{id, 1} <> tied_rows(rest, 1n+id)

law rank_split_keeps_first_ties:
  {rank_both(tied_rows(40n, 1n)) == (Some{Picked{1n, 2n, 3n}}, Some{Picked{1n, 2n, 3n}}) : Maybe<&2, IdTriple> & Maybe<&2, IdTriple>}

def rank_split_keeps_first_ties():
  {==}

def sample_ids() -> IdTriple:
  Picked{57n, 43n, 76n}

law sample_picks_expected_ids:
  {most_common(histogram(sample_numbers())) == Some{sample_ids()} : Maybe<&2, IdTriple>}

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

law out_of_range_id_is_rejected:
  {parse_input("1024\n") == None{} : Maybe<&2, List<&2, Nat>>}

def out_of_range_id_is_rejected():
  {==}

law sample_answer:
  {id_product(sample_ids()) == 186276 : U32}

def sample_answer():
  {==}

def sample_least_ids() -> IdTriple:
  Picked{55n, 45n, 78n}

law sample_picks_least_ids:
  {least_common(histogram(sample_numbers())) == Some{sample_least_ids()} : Maybe<&2, IdTriple>}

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
      IO.die(List<&2, Nat>, 1, "Invalid input: expected one ID from 0 to 1023 per line.")
    case Some{numbers}:
      IO.pure(List<&2, Nat>, numbers)

def print_answers(results: Maybe<&2, IdTriple> & Maybe<&2, IdTriple>) -> IO(Unit):
  match results:
    case (Some{most}, Some{least}):
      do IO<Unit>:
        IO.print(U32.show(id_product(most)))
        IO.print(U32.show(id_product(least)))
    case _:
      IO.die(Unit, 1, "Expected at least three distinct IDs.")

def main() -> IO(Unit):
  do IO<Unit>:
    text : String <- read_input()
    numbers : List<&2, Nat> <- require_numbers(parse_input(text))
    print_answers(rank_both!(histogram(numbers)))
