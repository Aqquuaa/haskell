module UI (menu) where

import Database.MySQL.Base (MySQLConn)
import User
import Computer
import License
import Software
import Distribution
import Installation
import UsageLog
import Forms
import TableMenu
import ReportsMenu
import Input

menu :: MySQLConn -> IO ()
menu conn = do
  putStrLn ""
  putStrLn "=== Software on the faculty network ==="
  putStrLn "1 - Users"
  putStrLn "2 - Computers"
  putStrLn "3 - Licenses"
  putStrLn "4 - Software"
  putStrLn "5 - Distributions"
  putStrLn "6 - Installations"
  putStrLn "7 - Usage logs"
  putStrLn "8 - Statistics"
  putStrLn "0 - Exit"
  choice <- ask "> "
  case choice of
    "1" -> do tableMenu conn "Users" getUsers userForm
              menu conn
    "2" -> do tableMenu conn "Computers" getComputers computerForm
              menu conn
    "3" -> do tableMenu conn "Licenses" getLicenses licenseForm
              menu conn
    "4" -> do tableMenu conn "Software" getSoftware softwareForm
              menu conn
    "5" -> do tableMenu conn "Distributions" getDistributions distributionForm
              menu conn
    "6" -> do tableMenu conn "Installations" getInstallations installationForm
              menu conn
    "7" -> do tableMenu conn "Usage logs" getUsageLogs usageLogForm
              menu conn
    "8" -> do reportsMenu conn
              menu conn
    "0" -> return ()
    _   -> do putStrLn "Unknown option."
              menu conn