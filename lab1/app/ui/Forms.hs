module Forms (
  userForm,
  computerForm,
  licenseForm,
  softwareForm,
  distributionForm,
  installationForm,
  usageLogForm
) where

import Types
import Input

userForm :: Int -> IO User
userForm i = do
  n <- ask "Name: "
  s <- ask "Surname: "
  d <- askRead "Department (Dep1, Dep2, Dep3, Dep4): "
  r <- askRead "Role (Student, Professor, Staff): "
  return (User i n s d r)

computerForm :: Int -> IO Computer
computerForm i = do
  c <- ask "Code (e.g. PC-0301-01): "
  d <- askRead "Department (Dep1, Dep2, Dep3, Dep4): "
  r <- ask "Room: "
  return (Computer i c d r)

licenseForm :: Int -> IO License
licenseForm i = do
  n <- ask "Name: "
  c <- ask "Conditions: "
  return (License i n c)

softwareForm :: Int -> IO Software
softwareForm i = do
  n <- ask "Name: "
  au <- ask "Author: "
  l <- askRead "License id: "
  a <- askOptionalText "Annotation (empty = none): "
  t <- ask "Type: "
  v <- ask "Version: "
  return (Software i n au l a t v)

distributionForm :: Int -> IO Distribution
distributionForm i = do
  s <- askRead "Software id: "
  l <- ask "Location (path or URL): "
  size <- askRead "Size in MB: "
  return (Distribution i s l size)

installationForm :: Int -> IO Installation
installationForm i = do
  s <- askRead "Software id: "
  c <- askRead "Computer id: "
  d <- askRead "Installed on (YYYY-MM-DD): "
  e <- askOptionalDate "Expires on (YYYY-MM-DD, empty = never): "
  return (Installation i s c d e)

usageLogForm :: Int -> IO UsageLog
usageLogForm i = do
  u <- askRead "User id: "
  inst <- askRead "Installation id: "
  t <- askDateTime "Used at (YYYY-MM-DD HH:MM:SS, empty = now): "
  return (UsageLog i u inst t)