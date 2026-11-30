module ReportsMenu (reportsMenu) where

import Database.MySQL.Base (MySQLConn)
import Reports
import Input

printReport :: IO [String] -> IO ()
printReport report = do
  reportLines <- report
  mapM_ putStrLn reportLines

reportsMenu :: MySQLConn -> IO ()
reportsMenu conn = do
  putStrLn ""
  putStrLn "--- Statistics ---"
  putStrLn "1 - Software popularity"
  putStrLn "2 - Launches per month"
  putStrLn "3 - Expired installations"
  putStrLn "4 - Installed software by computer"
  putStrLn "0 - Back"
  choice <- ask "> "
  case choice of
    "1" -> do safely (printReport (popularity conn))
              reportsMenu conn
    "2" -> do safely (printReport (launchesPerMonth conn))
              reportsMenu conn
    "3" -> do safely (printReport (expiredInstallations conn))
              reportsMenu conn
    "4" -> do safely (printReport (installedSoftware conn))
              reportsMenu conn
    "0" -> return ()
    _   -> do putStrLn "Unknown option."
              reportsMenu conn