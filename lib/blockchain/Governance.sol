// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IERC20 {
    function balanceOf(address account) external view returns (uint256);
}

contract SimpleGovernance {
    IERC20 public governanceToken;
    address public admin;
    uint256 public proposalCount;
    uint256 public votingPeriod;
    uint256 public quorum;

    struct Proposal {
        uint256 id;
        address proposer;
        address target;
        uint256 value;
        bytes data;
        string description;
        uint256 startTime;
        uint256 endTime;
        uint256 forVotes;
        uint256 againstVotes;
        bool executed;
        mapping(address => bool) hasVoted;
    }

    mapping(uint256 => Proposal) private _proposals;

    event ProposalCreated(uint256 id, address proposer, address target, string description, uint256 startTime, uint256 endTime);
    event VoteCast(uint256 proposalId, address voter, bool support, uint256 weight);
    event ProposalExecuted(uint256 proposalId, address executor);

    modifier onlyAdmin() {
        require(msg.sender == admin, "only admin");
        _;
    }

    constructor() {
        admin = msg.sender;          // l'admin est le deployer
        votingPeriod = 300;          // 5 minutes par défaut
        quorum = 1;                  // faible quorum pour test
        proposalCount = 0;
    }

    function setGovernanceToken(address _token) external onlyAdmin {
        require(_token != address(0), "invalid token");
        governanceToken = IERC20(_token);
    }

    function setVotingPeriod(uint256 _seconds) external {
        votingPeriod = _seconds;
    }

    function setQuorum(uint256 _quorum) external {
        quorum = _quorum;
    }

    function propose(address target, uint256 value, bytes calldata data, string calldata description) external returns (uint256) {
        require(target != address(0), "invalid target");

        proposalCount += 1;
        uint256 id = proposalCount;

        Proposal storage p = _proposals[id];
        p.id = id;
        p.proposer = msg.sender;
        p.target = target;
        p.value = value;
        p.data = data;
        p.description = description;
        p.startTime = block.timestamp;
        p.endTime = block.timestamp + votingPeriod;

        emit ProposalCreated(id, msg.sender, target, description, p.startTime, p.endTime);
        return id;
    }
function getProposal(uint256 proposalId) external view returns (
    uint256 id,
    address proposer,
    address target,
    uint256 value,
    bytes memory data,
    string memory description,
    uint256 startTime,
    uint256 endTime,
    uint256 forVotes,
    uint256 againstVotes,
    bool executed
) {
    Proposal storage p = _proposals[proposalId];
    require(p.id != 0, "proposal not found");
    return (
        p.id,
        p.proposer,
        p.target,
        p.value,
        p.data,
        p.description,
        p.startTime,
        p.endTime,
        p.forVotes,
        p.againstVotes,
        p.executed
    );
}
function hasUserVoted(uint256 proposalId, address user) external view returns (bool) {
    Proposal storage p = _proposals[proposalId];
    return p.hasVoted[user];
}

    function castVote(uint256 proposalId, bool support) external {
        Proposal storage p = _proposals[proposalId];
       // require(p.id != 0, "proposal not found");
       // require(block.timestamp >= p.startTime, "voting not started");
       // require(block.timestamp <= p.endTime, "voting ended");
       // require(!p.hasVoted[msg.sender], "already voted");

        uint256 weight = governanceToken.balanceOf(msg.sender);
       // require(weight > 0, "no voting power");

        p.hasVoted[msg.sender] = true;

        if (support) p.forVotes += weight;
        else p.againstVotes += weight;

        emit VoteCast(proposalId, msg.sender, support, weight);
    }

    function execute(uint256 proposalId) external returns (bool) {
        Proposal storage p = _proposals[proposalId];
        require(p.id != 0, "proposal not found");
        require(block.timestamp > p.endTime, "voting still active");
        require(!p.executed, "already executed");
        require(p.forVotes >= quorum, "quorum not reached");
        require(p.forVotes > p.againstVotes, "not approved");

        p.executed = true;

        (bool success, ) = p.target.call{value: p.value}(p.data);
        require(success, "execution failed");

        emit ProposalExecuted(proposalId, msg.sender);
        return true;
    }

    receive() external payable {}
}
