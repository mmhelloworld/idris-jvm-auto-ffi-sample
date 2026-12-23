module Main

-- Both modules are generated at build time from the classes named in auto-ffi-sample.ipkg.
import Org.Apache.Commons.Lang3
import Java.Util

main : IO ()
main = do
  -- Static methods on a library class: Java String maps to Idris String directly.
  putStrLn !(StringUtils.capitalize "idris on the jvm")
  putStrLn !(StringUtils.abbreviate "a dependently typed language for the jvm" 24)

  -- Java overloads keep one name. The first overload is the bare `center`; the others live
  -- in predictable sub-namespaces named <Member><arity>: Center3 pads with a Char.
  putStrLn !(StringUtils.Center3.center "idris" 15 '*')

  -- Generics survive: an ArrayList String yields String back from `get`, no casts.
  xs <- the (IO (ArrayList String)) ArrayList.new
  for_ ["pear", "apple", "fig"] $ \fruit => ArrayList.add xs fruit
  -- An Idris function where Java expects a Comparator: bridged through java.util.function.
  ArrayList.sort xs (\a, b => if a < b then -1 else if a > b then 1 else 0)
  first <- ArrayList.get xs 0
  putStrLn ("sorted first: " ++ first)
  printLn !(ArrayList.size xs)

  -- Null-safety: methods known to return null come back as Maybe, so a miss is a value.
  stock <- the (IO (HashMap String Int)) HashMap.new
  _ <- HashMap.put stock "apple" 3
  Just n <- HashMap.get stock "apple"
    | Nothing => putStrLn "apple: missing"
  putStrLn ("apple: " ++ show n)
  Nothing <- HashMap.get stock "durian"
    | Just _ => putStrLn "durian: unexpected"
  putStrLn "durian: not stocked"
