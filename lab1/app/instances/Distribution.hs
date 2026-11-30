{-# LANGUAGE OverloadedStrings #-}
module Distribution (getDistributions) where

import Database.MySQL.Base
import qualified Data.Text as T
import Entity
import Types
import Values

instance Entity Distribution where

  entityId = distributionId

  fromRow [MySQLInt32 i, MySQLInt32 s, MySQLText l, MySQLInt32 size] =
    Distribution (fromIntegral i) (fromIntegral s) (T.unpack l) (fromIntegral size)
  fromRow row = error ("Unexpected distribution row: " ++ show row)

  display d =
    show (distributionId d) ++ ". software " ++ show (distributionSoftwareId d) ++
    ": " ++ distributionLocation d ++ " (" ++ show (distributionSizeMb d) ++ " MB)"

  insert conn d = do
    _ <- execute conn "INSERT INTO distributions (software_id, location, size_mb) VALUES (?, ?, ?)" [
           sqlInt (distributionSoftwareId d),
           sqlText (distributionLocation d),
           sqlInt (distributionSizeMb d)
         ]
    return ()

  update conn d = do
    _ <- execute conn "UPDATE distributions SET software_id = ?, location = ?, size_mb = ? WHERE id = ?" [
           sqlInt (distributionSoftwareId d),
           sqlText (distributionLocation d),
           sqlInt (distributionSizeMb d),
           sqlInt (distributionId d)
         ]
    return ()

getDistributions :: MySQLConn -> IO [Distribution]
getDistributions conn = getAll conn "SELECT id, software_id, location, size_mb FROM distributions"
