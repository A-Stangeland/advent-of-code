module Main (main) where

import AoC.Common (inputPath)
import Day01 qualified
import Day02 qualified
import Day03 qualified
import Day04 qualified
import Day05 qualified
import System.Environment (getArgs)
import Text.Read (readMaybe)

-- | Register each new day here.
solutions :: [(Int, String -> (String, String))]
solutions =
  [ (1, Day01.solve),
    (2, Day02.solve),
    (3, Day03.solve),
    (4, Day04.solve),
    (5, Day05.solve)
  ]

main :: IO ()
main = do
  args <- getArgs
  case args of
    [d] | Just day <- readMaybe d -> run day (inputPath day)
    [d, file] | Just day <- readMaybe d -> run day file
    _ -> putStrLn "usage: cabal run aoc -- DAY [INPUT_FILE]"

run :: Int -> FilePath -> IO ()
run day file = case lookup day solutions of
  Nothing -> putStrLn ("Day " ++ show day ++ " isn't registered in app/Main.hs yet")
  Just solve -> do
    raw <- readFile file
    let (p1, p2) = solve raw
    putStrLn ("Part 1: " ++ p1)
    putStrLn ("Part 2: " ++ p2)
