module Day02 where

import Data.Char (isSpace)
import Data.List (elemIndex, sortOn)
import Data.Maybe (fromMaybe)
import Data.Ord (Down (Down))

colorValue :: Char -> Maybe Int
colorValue c = elemIndex c "roygbv"

type Input = [Int]

examples :: [String]
examples = ["roygbv", "vbgyor", "vvvvvv", "vrvbvg", "groovyyoyo", "roygbvroygbvroygbv"]

parse :: String -> Input
parse = map (modValue . toValue) . filter (not . isSpace)
  where
    toValue c = fromMaybe (error ("invalid color: " ++ show c)) (colorValue c)
    modValue v = (v - 1) `mod` 6 + 1

zipPairs :: [Int] -> [(Int, Int)]
zipPairs xs = zip (0 : init xs) xs

stepDistance :: Int -> Int -> Int
stepDistance x y = (y - x - 1) `mod` 6 + 1

programDistance :: Input -> Int
programDistance = sum . map (uncurry stepDistance) . zipPairs

part1 :: Input -> Int
part1 = programDistance

part2 :: Input -> Int
part2 = programDistance . (sortOn Down)

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
