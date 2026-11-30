module Types where

import Data.Time (Day, LocalTime)

data Department = Dep1 | Dep2 | Dep3 | Dep4
  deriving (Show, Read, Eq)

data Role = Student | Professor | Staff
  deriving (Show, Read, Eq)

data User = User {
  userId         :: Int,
  userName       :: String,
  userSurname    :: String,
  userDepartment :: Department,
  userRole       :: Role
} deriving Show

data Computer = Computer {
  computerId         :: Int,
  computerCode       :: String,
  computerDepartment :: Department,
  computerRoom       :: String
} deriving Show

data License = License {
  licenseId         :: Int,
  licenseName       :: String,
  licenseConditions :: String
} deriving Show

data Software = Software {
  softwareId         :: Int,
  softwareName       :: String,
  softwareAuthor     :: String,
  softwareLicenseId  :: Int,
  softwareAnnotation :: Maybe String,
  softwareType       :: String,
  softwareVersion    :: String
} deriving Show

data Distribution = Distribution {
  distributionId         :: Int,
  distributionSoftwareId :: Int,
  distributionLocation   :: String,
  distributionSizeMb     :: Int
} deriving Show

data Installation = Installation {
  installationId         :: Int,
  installationSoftwareId :: Int,
  installationComputerId :: Int,
  installedOn            :: Day,
  expiresOn              :: Maybe Day
} deriving Show

data UsageLog = UsageLog {
  usageLogId             :: Int,
  usageLogUserId         :: Int,
  usageLogInstallationId :: Int,
  usedAt                 :: LocalTime
} deriving Show