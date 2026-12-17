# Zebra Puzzle Using Alloy

https://en.wikipedia.org/wiki/Zebra_Puzzle

Some versions of this puzzle are known as Einstein's Puzzle.

A simplified version is [available on brainzilla](https://www.brainzilla.com/logic/logic-grid/superheroes/).

## Working with the models

From the project directory, use GNU Make (including macOS Make 3.81), Java 17
or newer, and `curl` for the initial download. Java 25 LTS is recommended for
new installations. The terminal workflow requires no particular editor,
coding assistant, development container, or global Alloy installation. The
Makefile defaults to Alloy 6.2.0 and the `zebra` model.

```sh
make                                  # Show all targets and options
make setup                            # Download the pinned Analyzer JAR
make doctor                           # Check Java and the JAR without downloading
make list-models                      # Show the runnable models
make syntax                           # Parse and type-check without solving
make commands MODEL=superheroes       # List commands and their indexes
make run MODEL=superheroes COMMAND=0  # Run one command and display results
make check-all                        # Execute every command in both models
make gui MODEL=zebra                   # Open the Analyzer (requires a desktop)
make clean                            # Remove results, keeping the JAR
```

`make check MODEL=superheroes` executes all commands for just that model.
`COMMAND` accepts a zero-based index or a named command such as `showPuzzle`.
Use the index for automatically named commands. Use `REPEAT=3` to request up to three solutions per
command and `FORMAT=text`, `table`, `json`, `xml`, or `none` to choose the output
format. Each analysis prints its output directory under `.build/`, where Alloy
stores `receipt.json` and any exported solutions. For offline use, pass
`ALLOY_JAR=/path/to/alloy.jar` to use an existing distribution JAR.

### Reading the results

| Alloy command | SAT | UNSAT |
| --- | --- | --- |
| `run` | An instance was found | No instance was found within the scope |
| `check` | A counterexample was found | No counterexample was found within the scope |

`make check` and `make check-all` use the Analyzer's exit status. SAT and UNSAT
are not build failures on their own. Add `expect 1` when a command should find
an instance, or `expect 0` when it should find none (for example, no
counterexample to an assertion). An explicit expectation mismatch fails the
Make target. `check-all` still attempts the remaining models.

The current models are stubs: they generate objects in the puzzle sizes but do
not encode the clues or declare expected outcomes yet.

### Continuous integration

GitHub Actions runs the Alloy checks on pushes and pull requests, or on manual
dispatch. The same checks run independently on Temurin 17 (the supported
minimum) and Temurin 25 (the recommended LTS). To reproduce the checks locally,
select the Java version you want to test and run:

```sh
make setup && make doctor && make syntax && make check-all
```

On failure, any available receipts and solutions from `.build/` are uploaded
to the workflow run as `alloy-diagnostics-java-17` or
`alloy-diagnostics-java-25`, depending on which job failed.
