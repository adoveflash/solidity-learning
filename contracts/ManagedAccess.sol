// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

abstract contract ManagedAccess {

    address public owner;
    address[] public managers;

    mapping(address => bool) public isManager;
    mapping(address => bool) public confirmed;
    uint256 public confirmedCount;


    constructor(address _owner, address[] memory _managers) {
        require(_managers.length >= 3, "At least 3 managers required");
        owner = _owner;
        
        for (uint256 i = 0; i < _managers.length; i++) {
            address mgr = _managers[i];
            require(!isManager[mgr], "Duplicate manager");
            isManager[mgr] = true;
            managers.push(mgr);
        }
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "You are not authorized");
        _;
    }

    modifier onlyManager() {
        require(isManager[msg.sender], "You are not authorized manage this contract");
        _;
    }

    modifier onlyAllConfirmed() {
        require(confirmedCount == managers.length, "Not all confirmed yet");
        _;
        for (uint256 i = 0; i < managers.length; i++) {
            confirmed[managers[i]] = false;
        }
        confirmedCount = 0;
    }

    function confirm() external onlyManager {
        require(!confirmed[msg.sender], "Already confirmed");
        confirmed[msg.sender] = true;
        confirmedCount += 1;
    }

}