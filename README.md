# Idris JVM Automated FFI Sample

A Maven project that calls Java from Idris without writing a single `%foreign` declaration.
The classes to import are listed once, in the package file:

```
jvmimports = "org/apache/commons/lang3/StringUtils, java/util/ArrayList, java/util/HashMap"
```

At build time the compiler reflects those classes off the project classpath, generates typed
Idris binding modules (one per Java package), compiles them under `build/jvm-ffi`, and the
program simply writes `import Org.Apache.Commons.Lang3` and `import Java.Util`.

## Run

```sh
mvn compile      # generates the bindings, compiles src/Main.idr, copies classes to target/
mvn idris:run    # runs the program on the project's runtime classpath
```

Expected output:

```
Idris on the jvm
a dependently typed l...
*****idris*****
sorted first: apple
3
apple: 3
durian: not stocked
```

Nothing is written into `src/`; the generated sources are under `build/jvm-ffi/src` (look at
`build/jvm-ffi/src/Org/Apache/Commons/Lang3.idr` to see what a binding looks like). Only the
members referenced from `src/` are generated, so the module stays small.

## What the program demonstrates

| Line in `src/Main.idr` | Feature |
|---|---|
| `StringUtils.capitalize` | static method of a library class; `java.lang.String` is Idris `String` |
| `StringUtils.Center3.center` | Java overloads keep one name; extra overloads live in `<Member><arity>` sub-namespaces |
| `ArrayList.get xs 0 : IO String` | Java generics become Idris type parameters, no casts |
| `ArrayList.sort xs (\a, b => ...)` | an Idris function is passed where Java wants a `Comparator` |
| `HashMap.get : ... -> IO (Maybe v)` | methods known to return `null` are typed as `Maybe` |

## Finding members before you write code

The generator only emits what the source references, so to discover a class's API first:

```sh
idris2 --jvm-classpath ~/.m2/repository/org/apache/commons/commons-lang3/3.18.0/commons-lang3-3.18.0.jar \
       --jvm-ffi-list org/apache/commons/lang3/StringUtils
```

## Without Maven

The same package file builds standalone if it says where the jar is:

```
jvmclasspath = "lib/commons-lang3-3.18.0.jar"
```

then `idris2 --build auto-ffi-sample.ipkg` and run with the jar on the runtime classpath:
`IDRIS2_JVM_CLASSPATH=lib/commons-lang3-3.18.0.jar ./build/exec/auto-ffi-sample`.

## Requirements

Java 21 or later and Maven 3.9 or later. The build uses Idris JVM 0.8.8 and `idris-maven-plugin`
0.1.0, both from Maven Central, so no Idris compiler has to be installed. To point at a locally built compiler instead:

```sh
mvn -Didris.executable=/path/to/idris-jvm/build/exec/idris2 compile
```
