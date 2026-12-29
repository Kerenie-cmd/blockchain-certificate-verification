# Blockchain-Based Academic Certificate Verification System

A short Solidity 0.8.20 smart contract that registers **fictional** academic certificates by storing a certificate ID, a SHA-256 document hash and a fictional student reference, prevents duplicate IDs, and verifies whether a submitted hash matches the registered record. Tested and deployed on the **Remix VM** (simulated blockchain) only.

> **Safety:** No real cryptocurrency, no real wallet, no seed phrase or private key, no paid service, no external API, and no real student data. All names, IDs and documents are fictional demonstrations.

## Features

- **Admin-only registration:** the deployer (`msg.sender`) becomes `admin` in the constructor and is the only account allowed to call `registerCertificate`.
- **Duplicate protection:** `require(!certificates[certificateId].isRegistered, "Certificate ID already registered")` rejects a second registration of the same ID.
- **Verification:** `verifyCertificate(certificateId, submittedHash)` is a `view` function returning `bool`. It returns `true` only when the ID is registered **and** the hash matches exactly; unknown IDs always return `false`.
- **Event logging:** `emit CertificateRegistered(...)` writes the registration to the transaction logs so an observer can see the ID, hash, student reference and registering address.
- **Record lookup:** `getCertificate(certificateId)` returns the stored details for a registered certificate and reverts with `"Certificate not found"` for unknown IDs.

## Solidity concepts used

| Concept | Where it appears in `contracts/CertificateVerification.sol` |
| --- | --- |
| `pragma solidity ^0.8.20`, SPDX license | Lines 1–2 |
| `address`, `uint`, `bool`, `string`, `bytes32` | `admin`, `certificateCount`, `isRegistered`, `certificateId`/`studentReference`, `certificateHash` |
| `struct` | `struct Certificate` groups the four fields of one record |
| `mapping` | `mapping(string => Certificate) private certificates` looks up a record by ID |
| State vs. local variables | `admin`, `certificateCount`, `certificates` are state; `newCertificate` (memory) and `record` (storage) are local |
| Visibility and mutability | `public`, `private`, `view`, `memory`, `storage` |
| `constructor` | Sets `admin = msg.sender` once at deployment |
| `require()` | Checks admin, non-empty ID, non-zero hash and duplicate ID; also used in `getCertificate` |
| `event` and `emit` | `CertificateRegistered` emitted at the end of `registerCertificate` |
| Deployment | Compiled with solc 0.8.20 and deployed in Remix VM |

## Project structure

```text
blockchain-certificate-verification/
├── README.md
├── contracts/
│   └── CertificateVerification.sol        # Smart contract (Solidity 0.8.20)
├── testing/
│   ├── TEST_RESULTS.md                    # Hashes, completed 5-test table, screenshot index
│   └── sample_documents/
│       ├── certificate_original.txt       # Fictional certificate used for registration
│       └── certificate_modified.txt       # Same text with one character changed
├── report/
│   └── blockchain_technical_report.pdf    # 4-page technical report (Appendix B)
└── screenshots/
    ├── 01-contract-code.png
    ├── 02-successful-compilation.png
    ├── 03-contract-deployment.png
    ├── 04-certificate-registration.png
    ├── 05-valid-verification.png
    ├── 06-modified-verification.png
    ├── 07-duplicate-registration.png
    ├── 08-unknown-certificate.png         # Extra: unknown ID test
    ├── 09-contract-code-register.png      # Extra: register function view
    └── 10-contract-code-verify.png        # Extra: emit + verify function view
```

## How to run in Remix IDE

1. Open `https://remix.ethereum.org/` (it redirects to `https://app.remix.live/`). No account or wallet is needed.
2. In **File Explorer**, create `contracts/CertificateVerification.sol` and paste the contents of `contracts/CertificateVerification.sol`.
3. In **Solidity Compiler**, select compiler `0.8.20` and click **Compile**. Expect `Compiled - solc 0.8.20` with no errors (Screenshots 1–2).
4. In **Deploy & Run Transactions**, choose **Remix VM** (fake ETH accounts) and click **Deploy**. Copy the deployed address shown under **Deployed Contracts** (Screenshot 3).
5. Compute a SHA-256 hash of a short fictional text document. In this project PowerShell `Get-FileHash -Algorithm SHA256` was used on `testing/sample_documents/certificate_original.txt`, giving `0x03A5D2DBCBE8F003FF5CD0E25B3393AB2CEB8832B972D96B87BF01203D86B492`. Use `0x` + 64 hex characters as the `bytes32` input.
6. Call `registerCertificate` with the ID, hash and fictional student reference. Expand the transaction in the terminal to see the `CertificateRegistered` event (Screenshot 4).
7. Call `verifyCertificate` with the same ID and hash → `true` (Screenshot 5). Change one character in the document, compute its SHA-256 (`0xB019512B8B0E58CA18A7C9B51CD8A20DE1E6F33346CB1C164140D4F09C717F0D`), and call `verifyCertificate` again → `false` (Screenshot 6).
8. Call `registerCertificate` again with the same ID → reverted with `"Certificate ID already registered"` (Screenshot 7). Call `verifyCertificate` with an unknown ID → `false` (Screenshot 8).
9. To reset the simulated chain at any time, click **Reset** next to the Remix VM environment.

## Testing summary

Full inputs, expected results, actual observed results and screenshot references are in [`testing/TEST_RESULTS.md`](testing/TEST_RESULTS.md).

| Test | Expected | Actual | Screenshot |
| --- | --- | --- | --- |
| Registration | Succeeds + event emitted | Succeeded, `logs: 1`, `CertificateRegistered` emitted | 4 |
| Verification (valid) | `true` | `"bool: true"` | 5 |
| Verification (modified) | `false` | `"bool: false"` | 6 |
| Duplicate registration | Rejected with clear message | Reverted: `"Certificate ID already registered"` | 7 |
| Unknown certificate ID | Not accepted | `"bool: false"` | 8 |

## Safety, ethics and limitations

- **Fictional data only:** the certificate ID `WMHS-L5SOD-2026-001` and student reference `STU-FICT-001 / Aline Uwase (fictional name)` are invented for demonstration; no real certificate or personal data is used.
- **No money or wallet:** Remix VM accounts hold fake ETH; no real wallet was connected and no real transaction or payment was made.
- **What the contract does not guarantee:** storing a hash on a blockchain does not by itself verify that the uploaded PDF is genuine or that the school is trustworthy. The system only checks whether a submitted `bytes32` value equals a previously registered hash for a given ID. The off-chain document and the SHA-256 calculation are outside the contract. Anyone with the admin address can register records; a real deployment would need access control, revocation, issuer identity, key management and a secure document-hashing workflow. Remix VM is a local simulator, not a permanent public network.
- **Hashing note:** the contract compares an externally computed SHA-256 `bytes32` digest; it does not hash the document on-chain (Solidity's built-in `keccak256` is a different algorithm and is not used here, matching the assignment hint that the contract only needs to compare values and return a `bool`).

## Sources

- Remix IDE documentation — <https://remix.ethereum.org/> / <https://docs.remix.ethereum.org/>
- Solidity 0.8.20 documentation — <https://docs.soliditylang.org/en/v0.8.20/>
- Ethereum.org, *Smart contracts* and *Introduction to blockchains* — <https://ethereum.org/en/developers/docs/smart-contracts/> and <https://ethereum.org/en/developers/docs/intro-to-ethereum/>
- NIST FIPS 180-4 (SHA-256) — <https://csrc.nist.gov/pubs/fips/180-4/upd1/final>
