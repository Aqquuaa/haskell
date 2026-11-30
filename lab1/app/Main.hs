{-# LANGUAGE OverloadedStrings #-}
module Main (main) where

import Database.MySQL.Base
import UI (menu)

main :: IO ()
main = do
  conn <- connect defaultConnectInfo {
            ciUser     = "root",
            ciPassword = "root",
            ciDatabase = "faculty_software"
          }
  menu conn
  close conn