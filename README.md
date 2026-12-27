# shed

The SHA-2 hash functions (FIPS 180-4) for Rattle programs: SHA-224, SHA-256, SHA-384, SHA-512, SHA-512/224 and
SHA-512/256, of a whole input or of one that arrives in pieces.

```rattle
use std::fs::File;
use std::io::Read;

/// Whether the file at `path` has the SHA-256 digest that its publisher gives.
#[unconfined]
fn is_intact(path: &str, expected: &[u8; 32]) -> std::io::Result<bool> {
    let mut file = File::open(path)?;
    let mut hasher = shed::Sha256::new();
    let mut buffer = [0; 65536];
    loop {
        let count = file.read(&mut buffer)?;
        if count == 0 {
            return Ok(hasher.finish() == *expected);
        }
        hasher.update(&buffer[..count]);
    }
}
```

## Interface

```rattle
pub fn sha224(data: &[u8]) -> [u8; 28];
pub fn sha256(data: &[u8]) -> [u8; 32];
pub fn sha384(data: &[u8]) -> [u8; 48];
pub fn sha512(data: &[u8]) -> [u8; 64];
pub fn sha512_224(data: &[u8]) -> [u8; 28];
pub fn sha512_256(data: &[u8]) -> [u8; 32];

#[derive(Clone, Drop)]
pub struct Sha256 { /* private */ }      // and Sha224, Sha384, Sha512, Sha512_224, Sha512_256

impl Sha256 {
    pub fn new() -> Sha256;
    pub fn update(&mut self, data: &[u8]);
    pub fn finish(self) -> [u8; 32];
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Algorithm { Sha224, Sha256, Sha384, Sha512, Sha512_224, Sha512_256 }

impl Algorithm {
    pub fn output_len(self) -> usize;
    pub fn digest(self, data: &[u8]) -> Vec<u8>;
}
```

## What each does

- `sha256` and its five siblings return the digest of the whole of `data`.
- `Sha256` and its siblings take the input in pieces, split anywhere: `update` adds a piece, and `finish` gives the
  digest. A clone goes on by itself, so that a common start is hashed once.
- `Algorithm` is for a function that is chosen at run time. `digest` returns `output_len()` bytes.

There are no errors: every input has a digest.

## Limits

None on length. The time is linear. Between pieces a hasher holds at most one block, of 64 or 128 bytes, and only
`Algorithm::digest` allocates: the digest it returns.

FIPS 180-4 defines SHA-224 and SHA-256 for messages shorter than 2^64 bits, and the others for messages shorter than
2^128 bits. shed counts bytes modulo 2^64, so its digests are the standard's for messages shorter than 2^61 bytes in the
first two, and than 2^64 bytes in the others.

## What is proved

`rack build` checks these claims, with Rattle toolchain 0.27.376.

| | Claim |
|---|---|
| Every function and method | **Total**: it ends and never panics, for every input. That does not cover running out of memory or stack. |
| Every index, shift and sum in them | **In bounds.** |
| Every function and method | Does nothing beside giving its result but **allocate** (`specs/Allows.antt`): no file, clock or device. A crate that proves such a limit of itself can call them. |

**Only tested:** the digests themselves. No proof says that they are the standard's, or that they do not depend on how
the input is split. The tests are:

- NIST's byte-oriented vectors of its Cryptographic Algorithm Validation Program, in the repository's `conformance/`:
  the short messages, the long messages and the Monte Carlo test of each function, 1,886 cases in all. Each message is
  hashed whole, and in pieces one byte shorter than a block, of a block, and one byte longer.
- In `src/tests.rt`, the standard's examples, messages that end just before, on and just after the edges of a block and
  of its padding, and every way to cut such messages in three at those edges.

Rattle is experimental research software: a proof is checked by that toolchain, under the assumptions that the
toolchain's proof report states. A program built with proofs off has only the tests.

## Standard

FIPS 180-4, August 2015, for messages of whole bytes. SHA-512/t is there for the two lengths that the standard approves,
224 and 256.

## What it does not do

- **It does not store passwords.** These functions are fast, and a password's hash has to be slow: use one made for that.
- **It is not a keyed hash.** Do not authenticate a message by hashing a key and the message together: that is what HMAC
  is for, and shed has none.
- **It promises nothing about timing.** SHA-2's steps do not branch on the data, but no proof says that of the machine
  code. Comparing two digests with `==` may take a time that depends on them.
- It does not have SHA-1 or SHA-3, and takes no message that ends inside a byte.
- It reads no file and no socket: read yourself, and `update` with what you read.

## Licence

Apache-2.0. The repository's `conformance/nist/` holds test data published by NIST, an agency of the United States
government. It is no part of this can.
