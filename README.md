# Advent of Code 2026

<img src="./.github/christmas_bend.png" alt="Bend logo wearing a Santa hat" align="right" height="230">

[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/meisterlala/advent-of-code-2026/master)](https://github.com/Meisterlala/advent-of-code-2026/commits/master/)

### What is Advent of Code? 🎄

[Advent of Code](https://adventofcode.com/) is an Advent calendar of small programming puzzles for a variety of skill sets and skill levels that can be solved in any programming language you like. Each day there will be a new problem that is split into 2 parts. The second parts is a more difficult variation of the first part. This repository contains my solutions to the Advent of Code 2026 puzzles

### What is Bend?

[Bend 2](https://bend-lang.com/) is a pure functional language with Python-like syntax. It combines Lean-like formal proofs, C-like speed, and CUDA-like parallelism. You can write laws that specify how a program should behave and proofs that the compiler checks. Bend can also run independent work in parallel on CPUs and GPUs without you managing threads or locks.

- [BendTT: An Affine Dependent Type Theory](https://raw.githubusercontent.com/bendlang/bend/main/paper/BendTT.pdf) — the type theory behind Bend’s proof checker.
- [BendRT: A Parallel Runtime for CPUs and GPUs](https://raw.githubusercontent.com/bendlang/bend/main/paper/BendRT.pdf) — how Bend runs parallel programs.

## How did I solve the puzzles?

I’m using [Bend 2](https://bend-lang.com/) to write my solutions.

## Progress

Benchmarked with Bend 2.0.40 on an AMD Ryzen 7 7700X and an NVIDIA GeForce RTX 2080 Ti (CUDA 13.5).

| Day                                                       |     Stars     |          Code           | CPU (1 thread) | CPU (16 threads) |        GPU |
| :-------------------------------------------------------- | :-----------: | :---------------------: | -------------: | ---------------: | ---------: |
| [Day 01: Dusty Shed](https://adventofcode.com/2026/day/1) | :star: :star: | [Code](src/day_01.bend) |       9.980 ms |         8.769 ms | 106.700 ms |

### How to run the code?

See [where to get your puzzle input](inputs/README.md).

#### With Nix (recommended)

[Install Nix](https://nixos.org/download/) with flakes enabled, then run these commands from the repository root:

```sh
nix run                         # Run all solutions
nix run . -- src/day_01.bend    # Run a single solution file
```

While developing, run `nix develop --command ./scripts/watch-bend.py` to check all `.bend` files on save and verify them if the checks pass.

#### Without Nix

Install [Bend 2](https://github.com/bendlang/bend#get-started), then run the solution’s `.bend` file:

```sh
curl -fsSL https://bend-lang.com/install.sh | sh
bend src/day_01.bend
```

#### Benchmark a day

With system Bend, Python 3, and a working GPU backend run outside the Nix shell:

```sh
./scripts/benchmark-day.py 1
```
