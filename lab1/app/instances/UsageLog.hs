{-# LANGUAGE OverloadedStrings #-}
module UsageLog (getUsageLogs) where

import Database.MySQL.Base
import Entity
import Types
import Values

instance Entity UsageLog where

  entityId = usageLogId

  fromRow [MySQLInt32 i, MySQLInt32 u, MySQLInt32 inst, MySQLDateTime t] =
    UsageLog (fromIntegral i) (fromIntegral u) (fromIntegral inst) t
  fromRow row = error ("Unexpected usage log row: " ++ show row)

  display l =
    show (usageLogId l) ++ ". user " ++ show (usageLogUserId l) ++
    " used installation " ++ show (usageLogInstallationId l) ++
    " at " ++ show (usedAt l)

  insert conn l = do
    _ <- execute conn "INSERT INTO usage_logs (user_id, installation_id, used_at) VALUES (?, ?, ?)" [
           sqlInt (usageLogUserId l),
           sqlInt (usageLogInstallationId l),
           MySQLDateTime (usedAt l)
         ]
    return ()

  update conn l = do
    _ <- execute conn "UPDATE usage_logs SET user_id = ?, installation_id = ?, used_at = ? WHERE id = ?" [
           sqlInt (usageLogUserId l),
           sqlInt (usageLogInstallationId l),
           MySQLDateTime (usedAt l),
           sqlInt (usageLogId l)
         ]
    return ()

getUsageLogs :: MySQLConn -> IO [UsageLog]
getUsageLogs conn = getAll conn "SELECT id, user_id, installation_id, used_at FROM usage_logs ORDER BY used_at"
