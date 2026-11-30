module Main (main) where

import System.IO
import Task (processText)

main :: IO ()
main = do
  text <- readFile "input.txt"

  putStr "Enter the word length to delete: "
  hFlush stdout
  n <- readLn

  let result = processText n text

  writeFile "output.txt" result
  putStr result
