module Entity (Entity(..), getAll) where

import Database.MySQL.Base
import qualified System.IO.Streams as Streams

class Entity a where
  entityId :: a -> Int
  fromRow  :: [MySQLValue] -> a         -- db row  -> Haskell record
  display  :: a -> String
  insert   :: MySQLConn -> a -> IO ()
  update   :: MySQLConn -> a -> IO ()

getAll :: Entity a => MySQLConn -> Query -> IO [a]
getAll conn sql = do
  (_, rowStream) <- query_ conn sql
  rows <- Streams.toList rowStream
  return (map fromRow rows)
