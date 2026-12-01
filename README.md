# Advent of Code 2026

<img src="./.github/christmas_bend.png" alt="Bend logo wearing a Santa hat" align="right" height="170">

[![GitHub last commit (branch)](https://img.shields.io/github/last-commit/meisterlala/advent-of-code-2026/master)](https://github.com/Meisterlala/advent-of-code-2026/commits/master/)

### What is Advent of Code? 🎄

[Advent of Code](https://adventofcode.com/) is an Advent calendar of small programming puzzles for a variety of skill sets and skill levels that can be solved in any programming language you like. Each day there will be a new problem that is split into 2 parts. The second parts is a more difficult variation of the first part. This repository contains my solutions to the Advent of Code 2026 puzzles

### What is Bend?

Bend 2 is a functional programming language designed for parallel computing on CPUs and GPUs. You can express parallel work by splitting a problem into independent calls, without managing threads or locks yourself. Bend also lets you write laws about how your code should behave and proofs the checker can verify.

## How did I solve the puzzles?

I’m using [Bend 2](https://github.com/bendlang/bend) to write my solutions.

## Progress

No solutions yet. I’ll add puzzle links, stars, and source files here as I go.

### How to run the code?

See [where to get your puzzle input](inputs/README.md).

#### With Nix (recommended)

[Install Nix](https://nixos.org/download/) with flakes enabled, then run these commands from the repository root:

```sh
nix run                         # Run all solutions
nix run . -- src/day_01.bend    # Run a single solution file
```

#### Without Nix

Install [Bend 2](https://github.com/bendlang/bend#get-started), then run the solution’s `.bend` file:

```sh
curl -fsSL https://bend-lang.com/install.sh | sh
bend src/day_01.bend
```
