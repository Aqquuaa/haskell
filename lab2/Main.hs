module Main (main) where

import System.IO
import GHC.Clock (getMonotonicTime)
import GHC.Conc (setNumCapabilities)
import Text.Printf (printf)
import Integral (integrate)

readInput :: String -> IO Double
readInput question = do
  putStr question
  hFlush stdout
  readLn

readCores :: String -> IO Int
readCores question = do
  putStr question
  hFlush stdout
  n <- readLn
  if n >= 1
    then return n
    else do
      putStrLn "Please enter a number that is 1 or more."
      readCores question

runWith :: Double -> Double -> Double -> Int -> IO ()
runWith a b eps k = do
  start <- getMonotonicTime
  (answer, strips) <- integrate k a b eps
  end <- getMonotonicTime
  printf "%7d | %.12f | %10d | %8.3f s\n" k answer strips (end - start)

main :: IO ()
main = do
  a   <- readInput "A = "
  b   <- readInput "B = "
  eps <- readInput "eps = "

  cores <- readCores "How many cores to use? "
  setNumCapabilities cores

  printf "\nf(x) = sin x,  cores used by the program: %d\n" cores
  printf "Exact answer (for checking): %.12f\n\n" (cos a - cos b)

  putStrLn "threads | result         | strips     | time"
  putStrLn "--------+----------------+------------+-----------"
  mapM_ (runWith a b eps) [1, 2, 4, 8, 12, 16]