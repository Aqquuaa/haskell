matrix :: [[Int]]
matrix =
  [ 
    [5, 3, 9, 1, 7, 2, 8],
    [1, 8, 4, 6, 3, 9, 5],
    [7, 2, 6, 9, 1, 4, 3],
    [3, 9, 2, 5, 8, 6, 1],
    [9, 4, 7, 2, 6, 1, 7],
    [2, 6, 1, 8, 4, 7, 9],
    [4, 1, 5, 3, 9, 5, 2]
  ]

-- вставка значення у відсортований список
insertSorted :: Int -> [Int] -> [Int]
insertSorted value [] = [value]
insertSorted value (first:rest)
  | value <= first = value : first : rest
  | otherwise      = first : insertSorted value rest

-- сортування вставками за зростанням
insertionSort :: [Int] -> [Int]
insertionSort []           = []
insertionSort (first:rest) = insertSorted first (insertionSort rest)

-- прохід по стовпчику: повертає (індекс максимуму, індекс мінімуму)
-- спочатку max і min = перший елемент, їхні індекси = 0
findMaxMin :: [Int] -> (Int, Int)
findMaxMin (first:rest) = scan rest 1 first 0 first 0
  where
    -- scan залишок поточнийІндекс maxValue maxIndex minValue minIndex
    scan [] _ _ maxIndex _ minIndex = (maxIndex, minIndex)
    scan (current:others) index maxValue maxIndex minValue minIndex
      | current > maxValue = scan others (index + 1) current  index    minValue minIndex  -- новий максимум
      | current < minValue = scan others (index + 1) maxValue maxIndex current  index     -- новий мінімум
      | otherwise          = scan others (index + 1) maxValue maxIndex minValue minIndex  -- нічого не змінюємо

-- обробка одного стовпчика
processColumn :: [Int] -> [Int]
processColumn column
  | abs (maxIndex - minIndex) >= 2 = before ++ insertionSort middle ++ after
  | otherwise                      = column   -- між max і min немає елементів
  where
    (maxIndex, minIndex) = findMaxMin column
    startIndex = min maxIndex minIndex
    endIndex   = max maxIndex minIndex
    before = take (startIndex + 1) column                                 -- до першого з них включно
    middle = take (endIndex - startIndex - 1) (drop (startIndex + 1) column) -- елементи між max і min
    after  = drop endIndex column                                         -- від другого включно

-- стовпчик матриці з номером colIndex
getColumn :: Int -> [[Int]] -> [Int]
getColumn colIndex rows = [row !! colIndex | row <- rows]

-- обробляємо всі стовпчики і збираємо нову матрицю
processMatrix :: [[Int]] -> [[Int]]
processMatrix rows =
  [ [ (processedColumns !! colIndex) !! rowIndex | colIndex <- [0..6] ] | rowIndex <- [0..6] ]
  where
    processedColumns = [ processColumn (getColumn colIndex rows) | colIndex <- [0..6] ]

printMatrix :: [[Int]] -> IO ()
printMatrix rows = mapM_ (\row -> putStrLn (unwords (map show row))) rows

main :: IO ()
main = do
  putStrLn "Початковий масив:"
  printMatrix matrix
  putStrLn "Результат:"
  printMatrix (processMatrix matrix)