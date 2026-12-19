module Day03 where

import AoC.Common
import Data.List (tails)
import Data.Map.Strict qualified as M
import Data.Set qualified as S

type Input = PointSet

type PointSet = S.Set Point

parse :: String -> Input
parse = M.keysSet . M.filter (== '#') . parseGrid

rotate90 :: Point -> Point
rotate90 (r, c) = (-c, r)

numSquares :: (Point -> Bool) -> PointSet -> Int
numSquares validEdge t =
  length
    [ ()
    | (a : rest) <- tails (S.toAscList t),
      b <- rest,
      let d = b .-. a,
      validEdge d,
      let n = rotate90 d,
      (a .+. n) `S.member` t,
      (b .+. n) `S.member` t
    ]

gridAlignment :: Point -> Bool
gridAlignment (dr, _) = dr == 0

rotatedAlignment :: Point -> Bool
rotatedAlignment (dr, dc) = (dr >= 0) && (dc > 0)

part1 :: Input -> Int
part1 = numSquares gridAlignment

part2 :: Input -> Int
part2 = numSquares rotatedAlignment

examples :: [String]
examples =
  [ unlines
      [ "#.###",
        ".##.#",
        "##.##",
        ".#.#.",
        ".##.#"
      ],
    unlines
      [ "#######",
        "#######",
        "#######",
        "#######",
        "#######",
        "#######",
        "#######"
      ]
  ]

solve :: String -> (String, String)
solve raw =
  let input = parse raw
   in (show (part1 input), show (part2 input))
