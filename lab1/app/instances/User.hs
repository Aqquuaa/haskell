{-# LANGUAGE OverloadedStrings #-}
module User (getUsers) where

import Database.MySQL.Base
import qualified Data.Text as T
import Entity
import Types
import Values

instance Entity User where

  entityId = userId

  -- The ENUM columns arrive as text ("Dep1") and read turns that text into our Department and Role values
  fromRow [MySQLInt32 i, MySQLText n, MySQLText s, MySQLText d, MySQLText r] =
    User (fromIntegral i) (T.unpack n) (T.unpack s) (read (T.unpack d)) (read (T.unpack r))
  fromRow row = error ("Unexpected user row: " ++ show row)

  display u =
    show (userId u) ++ ". " ++ userName u ++ " " ++ userSurname u ++
    " - " ++ show (userRole u) ++ ", " ++ show (userDepartment u)

  -- show turns Dep1 into "Dep1"
  insert conn u = do
    _ <- execute conn "INSERT INTO users (name, surname, department, role) VALUES (?, ?, ?, ?)" [
           sqlText (userName u),
           sqlText (userSurname u),
           sqlText (show (userDepartment u)),
           sqlText (show (userRole u))
         ]
    return ()

  update conn u = do
    _ <- execute conn "UPDATE users SET name = ?, surname = ?, department = ?, role = ? WHERE id = ?" [
           sqlText (userName u),
           sqlText (userSurname u),
           sqlText (show (userDepartment u)),
           sqlText (show (userRole u)),
           sqlInt (userId u)
         ]
    return ()

getUsers :: MySQLConn -> IO [User]
getUsers conn = getAll conn "SELECT id, name, surname, department, role FROM users"
