# Advent of Code in Haskell

## Setup

1. Install the toolchain with [GHCup](https://www.haskell.org/ghcup/) (GHC, cabal, HLS).
2. In VS Code, install the "Haskell" extension for types on hover and inline errors.
3. From this folder: `cabal build` (the first build downloads the package index).

## Daily loop

1. Save your puzzle input as `inputs/day01.txt` (two-digit day number).
2. Paste the example into `example` in `src/Day01.hs`.
3. Work in the REPL:

   ```
   cabal repl
   ghci> :m *Day01
   ghci> parse example
   ghci> part1 (parse example)
   ghci> :r              -- reload after editing
   ```

4. Run on the real input:

   ```
   cabal run aoc -- 1
   cabal run aoc -- 1 inputs/test.txt   -- or any other file
   ```

## Adding a new day

1. `cp src/Day01.hs src/Day02.hs` and change `module Day01` to `module Day02`.
2. Add `Day02` under `exposed-modules` in `aoc.cabal`.
3. In `app/Main.hs`, add `import qualified Day02` and `(2, Day02.solve)` to `solutions`.

## What's in `AoC.Common`

| Helper | What it does |
| --- | --- |
| `ints` | All integers in a string, negatives included |
| `splitOn` | `splitOn "\n\n"` for blank-line-separated blocks |
| `chunksOf` | Fixed-size groups |
| `parseGrid`, `showGrid` | Text to `Map (row, col) Char` and back |
| `neighbors4`, `neighbors8`, `.+.` | Grid movement |
| `counts` | Frequency map, like `collections.Counter` |
| `bfs` | Distances to every reachable state |

## Useful imports

```haskell
import qualified Data.Map.Strict as M   -- dict
import qualified Data.Set as S          -- set
import Data.List (sort, sortOn, group, foldl', transpose)
import Data.Char (isDigit, digitToInt)
```
