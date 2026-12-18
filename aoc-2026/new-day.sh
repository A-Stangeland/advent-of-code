#!/usr/bin/env bash
# Scaffold a new Advent of Code day.
#
#   ./new-day.sh        next day after the highest existing src/DayNN.hs
#   ./new-day.sh 5      day 5
#
# Creates src/DayNN.hs from a template, registers it in aoc.cabal and
# app/Main.hs, and creates an empty data/dayNN.txt for your input.
set -euo pipefail

cd "$(dirname "$0")"

if [[ $# -ge 1 ]]; then
  day=$((10#$1))
else
  last=$(ls src/Day[0-9][0-9].hs 2>/dev/null | sed -E 's/.*Day0*([0-9]+)\.hs/\1/' | sort -n | tail -1)
  day=$(( ${last:-0} + 1 ))
fi

nn=$(printf '%02d' "$day")
mod="Day$nn"
src="src/$mod.hs"

if [[ -e "$src" ]]; then
  echo "$src already exists" >&2
  exit 1
fi

# 1. Module from template
cat > "$src" <<EOF
module $mod where

import AoC.Common
import Data.List
import Data.Map.Strict qualified as M
import Data.Ord

type Input = [String]

example :: String
example =
  unlines
    [ ""
    ]

parse :: String -> Input
parse = lines

part1 :: Input -> Int
part1 _ = 0

part2 :: Input -> Int
part2 _ = 0

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
EOF

# 2. aoc.cabal: insert before the "-- Add new days here" marker
if ! grep -qE "^[[:space:]]+$mod\$" aoc.cabal; then
  MOD="$mod" perl -i -pe '
    if (/^(\s+)-- Add new days here/) { print "$1$ENV{MOD}\n" }
  ' aoc.cabal
  grep -qE "^[[:space:]]+$mod\$" aoc.cabal \
    || { echo "Couldn't find the '-- Add new days here' marker in aoc.cabal" >&2; exit 1; }
fi

# 3. app/Main.hs: import after the last DayNN import, entry after the last solutions entry
if ! grep -q "^import $mod qualified" app/Main.hs; then
  MOD="$mod" DAY="$day" perl -0 -i -pe '
    s/((?:^import Day\d+ qualified\n)+)/$1import $ENV{MOD} qualified\n/m
      or die "no DayNN imports found in app/Main.hs\n";
    s/(.*\(\d+, Day\d+\.solve\))/$1,\n    ($ENV{DAY}, $ENV{MOD}.solve)/s
      or die "no solutions entries found in app/Main.hs\n";
  ' app/Main.hs
fi

# 4. Input file
mkdir -p data
touch "data/day$nn.txt"

echo "Created $src and data/day$nn.txt; registered $mod in aoc.cabal and app/Main.hs"
echo "Run with: cabal run aoc -- $day"
