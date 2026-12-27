# Working on shed

| Folder | Holds |
|---|---|
| `rack.toml.wstemplate` | The can's name, toolchain, description and needs. Each commit writes `rack.toml` from it, with the commit's version: change this file, not `rack.toml` |
| `rack.toml` | The can's manifest. `rack lock` writes `MODULE.bazel` and `BUILD.bazel` from it |
| `src/`, `specs/`, `proofs/` | The can's source, what its functions may do, and their proofs |
| `conformance/` | NIST's vectors, pinned by hash, and the program that runs them |
| `limits/` | A crate that proves that it only allocates, and calls all of shed |
| `tools/` | `bazel.sh`, which builds that program from this repository, and `mutants.sh` |

You need rack, the project tool of RattleRack, and its toolchain 0.27.376. Before a change is done:

```sh
rack lock && rack test        # every proof, and the tests
conformance/run.sh            # NIST's 1,886 cases
(cd limits && ../tools/bazel.sh build //:limits)   # callers can prove their limits
tools/mutants.sh /tmp/mutants # breaks the code, and checks that the tests notice
```

The can holds the first three rows, `README.md` and `LICENSE`: `rack can list` shows what is in it.

If you change what a function does, change the mutant in `tools/mutants.sh` that breaks it. If you add a public function, call it in `limits/src/lib.rt`:
the can's own proofs pass even if its callers cannot prove what they do.
