-- | Small helpers that show up in almost every Advent of Code puzzle.
module AoC.Common
  ( -- * Input
    inputPath,

    -- * Parsing
    ints,
    splitOn,
    chunksOf,

    -- * Grids
    Point,
    Grid,
    parseGrid,
    showGrid,
    (.+.),
    (.-.),
    neighbors4,
    neighbors8,

    -- * Misc
    counts,
    bfs,
  )
where

import Data.Char (isDigit)
import Data.List (isPrefixOf)
import Data.Map.Strict qualified as M
import Data.Sequence (Seq (..))
import Data.Sequence qualified as Seq

-- ---------------------------------------------------------------------------
-- Input

-- | Default input file for a day: inputs/day01.txt, inputs/day02.txt, ...
inputPath :: Int -> FilePath
inputPath day = "data/day" ++ pad (show day) ++ ".txt"
  where
    pad s = replicate (2 - length s) '0' ++ s

-- ---------------------------------------------------------------------------
-- Parsing

-- | Pull every integer (including negatives) out of a string, ignoring
-- everything else.
--
-- >>> ints "x=12, y=-7 -> 3"
-- [12,-7,3]
ints :: String -> [Int]
ints [] = []
ints ('-' : c : rest)
  | isDigit c = let (ds, rest') = span isDigit (c : rest) in negate (read ds) : ints rest'
ints s@(c : rest)
  | isDigit c = let (ds, rest') = span isDigit s in read ds : ints rest'
  | otherwise = ints rest

-- | Split a list on a separator sub-list.
--
-- >>> splitOn "\n\n" "a\nb\n\nc"
-- ["a\nb","c"]
splitOn :: (Eq a) => [a] -> [a] -> [[a]]
splitOn sep = go
  where
    go xs = case breakOn xs of
      (chunk, Nothing) -> [chunk]
      (chunk, Just rest) -> chunk : go rest

    breakOn [] = ([], Nothing)
    breakOn ys@(y : ys')
      | sep `isPrefixOf` ys = ([], Just (drop (length sep) ys))
      | otherwise = let (chunk, rest) = breakOn ys' in (y : chunk, rest)

-- | Split a list into pieces of length n (the last may be shorter).
chunksOf :: Int -> [a] -> [[a]]
chunksOf _ [] = []
chunksOf n xs = let (a, b) = splitAt n xs in a : chunksOf n b

-- ---------------------------------------------------------------------------
-- Grids

-- | (row, col), with (0, 0) in the top-left corner.
type Point = (Int, Int)

-- | A sparse 2D grid. Points off the map simply aren't keys, so
-- 'M.lookup' doubles as a bounds check.
type Grid = M.Map Point Char

parseGrid :: String -> Grid
parseGrid s =
  M.fromList
    [ ((r, c), ch)
    | (r, line) <- zip [0 ..] (lines s),
      (c, ch) <- zip [0 ..] line
    ]

-- | Render a grid back to text, handy for debugging in ghci:
-- @putStr (showGrid g)@
showGrid :: Grid -> String
showGrid g
  | M.null g = ""
  | otherwise =
      unlines
        [ [M.findWithDefault ' ' (r, c) g | c <- [c0 .. c1]]
        | r <- [r0 .. r1]
        ]
  where
    ks = M.keys g
    (r0, r1) = (minimum (map fst ks), maximum (map fst ks))
    (c0, c1) = (minimum (map snd ks), maximum (map snd ks))

-- | Add two points / a point and a direction.
(.+.) :: Point -> Point -> Point
(r1, c1) .+. (r2, c2) = (r1 + r2, c1 + c2)

infixl 6 .+.

(.-.) :: Point -> Point -> Point
(r1, c1) .-. (r2, c2) = (r1 - r2, c1 - c2)

infixl 6 .-.

neighbors4 :: Point -> [Point]
neighbors4 p = map (p .+.) [(-1, 0), (1, 0), (0, -1), (0, 1)]

neighbors8 :: Point -> [Point]
neighbors8 p = [p .+. (dr, dc) | dr <- [-1, 0, 1], dc <- [-1, 0, 1], (dr, dc) /= (0, 0)]

-- ---------------------------------------------------------------------------
-- Misc

-- | Frequency table, like Python's collections.Counter.
--
-- >>> counts "hello"
-- fromList [('e',1),('h',1),('l',2),('o',1)]
counts :: (Ord a) => [a] -> M.Map a Int
counts = M.fromListWith (+) . map (\x -> (x, 1))

-- | Breadth-first search. Give it a function returning the neighbours of a
-- state and a start state; get back the distance to every reachable state.
--
-- Note how there is no mutable queue or visited set: both are threaded
-- through the recursive 'go' as arguments.
bfs :: (Ord a) => (a -> [a]) -> a -> M.Map a Int
bfs next start = go (Seq.singleton start) (M.singleton start 0)
  where
    go Empty dist = dist
    go (x :<| queue) dist =
      let d = dist M.! x
          new = filter (`M.notMember` dist) (next x)
          dist' = foldl' (\m n -> M.insertWith (\_ old -> old) n (d + 1) m) dist new
       in go (queue <> Seq.fromList new) dist'
