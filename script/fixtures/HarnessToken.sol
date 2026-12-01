// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @dev Local E2E fixture only; never use or deploy this token on testnet.
contract HarnessToken {
    string public constant name = "LOCAL ONLY Harness USD";
    string public constant symbol = "LOCAL";
    uint8 public constant decimals = 6;
    mapping(address => uint256) public balanceOf;
    event Transfer(address indexed from, address indexed to, uint256 value);
    function mint(address to, uint256 value) external {
        balanceOf[to] += value;
        emit Transfer(address(0), to, value);
    }
    function transfer(address to, uint256 value) external returns (bool) {
        require(to != address(0), "zero");
        require(balanceOf[msg.sender] >= value, "balance");
        balanceOf[msg.sender] -= value;
        balanceOf[to] += value;
        emit Transfer(msg.sender, to, value);
        return true;
    }
}
