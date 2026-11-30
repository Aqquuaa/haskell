-- Values.hs
-- Small helpers for converting between Haskell values and database values.

module Values where

import Database.MySQL.Base (MySQLValue(..))
import qualified Data.Text as T
import Data.Time (Day)

-- Haskell -> database ---------------------------------------------------------

sqlText :: String -> MySQLValue
sqlText s = MySQLText (T.pack s)

sqlInt :: Int -> MySQLValue
sqlInt i = MySQLInt32 (fromIntegral i)

-- Nothing becomes NULL in the database.
sqlMaybeText :: Maybe String -> MySQLValue
sqlMaybeText Nothing  = MySQLNull
sqlMaybeText (Just s) = sqlText s

sqlMaybeDate :: Maybe Day -> MySQLValue
sqlMaybeDate Nothing  = MySQLNull
sqlMaybeDate (Just d) = MySQLDate d

-- Database -> Haskell ---------------------------------------------------------

-- NULL becomes Nothing.
maybeText :: MySQLValue -> Maybe String
maybeText (MySQLText t) = Just (T.unpack t)
maybeText _             = Nothing

maybeDate :: MySQLValue -> Maybe Day
maybeDate (MySQLDate d) = Just d
maybeDate _             = Nothing

-- Any database value as text (used by the statistics reports).
showCell :: MySQLValue -> String
showCell (MySQLText t)     = T.unpack t
showCell (MySQLInt32 i)    = show i
showCell (MySQLInt64 i)    = show i
showCell (MySQLDate d)     = show d
showCell (MySQLDateTime t) = show t
showCell MySQLNull         = "-"
showCell other             = show other
