{-# LANGUAGE OverloadedStrings #-}
module License (getLicenses) where

import Database.MySQL.Base
import qualified Data.Text as T
import Entity
import Types

instance Entity License where

  fromRow [MySQLInt32 i, MySQLText n, MySQLText c] =
    License (fromIntegral i) (T.unpack n) (T.unpack c)
  fromRow row = error ("Unexpected license row: " ++ show row)

  display l =
    show (licenseId l) ++ ". " ++ licenseName l ++ " - " ++ licenseConditions l

  insert conn l = do
    _ <- execute conn "INSERT INTO licenses (name, conditions) VALUES (?, ?)" [
           MySQLText (T.pack (licenseName l)),
           MySQLText (T.pack (licenseConditions l))
         ]
    return ()

  update conn l = do
    _ <- execute conn "UPDATE licenses SET name = ?, conditions = ? WHERE id = ?" [
           MySQLText (T.pack (licenseName l)),
           MySQLText (T.pack (licenseConditions l)),
           MySQLInt32 (fromIntegral (licenseId l))
         ]
    return ()

getLicenses :: MySQLConn -> IO [License]
getLicenses conn = getAll conn "SELECT id, name, conditions FROM licenses"