// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title Blockchain-Based Academic Certificate Verification System
/// @notice Stores SHA-256 hashes of fictional academic certificates and verifies them.
contract CertificateVerification {
    // ---------- State variables (stored permanently on the blockchain) ----------

    // The account that deployed the contract is the only authorised administrator.
    address public admin;

    // Total number of certificates registered so far.
    uint public certificateCount;

    // A certificate record groups related data together in one struct.
    struct Certificate {
        string certificateId;
        bytes32 certificateHash;
        string studentReference;
        bool isRegistered;
    }

    // Lookup table: certificate ID -> certificate record.
    mapping(string => Certificate) private certificates;

    // ---------- Event (visible in transaction logs) ----------

    event CertificateRegistered(
        string certificateId,
        bytes32 certificateHash,
        string studentReference,
        address registeredBy
    );

    // ---------- Constructor (runs once during deployment) ----------

    constructor() {
        admin = msg.sender;
    }

    // ---------- Functions ----------

    /// @notice Register a new certificate. Only the administrator can call this.
    function registerCertificate(
        string memory certificateId,
        bytes32 certificateHash,
        string memory studentReference
    ) public {
        // Only the deployer/administrator may register certificates.
        require(msg.sender == admin, "Only admin can register certificates");

        // Input checks using require().
        require(bytes(certificateId).length > 0, "Certificate ID cannot be empty");
        require(certificateHash != bytes32(0), "Certificate hash cannot be empty");

        // Stop the same certificate ID from being registered twice.
        require(
            !certificates[certificateId].isRegistered,
            "Certificate ID already registered"
        );

        // Local variable: build the record in memory before saving it.
        Certificate memory newCertificate = Certificate({
            certificateId: certificateId,
            certificateHash: certificateHash,
            studentReference: studentReference,
            isRegistered: true
        });

        // Save the record on the blockchain and update the counter.
        certificates[certificateId] = newCertificate;
        certificateCount += 1;

        // Emit an event so the registration appears in the transaction logs.
        emit CertificateRegistered(
            certificateId,
            certificateHash,
            studentReference,
            msg.sender
        );
    }

    /// @notice Return true only if the ID is registered and the hash matches.
    function verifyCertificate(
        string memory certificateId,
        bytes32 submittedHash
    ) public view returns (bool) {
        // Local variable pointing to the stored record.
        Certificate storage record = certificates[certificateId];

        // Unknown IDs have isRegistered == false, so they can never return true.
        return record.isRegistered && record.certificateHash == submittedHash;
    }

    /// @notice Read the stored details of a registered certificate.
    function getCertificate(string memory certificateId)
        public
        view
        returns (
            string memory,
            bytes32,
            string memory,
            bool
        )
    {
        Certificate storage record = certificates[certificateId];
        require(record.isRegistered, "Certificate not found");

        return (
            record.certificateId,
            record.certificateHash,
            record.studentReference,
            record.isRegistered
        );
    }
}
