module Day04 where

import Data.Set qualified as S

type Input = [String]

example :: String
example =
  unlines
    [ "rgbrgbrgbr",
      "?rv",
      "o??v???y",
      "??bg?v??",
      "??b?????",
      "???"
    ]

positions :: String -> [(Char, Int)]
positions s = filter (\x -> (fst x) /= '?') (zip s [1 ..])

instructionOffsets :: Int -> [(Char, Int)] -> S.Set (Char, Int)
instructionOffsets l = S.fromList . map (\(c, p) -> (c, p `mod` l))

offsetIsValid :: S.Set (Char, Int) -> Bool
offsetIsValid os = S.size (S.fromList offsets) == length offsets
  where
    offsets = map snd (S.toList os)

lenIsValid :: Int -> String -> Bool
lenIsValid l = offsetIsValid . instructionOffsets l . positions

requiredLength :: String -> Int
requiredLength ps = until (`lenIsValid` ps) (+ 1) 1

parse :: String -> Input
parse = lines

part1 :: Input -> Int
part1 = sum . map requiredLength

part2 :: Input -> Int
part2 = requiredLength . concat

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
