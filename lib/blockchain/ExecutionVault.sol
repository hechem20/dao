// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface IERC20Basic {
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract ExecutionVault {
    address public governance;   // adresse du contrat de gouvernance autorisé
    address public owner;        // pour config (optionnel)

    event Executed(address target, uint256 value, bytes data);
    event GovernanceChanged(address oldGov, address newGov);

    modifier onlyGovernance() {
        require(msg.sender == governance, "only governance");
        _;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    constructor(address _governance) {
        governance = _governance;
        owner = msg.sender;
    }

    // change governance (owner only)
    function setGovernance(address _gov) external onlyOwner {
        require(_gov != address(0), "zero addr");
        address old = governance;
        governance = _gov;
        emit GovernanceChanged(old, _gov);
    }

    // The governance contract will call this to execute arbitrary safe calls.
    // Vault does no ACL beyond checking msg.sender == governance.
    function executeTransaction(address target, uint256 value, bytes calldata data) external onlyGovernance returns (bytes memory) {
        require(target != address(0), "invalid target");
        (bool success, bytes memory result) = target.call{value: value}(data);
        require(success, "target call failed");
        emit Executed(target, value, data);
        return result;
    }

    // helper to withdraw ERC20 (governance only)
    function withdrawERC20(address token, address to, uint256 amount) external onlyGovernance returns (bool) {
        require(to != address(0), "invalid to");
        return IERC20Basic(token).transfer(to, amount);
    }

    // receive ETH
    receive() external payable {}
}
