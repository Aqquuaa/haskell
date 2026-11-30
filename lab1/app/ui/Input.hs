module Input (ask, askRead, askOptionalText, askOptionalDate, askDateTime, safely) where

import System.IO
import Control.Exception (SomeException, catch)
import Text.Read (readMaybe)
import Data.Time (Day, LocalTime, getZonedTime, zonedTimeToLocalTime)

ask :: String -> IO String
ask question = do
  putStr question
  hFlush stdout
  getLine

askRead :: Read a => String -> IO a
askRead question = do
  answer <- ask question
  case readMaybe answer of
    Just value -> return value
    Nothing    -> do
      putStrLn "Invalid value, try again."
      askRead question

askOptionalText :: String -> IO (Maybe String)
askOptionalText question = do
  answer <- ask question
  if null answer
    then return Nothing
    else return (Just answer)

askOptionalDate :: String -> IO (Maybe Day)
askOptionalDate question = do
  answer <- ask question
  if null answer
    then return Nothing
    else case readMaybe answer of
      Just day -> return (Just day)
      Nothing  -> do
        putStrLn "Invalid date, try again."
        askOptionalDate question

askDateTime :: String -> IO LocalTime
askDateTime question = do
  answer <- ask question
  if null answer
    then do
      now <- getZonedTime
      return (zonedTimeToLocalTime now)
    else case readMaybe answer of
      Just time -> return time
      Nothing   -> do
        putStrLn "Invalid date and time, try again."
        askDateTime question

safely :: IO () -> IO ()
safely action = catch action handler
  where
    handler :: SomeException -> IO ()
    handler e = putStrLn ("Error: " ++ show e)