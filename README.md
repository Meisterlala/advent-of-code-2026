# Advent of Code 2026

[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/meisterlala/advent-of-code-2026/master)](https://github.com/Meisterlala/advent-of-code-2026/commits/master/)
[![Example inputs](https://github.com/Meisterlala/advent-of-code-2026/actions/workflows/examples.yml/badge.svg?branch=master)](https://github.com/Meisterlala/advent-of-code-2026/actions/workflows/examples.yml)
[![General-case proofs](https://github.com/Meisterlala/advent-of-code-2026/actions/workflows/proofs.yml/badge.svg?branch=master)](https://github.com/Meisterlala/advent-of-code-2026/actions/workflows/proofs.yml)

<img src="./.github/christmas_lean.png" alt="Lean logo with a Santa hat tilted over one corner" align="right" height="210">

### What is Advent of Code? 🎄

[Advent of Code](https://adventofcode.com/) is an Advent calendar of small programming puzzles for a variety of skill sets and skill levels that can be solved in any programming language you like. Each day there will be a new problem that is split into 2 parts. The second part is a more difficult variation of the first part. This repository contains my solutions to the Advent of Code 2026 puzzles.

### What is Lean?

[Lean 4](https://lean-lang.org/) is a functional programming language and an interactive theorem prover. You can write programs, state properties about them, and write proofs that Lean checks.

## How did I solve the puzzles?

I’m learning Lean 4 by solving Advent of Code puzzles. For each day, I start by writing tests for the official examples, then implement the solver. I have AI write the general-case proof, and Lean checks that the proof establishes correctness for every valid input after parsing.

## Progress

| Day                                                             | Stars | Solutions                                                                   |     Time |
| --------------------------------------------------------------- | :---: | --------------------------------------------------------------------------- | -------: |
| [01: Dusty Shed](https://adventofcode.com/2026/day/1)           | ⭐⭐  | [Code](Aoc/Day01.lean) [Tests](Tests/Day01.lean) [Proof](Proofs/Day01.lean) | 0.656 ms |
| [02: Fulminating Farmland](https://adventofcode.com/2026/day/2) | ⭐⭐  | [Code](Aoc/Day02.lean) [Tests](Tests/Day02.lean) [Proof](Proofs/Day02.lean) | 6.269 ms |
| [03: Foggy Forest](https://adventofcode.com/2026/day/3)         | ⭐⭐  | [Code](Aoc/Day03.lean) [Tests](Tests/Day03.lean) [Proof](Proofs/Day03.lean) | 8.205 ms |

### How to run the code?

Get your personal input from the [Advent of Code website](https://adventofcode.com/2026) and save it as `inputs/day01` for Day 1. For automatic downloads, see [`inputs/README.md`](inputs/README.md).

With Nix flakes enabled, run from the repository root:

```sh
nix run         # All days
nix run . -- 1  # Day 1 only
```

#### Example inputs and general-case proofs

CI reports two independent checks:

- **Example inputs** ([`Tests/`](Tests/)): Run the provided example inputs and compare the results with the expected answers.
- **General-case proofs** ([`Proofs/`](Proofs/)): Lean checks that each solver is correct for every valid input.

```sh
nix develop --command lake test          # Example inputs
nix develop --command lake build Proofs  # General-case proofs
```

#### Benchmarks

The Benchmark results in the Table above are from my machine (AMD Ryzen 7 7700X). Each time is the median of 100 runs, including parsing and solving both parts but excluding file I/O.

```sh
nix run . -- bench 1
```
