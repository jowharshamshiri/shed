# Conformance

`run.sh` runs shed on NIST's byte-oriented SHA-2 vectors and fails if one gives another digest. It needs an installed
Rattle toolchain 0.27.376.

The files are the SHA-2 ones of
[shabytetestvectors.zip](https://csrc.nist.gov/CSRC/media/Projects/Cryptographic-Algorithm-Validation-Program/documents/shs/shabytetestvectors.zip)
of NIST's Cryptographic Algorithm Validation Program, unchanged. The archive's SHA-256 was
`929ef80b7b3418aca026643f6f248815913b60e01741a44bba9e118067f4c9b8` on 2026-12-24.

| Files in `nist/` | Version | Short | Long | Monte Carlo |
|---|---|---|---|---|
| `SHA224*.rsp` | CAVS 11.0, 2011-03; Monte Carlo CAVS 11.1, 2011-05 | 65 | 64 | 100 |
| `SHA256*.rsp` | CAVS 11.0, 2011-03; Monte Carlo CAVS 11.1, 2011-05 | 65 | 64 | 100 |
| `SHA384*.rsp` | CAVS 11.0, 2011-03; Monte Carlo CAVS 11.1, 2011-05 | 129 | 128 | 100 |
| `SHA512ShortMsg.rsp`, `SHA512LongMsg.rsp`, `SHA512Monte.rsp` | CAVS 11.0, 2011-03; Monte Carlo CAVS 11.1, 2011-05 | 129 | 128 | 100 |
| `SHA512_224*.rsp` | CAVS 21.1, 2017-07-10 | 129 | 128 | 100 |
| `SHA512_256*.rsp` | CAVS 21.1, 2017-07-10 | 129 | 128 | 100 |

That makes 1,886 cases. A Monte Carlo case is a checkpoint after 1,000 hashes, each of the three digests before it.
`nist/Readme.txt` is the archive's own.

`SHA256SUMS` pins each file. None of this folder is part of the can.

The National Institute of Standards and Technology (NIST), an agency of the Federal Government of the United States,
made these files. By 17 U.S.C. 105, works of its employees are not subject to copyright in the United States; they may be
elsewhere, and NIST then grants the right to use and distribute them. NIST provides them "AS IS" and makes no warranty of
any kind. [Its statement](https://www.nist.gov/open/license) has the full terms.
