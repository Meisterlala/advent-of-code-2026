# Advent of Code 2026

<img src="./.github/christmas_lean.png" alt="Lean logo with a Santa hat tilted over one corner" align="right" height="230">

[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/meisterlala/advent-of-code-2026/master)](https://github.com/Meisterlala/advent-of-code-2026/commits/master/)

### What is Advent of Code? 🎄

[Advent of Code](https://adventofcode.com/) is an Advent calendar of small programming puzzles for a variety of skill sets and skill levels that can be solved in any programming language you like. Each day there will be a new problem that is split into 2 parts. The second part is a more difficult variation of the first part. This repository contains my solutions to the Advent of Code 2026 puzzles.

### What is Lean?

[Lean 4](https://lean-lang.org/) is a functional programming language and an interactive theorem prover. You can write programs, state properties about them, and write proofs that Lean checks.

## How did I solve the puzzles?

This year I’m using Advent of Code to learn Lean 4. I write each day’s solution in its own file, test it with the puzzle examples, and use Lean’s types and proofs where they help express how the solution should work.

## Progress

| Day                                                   | Stars | Solution                     | Tests                          |
| ----------------------------------------------------- | :---: | ---------------------------- | ------------------------------ |
| [01: Dusty Shed](https://adventofcode.com/2026/day/1) | ⭐⭐  | [Day01.lean](Aoc/Day01.lean) | [Day01.lean](Tests/Day01.lean) |

### How to run the code?

Get your personal input from the [Advent of Code website](https://adventofcode.com/2026) and save it as `inputs/day01` for Day 1. For automatic downloads, see [`inputs/README.md`](inputs/README.md).

With Nix flakes enabled, run from the repository root:

```sh
nix run         # All implemented days
nix run . -- 1  # Day 1 only
```

#### Run the tests

```sh
nix develop --command lake test
```

#### Benchmark a day

```sh
nix run . -- bench 1
```
