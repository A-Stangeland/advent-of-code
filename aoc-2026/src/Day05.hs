module Day05 where

import Data.Char (digitToInt, isDigit)
import Data.Sequence qualified as Seq
import Data.Set qualified as S
import Numeric (showOct)

example :: String
example = "[9] [*9] [/2] [1->9] [oct] [bksp]"

data Button = Append Int | Mul Int | Div Int | Replace Char Char | Oct | Bksp
  deriving (Show)

press :: Button -> Int -> Int
press (Append d) n = 10 * n + d
press (Mul d) n = d * n
press (Div d) n = n `div` d
press (Replace a b) n = read [if c == a then b else c | c <- show n]
press Oct n = read (showOct n "")
press Bksp n = n `div` 10

type Input = [Button]

parseToken :: String -> Button
parseToken ['[', d, ']'] | isDigit d = Append (digitToInt d)
parseToken ['[', '*', d, ']'] | isDigit d = Mul (digitToInt d)
parseToken ['[', '/', d, ']'] | isDigit d = Div (digitToInt d)
parseToken ['[', a, '-', '>', b, ']'] | isDigit a && isDigit b = Replace a b
parseToken "[oct]" = Oct
parseToken "[bksp]" = Bksp
parseToken s = error ("bad token: " ++ s)

combinations :: [Int -> Int] -> S.Set Int
combinations fs =
  S.fromList
    ( [f 0 | f <- fs]
        ++ [(f1 . f2) 0 | f1 <- fs, f2 <- fs]
        ++ [(f1 . f2 . f3) 0 | f1 <- fs, f2 <- fs, f3 <- fs]
    )

digitCap :: Int -> (Int -> Int) -> Int -> Int
digitCap d f n = if fn >= 10 ^ d then n else fn
  where
    fn = f n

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
part1 = sum . combinations . map press

part2 :: Input -> Int
part2 = sum . possibleNumbers . map press

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
