{-# LANGUAGE OverloadedStrings #-}
module Installation (getInstallations) where

import Database.MySQL.Base
import Entity
import Types
import Values

instance Entity Installation where

  entityId = installationId

  -- expires_on can be NULL, so it is any value "e" turned into a Maybe Day.
  fromRow [MySQLInt32 i, MySQLInt32 s, MySQLInt32 c, MySQLDate d, e] =
    Installation (fromIntegral i) (fromIntegral s) (fromIntegral c) d (maybeDate e)
  fromRow row = error ("Unexpected installation row: " ++ show row)

  display i =
    show (installationId i) ++ ". software " ++ show (installationSoftwareId i) ++
    " on computer " ++ show (installationComputerId i) ++
    ", installed " ++ show (installedOn i) ++ ", expires " ++ expires
    where
      expires = case expiresOn i of
                  Just day -> show day
                  Nothing  -> "never"

  insert conn i = do
    _ <- execute conn "INSERT INTO installations (software_id, computer_id, installed_on, expires_on) VALUES (?, ?, ?, ?)" [
           sqlInt (installationSoftwareId i),
           sqlInt (installationComputerId i),
           MySQLDate (installedOn i),
           sqlMaybeDate (expiresOn i)
         ]
    return ()

  update conn i = do
    _ <- execute conn "UPDATE installations SET software_id = ?, computer_id = ?, installed_on = ?, expires_on = ? WHERE id = ?" [
           sqlInt (installationSoftwareId i),
           sqlInt (installationComputerId i),
           MySQLDate (installedOn i),
           sqlMaybeDate (expiresOn i),
           sqlInt (installationId i)
         ]
    return ()

getInstallations :: MySQLConn -> IO [Installation]
getInstallations conn = getAll conn "SELECT id, software_id, computer_id, installed_on, expires_on FROM installations"
