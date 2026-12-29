# Test Results — CertificateVerification

**Environment:** Remix IDE v2.6.21 (`https://app.remix.live/`), Remix VM (Osaka), Solidity compiler `0.8.20+commit.a1b79de6`, no optimiser.  
**Deployed contract address (Remix VM):** `0xd9145CCE52D386f254917e481eB44e9943F39138`  
**Admin / deployer account (Remix VM test account):** `0x5B38Da6a701c568545dCfcB03FcB875f56beddC4` (fake ETH only)

## How the hashes were calculated

Two short **fictional** certificate text files were created in `testing/sample_documents/`:

| File | Change | SHA-256 (uppercase hex, prefixed with `0x` for `bytes32`) |
| --- | --- | --- |
| `certificate_original.txt` | Original fictional certificate, awarded `2026-12-29` | `0x03A5D2DBCBE8F003FF5CD0E25B3393AB2CEB8832B972D96B87BF01203D86B492` |
| `certificate_modified.txt` | Only the awarded date changed to `2026-12-28` | `0xB019512B8B0E58CA18A7C9B51CD8A20DE1E6F33346CB1C164140D4F09C717F0D` |

Command used (PowerShell, free and local):

```powershell
Get-FileHash -Algorithm SHA256 .\testing\sample_documents\certificate_original.txt
Get-FileHash -Algorithm SHA256 .\testing\sample_documents\certificate_modified.txt
```

The same SHA-256 method was used for registration and verification. A single changed character produces a completely different digest, which is why the modified-document test returns `false`.

## Completed test table (Task 4)

| # | Test | Input used | Expected result | Actual result (observed in Remix) | Screenshot |
| --- | --- | --- | --- | --- | --- |
| 1 | Registration | `certificateId = "WMHS-L5SOD-2026-001"`, `certificateHash = 0x03A5D2DBCBE8F003FF5CD0E25B3393AB2CEB8832B972D96B87BF01203D86B492`, `studentReference = "STU-FICT-001 / Aline Uwase (fictional name)"` | Transaction succeeds, `certificateCount` becomes `1`, and `CertificateRegistered` appears in the transaction logs | Transaction succeeded (block 2, 188,877 gas). `logs: 1`; decoded event `CertificateRegistered` with all four arguments, including the certificate ID and hash | Screenshot 4 (`04-certificate-registration.png`) |
| 2 | Verification (valid) | `certificateId = "WMHS-L5SOD-2026-001"`, `submittedHash = 0x03A5D2DBCBE8F003FF5CD0E25B3393AB2CEB8832B972D96B87BF01203D86B492` | `true` | Decoded output: `"0": "bool: true"` | Screenshot 5 (`05-valid-verification.png`) |
| 3 | Verification (modified) | `certificateId = "WMHS-L5SOD-2026-001"`, `submittedHash = 0xB019512B8B0E58CA18A7C9B51CD8A20DE1E6F33346CB1C164140D4F09C717F0D` | `false` | Decoded output: `"0": "bool: false"` | Screenshot 6 (`06-modified-verification.png`) |
| 4 | Duplicate registration | Same `certificateId = "WMHS-L5SOD-2026-001"`, same original hash and student reference as test 1 | Rejected with a clear error message; state unchanged | Transaction reverted: `Reason provided by the contract: "Certificate ID already registered"`. `logs: 0` | Screenshot 7 (`07-duplicate-registration.png`) |
| 5 | Unknown certificate ID | `certificateId = "WMHS-L5SOD-2026-999"`, `submittedHash = 0x03A5D2DBCBE8F003FF5CD0E25B3393AB2CEB8832B972D96B87BF01203D86B492` | Not accepted (`false`); no record found | Decoded output: `"0": "bool: false"` (even though the submitted hash is a real registered hash, the unknown ID has `isRegistered == false`) | Screenshot 8 (`08-unknown-certificate.png`) |

## Screenshot index

| Number | File | What it shows |
| --- | --- | --- |
| 1 | `01-contract-code.png` | `contracts/CertificateVerification.sol` open in the Remix editor, showing the SPDX line, `pragma solidity ^0.8.20`, the contract, state variables and `Certificate` struct. |
| 2 | `02-successful-compilation.png` | Solidity compiler `0.8.20+commit.a1b79de6` and `Compiled - solc 0.8.20` with no errors. |
| 3 | `03-contract-deployment.png` | `Remix VM`, test account `0x5B3...eddC4`, and `CertificateVerification` in **Deployed Contracts** with address `0xd91...39138`. |
| 4 | `04-certificate-registration.png` | Registration inputs in the Deploy panel and the expanded transaction log showing decoded input and the `CertificateRegistered` event with its arguments. |
| 5 | `05-valid-verification.png` | `verifyCertificate` decoded input (registered ID + original hash) and decoded output `"0": "bool: true"`. |
| 6 | `06-modified-verification.png` | `verifyCertificate` decoded input (registered ID + one-character-modified document hash) and decoded output `"0": "bool: false"`. |
| 7 | `07-duplicate-registration.png` | Reverted duplicate registration with the contract's reason `"Certificate ID already registered"`. |
| 8 | `08-unknown-certificate.png` | Extra evidence: `verifyCertificate("WMHS-L5SOD-2026-999", originalHash)` returns `"bool: false"`. |
| 9 | `09-contract-code-register.png` | Extra evidence: `registerCertificate` and its `require()` statements in the Remix editor. |
| 10 | `10-contract-code-verify.png` | Extra evidence: `emit CertificateRegistered(...)` and `verifyCertificate` in the Remix editor. |
