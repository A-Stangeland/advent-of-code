module Day01 where

import AoC.Common
import Data.List
import Data.Map.Strict qualified as M
import Data.Ord

type Input = [Int]

example :: String
example =
  unlines
    [ "57",
      "57",
      "55",
      "57",
      "76",
      "78",
      "57",
      "45",
      "43",
      "78",
      "43",
      "76",
      "43",
      "78",
      "57",
      "45",
      "57",
      "76",
      "43",
      "43",
      "76"
    ]

parse :: String -> Input
parse = map read . lines

productOfTop3 :: (Ord a) => ((Int, Int) -> a) -> Input -> Int
productOfTop3 key = product . map fst . take 3 . sortOn key . M.toList . counts

part1 :: Input -> Int
part1 = productOfTop3 (Down . snd)

part2 :: Input -> Int
part2 = productOfTop3 snd

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
