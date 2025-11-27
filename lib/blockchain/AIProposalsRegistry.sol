// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

contract AIProposalsRegistry {
    struct Analysis {
        uint256 proposalId;   // id lié au gouvernance (optionnel)
        address author;       // adresse (agent / bot / owner)
        string ipfsHash;      // IPFS CID (ou URL) pointant vers JSON-LD / evidence
        string shortNote;     // bref résumé
        uint256 timestamp;
    }

    uint256 public analysisCount;
    mapping(uint256 => Analysis) public analyses;

    event AnalysisPublished(uint256 id, uint256 proposalId, address author, string ipfsHash, string shortNote);

    constructor() {
        analysisCount = 0;
    }

    // Anyone can publish (or restrict if besoin)
    function publishAnalysis(uint256 proposalId, string calldata ipfsHash, string calldata shortNote) external returns (uint256) {
        require(bytes(ipfsHash).length > 0, "ipfs required");
        analysisCount += 1;
        uint256 id = analysisCount;
        analyses[id] = Analysis({
            proposalId: proposalId,
            author: msg.sender,
            ipfsHash: ipfsHash,
            shortNote: shortNote,
            timestamp: block.timestamp
        });

        emit AnalysisPublished(id, proposalId, msg.sender, ipfsHash, shortNote);
        return id;
    }

    // helper view to get analysis by id (public mapping exists)
}
