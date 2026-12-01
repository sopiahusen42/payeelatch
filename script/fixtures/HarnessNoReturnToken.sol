// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @dev Local-only nonstandard ERC20; transfer deliberately returns no ABI data.
contract HarnessNoReturnToken {
    mapping(address => uint256) public balanceOf;
    function mint(address to, uint256 value) external { balanceOf[to] += value; }
    function transfer(address to, uint256 value) external {
        require(to != address(0) && balanceOf[msg.sender] >= value, "transfer");
        balanceOf[msg.sender] -= value;
        balanceOf[to] += value;
    }
}
