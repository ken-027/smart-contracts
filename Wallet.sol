// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract ContractWallet {
    address payable public owner;
    address payable nextOwner;
    mapping(address => uint) public allowance;
    mapping(address => bool) public isAllowedToSend;
    mapping(address => bool) public guardians;
    mapping(address => mapping(address => bool)) nextOwnerGuardiansVoted;
    uint guardiansResetCount;
    uint public constant confirmationsFromGuardiansReset = 3;

    constructor() {
        owner = payable(msg.sender);
    }

    receive() external payable { }

    function transfer(address payable to, uint amount, bytes memory payload) public returns(bytes memory) {
        // require(!isOwner, "You must be an owner");

        if (msg.sender != owner) {
            require(allowance[msg.sender] >= amount, "Insufficient allowance: You are trying to transfer more funds than your allocated allowance");
            require(isAllowedToSend[msg.sender], "Transfer not authorized: Your address is not authorized to send funds from this wallet");

            allowance[msg.sender] -= amount;
        }

       (bool success, bytes memory result) = to.call{value: amount}(payload);

        require(success, "Transfer failed: The external call to the recipient address failed. Please check the recipient address and ensure it can receive funds");

        return result;

    }

    function setAllowance(address receiver, uint amount) public {
        require(msg.sender == owner, "Access denied: Only the wallet owner can set allowances for other addresses");
        allowance[receiver] = amount;

        isAllowedToSend[receiver] = amount > 0;
    }

    function addGuardian(address guardian, bool isGuardian) public  {
        require(msg.sender == owner, "Access denied: Only the wallet owner can add or remove guardians");

        guardians[guardian] = isGuardian;
    }

    function setNewOwner(address payable newOwner) public {
        require(guardians[msg.sender], "Access denied: Only registered guardians can propose new owners");
        require(!nextOwnerGuardiansVoted[newOwner][msg.sender], "Vote already cast: You have already voted for this proposed owner");

        if(newOwner != nextOwner) {
            nextOwner = newOwner;
            guardiansResetCount = 0;
        }

        guardiansResetCount++;

        if (guardiansResetCount >= confirmationsFromGuardiansReset) {
            owner = newOwner;
            nextOwner = payable(address(0));
        }
    }
}


contract Consumer {
    function getBalance() public view returns(uint) {
        return address(this).balance;
    }

    function deposit() public payable {}
}
