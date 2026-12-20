module Day05 where

import Data.Char (digitToInt, isDigit)
import Data.Sequence qualified as Seq
import Data.Set qualified as S
import Numeric (showOct)

type Input = [Int -> Int]

example :: String
example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

app :: Int -> Int -> Int
app a n = 10 * n + a

replace :: Char -> Char -> Int -> Int
replace a b n = read [if c == a then b else c | c <- show n]

oct :: Int -> Int
oct n = read (showOct n "")

bksp :: Int -> Int
bksp n = if n < 10 then 0 else (read . init . show) n

parseToken :: String -> (Int -> Int)
parseToken ['[', d, ']'] | isDigit d = app (digitToInt d)
parseToken ['[', '*', d, ']'] | isDigit d = ((digitToInt d) *)
parseToken ['[', '/', d, ']'] | isDigit d = (\n -> n `div` (digitToInt d))
parseToken ['[', d1, '-', '>', d2, ']'] | isDigit d1 && isDigit d2 = replace d1 d2
parseToken "[oct]" = oct
parseToken "[bksp]" = bksp
parseToken s = error ("bad token: " ++ s)

combinations :: [Int -> Int] -> S.Set Int
combinations fs =
  S.fromList
    ( [f 0 | f <- fs]
        ++ [(f1 . f2) 0 | f1 <- fs, f2 <- fs]
        ++ [(f1 . f2 . f3) 0 | f1 <- fs, f2 <- fs, f3 <- fs]
    )

digitCap :: Int -> (Int -> Int) -> (Int -> Int)
digitCap d f = (\n -> if f n >= 10 ^ d then n else f n)

possibleNumbers :: [Int -> Int] -> S.Set Int
possibleNumbers funcs = go (Seq.singleton 0) S.empty
  where
    go :: Seq.Seq Int -> S.Set Int -> S.Set Int
    go Seq.Empty nums = nums
    go (x Seq.:<| queue) nums =
      let new = filter (`S.notMember` nums) [(digitCap 4 f) x | f <- funcs]
          nums' = S.union nums (S.fromList new)
       in go (queue <> Seq.fromList new) nums'

parse :: String -> Input
parse = map parseToken . words

part1 :: Input -> Int
part1 = sum . combinations

part2 :: Input -> Int
part2 = sum . possibleNumbers

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
