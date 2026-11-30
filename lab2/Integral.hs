module Integral (integrate) where

import Control.Concurrent (forkIO)
import Control.Concurrent.MVar (newEmptyMVar, putMVar, takeMVar, MVar)

--actual function to integrate
f :: Double -> Double
f x = sin x
--actual function to integrate


trapezoid :: Double -> Double -> Int -> Double
trapezoid a b n = h * (f a / 2 + middle + f b / 2)
  where
    h      = (b - a) / fromIntegral n
    middle = sum (map f [a + fromIntegral i * h | i <- [1 .. n - 1]])

parallelTrapezoid :: Int -> Double -> Double -> Int -> IO Double
parallelTrapezoid k a b m = do
  boxes   <- mapM startThread [0 .. k - 1]
  results <- mapM takeMVar boxes
  return $! sum results
  where
    width = (b - a) / fromIntegral k

    startThread :: Int -> IO (MVar Double)
    startThread i = do
      box <- newEmptyMVar
      let left  = a + fromIntegral i * width
          right = left + width
      _ <- forkIO (putMVar box $! trapezoid left right m)
      return box

integrate :: Int -> Double -> Double -> Double -> IO (Double, Int)
integrate k a b eps = do
  first <- parallelTrapezoid k a b 1
  loop 1 first
  where
    loop m old = do
      new <- parallelTrapezoid k a b (2 * m)
      let strips = 2 * m * k
      if abs (new - old) < eps || strips > 100000000
        then return (new, strips)
        else loop (2 * m) new
