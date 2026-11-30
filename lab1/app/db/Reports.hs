{-# LANGUAGE OverloadedStrings #-}
module Reports (popularity, launchesPerMonth, expiredInstallations, installedSoftware) where

import Data.List (intercalate, transpose)
import Database.MySQL.Base
import qualified System.IO.Streams as Streams
import Values

runReport :: MySQLConn -> [String] -> Query -> IO [String]
runReport conn header sql = do
  (_, rowStream) <- query_ conn sql
  rows <- Streams.toList rowStream
  return (formatTable header (map (map showCell) rows))


-- Turn rows of cells into lines with aligned columns:
--   Software           | Users | Launches
--   -------------------+-------+---------
--   Visual Studio Code | 3     | 5
formatTable :: [String] -> [[String]] -> [String]
formatTable header rows =
  formatRow header : separator : map formatRow rows
  where
    -- The width of each column = its longest cell (the header included).
    widths = map (maximum . map length) (transpose (header : rows))

    -- Add spaces to the end of a cell until it is as wide as its column.
    pad width cell = cell ++ replicate (width - length cell) ' '

    formatRow row = intercalate " | " (zipWith pad widths row)

    dashes width = replicate width '-'
    separator = intercalate "-+-" (map dashes widths)

-- How many different users launched each program, and how many times
popularity :: MySQLConn -> IO [String]
popularity conn = runReport conn ["Software", "Users", "Launches"]
  "SELECT s.name, COUNT(DISTINCT u.user_id), COUNT(u.id) \
  \FROM software s \
  \LEFT JOIN installations i ON i.software_id = s.id \
  \LEFT JOIN usage_logs u ON u.installation_id = i.id \
  \GROUP BY s.id, s.name \
  \ORDER BY 2 DESC, 3 DESC"

-- How many times each program was launched, month by month
launchesPerMonth :: MySQLConn -> IO [String]
launchesPerMonth conn = runReport conn ["Month", "Software", "Launches"]
  "SELECT DATE_FORMAT(u.used_at, '%Y-%m') AS month, s.name, COUNT(*) \
  \FROM usage_logs u \
  \JOIN installations i ON i.id = u.installation_id \
  \JOIN software s ON s.id = i.software_id \
  \GROUP BY month, s.name \
  \ORDER BY month, 3 DESC"

-- Installations whose usage period has already ended
expiredInstallations :: MySQLConn -> IO [String]
expiredInstallations conn = runReport conn ["Software", "Computer", "Room", "Expired on"]
  "SELECT s.name, c.code, c.room, i.expires_on \
  \FROM installations i \
  \JOIN software s ON s.id = i.software_id \
  \JOIN computers c ON c.id = i.computer_id \
  \WHERE i.expires_on < CURDATE() \
  \ORDER BY i.expires_on"

-- Which software is installed on which computer (with names instead of ids)
installedSoftware :: MySQLConn -> IO [String]
installedSoftware conn = runReport conn ["Computer", "Room", "Software", "Version", "Installed", "Expires"]
  "SELECT c.code, c.room, s.name, s.version, i.installed_on, i.expires_on \
  \FROM installations i \
  \JOIN software s ON s.id = i.software_id \
  \JOIN computers c ON c.id = i.computer_id \
  \ORDER BY c.code, s.name"