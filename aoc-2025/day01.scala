import scala.io.Source

def read_data(): Iterator[String] =
  Source.fromFile("data/d01.txt").getLines()
//   val s = """L68
// L30
// R48
// L5
// R60
// L55
// L1
// L99
// R14
// L82"""
//   s.linesIterator

def split_lines(): Iterator[(String, Int)] =
  read_data()
    .map { line =>
      val (dir, num) = line.splitAt(1)
      (dir, num.toInt)
    }

def part1(): Int =
  var dial: Int = 50
  var total_zeros: Int = 0
  split_lines().foreach({ (dir, num) =>
    dir match
      case "L" => dial += 100 - (num % 100)
      case "R" => dial += num
    dial = dial % 100
    if dial == 0 then total_zeros += 1
    println(s"$dir, $num, $dial, $total_zeros")
  })
  total_zeros

@main
def part2(): Unit =
  var dial: Int = 50
  var total_zeros: Int = 0
  split_lines().foreach({ (dir, num) =>
    val zero_counted = if (dial == 0) then 0 else 1
    dir match
      case "L" => dial -= num
      case "R" => dial += num
    if dial < 0 then
      val zero_passes = -(dial / 100) + 1
      total_zeros += zero_passes - zero_counted
      dial += 100 * zero_passes
    else if dial > 0 then
      val zero_passes = dial / 100
      total_zeros += zero_passes
      dial -= 100 * zero_passes
    else total_zeros += 1
    println(s"$dir, $num, $dial, $total_zeros")
  })
  println(total_zeros)
