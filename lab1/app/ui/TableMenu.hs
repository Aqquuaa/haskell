
module TableMenu (tableMenu) where

import Database.MySQL.Base (MySQLConn)
import Entity
import Input

showAll :: Entity a => MySQLConn -> (MySQLConn -> IO [a]) -> IO ()
showAll conn getRows = do
  rows <- getRows conn
  mapM_ (putStrLn . display) rows

addNew :: Entity a => MySQLConn -> (Int -> IO a) -> IO ()
addNew conn form = do
  record <- form 0
  insert conn record
  putStrLn "Added."

editExisting :: Entity a => MySQLConn -> (MySQLConn -> IO [a]) -> (Int -> IO a) -> IO ()
editExisting conn getRows form = do
  i <- askRead "Id to edit: "
  rows <- getRows conn
  case filter (\row -> entityId row == i) rows of
    []          -> putStrLn "There is no record with this id."
    (current:_) -> do
      putStrLn ("Current: " ++ display current)
      record <- form i
      update conn record
      putStrLn "Updated."

tableMenu :: Entity a => MySQLConn -> String -> (MySQLConn -> IO [a]) -> (Int -> IO a) -> IO ()
tableMenu conn title getRows form = do
  putStrLn ""
  putStrLn ("--- " ++ title ++ " ---")
  putStrLn "1 - Show all"
  putStrLn "2 - Add"
  putStrLn "3 - Edit"
  putStrLn "0 - Back"
  choice <- ask "> "
  case choice of
    "1" -> do safely (showAll conn getRows)
              again
    "2" -> do safely (addNew conn form)
              again
    "3" -> do safely (editExisting conn getRows form)
              again
    "0" -> return ()
    _   -> do putStrLn "Unknown option."
              again
  where
    again = tableMenu conn title getRows form