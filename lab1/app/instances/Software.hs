{-# LANGUAGE OverloadedStrings #-}
module Software (getSoftware) where

import Database.MySQL.Base
import qualified Data.Text as T
import Entity
import Types
import Values

instance Entity Software where

  entityId = softwareId

  fromRow [MySQLInt32 i, MySQLText n, MySQLText au, MySQLInt32 l, a, MySQLText t, MySQLText v] =
    Software (fromIntegral i) (T.unpack n) (T.unpack au) (fromIntegral l)
             (maybeText a) (T.unpack t) (T.unpack v)
  fromRow row = error ("Unexpected software row: " ++ show row)

  display s =
    show (softwareId s) ++ ". " ++ softwareName s ++ " " ++ softwareVersion s ++
    " (" ++ softwareType s ++ ") by " ++ softwareAuthor s ++
    ", license " ++ show (softwareLicenseId s) ++ note
    where
      note = case softwareAnnotation s of
               Just text -> " - " ++ text
               Nothing   -> ""

  insert conn s = do
    _ <- execute conn "INSERT INTO software (name, author, license_id, annotation, type, version) VALUES (?, ?, ?, ?, ?, ?)" [
           sqlText (softwareName s),
           sqlText (softwareAuthor s),
           sqlInt (softwareLicenseId s),
           sqlMaybeText (softwareAnnotation s),
           sqlText (softwareType s),
           sqlText (softwareVersion s)
         ]
    return ()

  update conn s = do
    _ <- execute conn "UPDATE software SET name = ?, author = ?, license_id = ?, annotation = ?, type = ?, version = ? WHERE id = ?" [
           sqlText (softwareName s),
           sqlText (softwareAuthor s),
           sqlInt (softwareLicenseId s),
           sqlMaybeText (softwareAnnotation s),
           sqlText (softwareType s),
           sqlText (softwareVersion s),
           sqlInt (softwareId s)
         ]
    return ()

getSoftware :: MySQLConn -> IO [Software]
getSoftware conn = getAll conn "SELECT id, name, author, license_id, annotation, type, version FROM software"
