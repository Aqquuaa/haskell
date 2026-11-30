{-# LANGUAGE OverloadedStrings #-}
module Computer (getComputers) where

import Database.MySQL.Base
import qualified Data.Text as T
import Entity
import Types
import Values

instance Entity Computer where

  entityId = computerId

  fromRow [MySQLInt32 i, MySQLText c, MySQLText d, MySQLText r] =
    Computer (fromIntegral i) (T.unpack c) (read (T.unpack d)) (T.unpack r)
  fromRow row = error ("Unexpected computer row: " ++ show row)

  display c =
    show (computerId c) ++ ". " ++ computerCode c ++
    ", room " ++ computerRoom c ++ ", " ++ show (computerDepartment c)

  insert conn c = do
    _ <- execute conn "INSERT INTO computers (code, department, room) VALUES (?, ?, ?)" [
           sqlText (computerCode c),
           sqlText (show (computerDepartment c)),
           sqlText (computerRoom c)
         ]
    return ()

  update conn c = do
    _ <- execute conn "UPDATE computers SET code = ?, department = ?, room = ? WHERE id = ?" [
           sqlText (computerCode c),
           sqlText (show (computerDepartment c)),
           sqlText (computerRoom c),
           sqlInt (computerId c)
         ]
    return ()

getComputers :: MySQLConn -> IO [Computer]
getComputers conn = getAll conn "SELECT id, code, department, room FROM computers"
