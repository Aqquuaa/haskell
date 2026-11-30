# Lab 2

Variant 4. Computing a definite integral with precision eps using parallel threads.

The interval [A, B] is split into equal parts, one per thread (`forkIO`), and each thread uses the trapezoid rule on its part. The number of strips is doubled until two results differ by less than eps.

The program uses f(x) = sin x, so the answer can be checked against cos A - cos B. To use another function, change `f` in `Integral.hs`.

## Running

```
ghc -O2 -threaded Main.hs
.\Main.exe
```

It asks for A, B, eps and the number of cores, then prints the result and the time for 1, 2, 4 and 8 threads.

Use a wide interval (for example 0 to 100, eps = 1e-12) to see a difference in time.
