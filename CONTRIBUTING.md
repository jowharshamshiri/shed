# Working on shed

| Folder | Holds |
|---|---|
| `rack.toml.wstemplate` | The can's name, toolchain, description and needs. Each commit writes `rack.toml` from it, with the commit's version: change this file, not `rack.toml` |
| `rack.toml` | The can's manifest. `rack lock` writes `MODULE.bazel` and `BUILD.bazel` from it |
| `src/`, `proofs/` | The can's source and its proofs |
| `conformance/` | NIST's vectors, pinned by hash, and the program that runs them |
| `tools/` | `bazel.sh`, which builds that program from this repository, and `mutants.sh` |

You need rack, the project tool of RattleRack, and its toolchain 0.3.58. Before a change is done:

```sh
rack lock && rack test        # every proof, and the tests
conformance/run.sh            # NIST's 1,886 cases
tools/mutants.sh /tmp/mutants # breaks the code, and checks that the tests notice
```

The can holds the first three rows, `README.md` and `LICENSE`: `rack can list` shows what is in it.

If you change what a function does, change the mutant in `tools/mutants.sh` that breaks it.
