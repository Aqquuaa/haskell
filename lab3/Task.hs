module Task (processText) where

import Prelude hiding (Word)
import Data.Char (isLetter, toLower)
import Data.List (dropWhileEnd)
import Types

isPunct :: Symbol -> Bool
isPunct c = c `elem` ".,!?;:)"

isConsonant :: Symbol -> Bool
isConsonant c = isLetter c && toLower c `notElem` "aeiou"

shouldDelete :: Int -> Word -> Bool
shouldDelete n word = length word == n && any isConsonant (take 1 word)

--what one word from the text turns into:
--"abc,"  ->  ","      (deleted because only the punctuation is left)
--"abc."  ->  " abc."  (kept: a space before it)
processWord :: Int -> String -> String
processWord n s =
  if shouldDelete n word then marks else " " ++ s
  where
    word  = dropWhileEnd isPunct s -- "cat," -> "cat"
    marks = drop (length word) s   -- "cat," -> ","

processLine :: Int -> String -> String
processLine n line = dropWhile (== ' ') (concatMap (processWord n) (words line))

processText :: Int -> String -> String
processText n text = unlines (map (processLine n) (lines text))