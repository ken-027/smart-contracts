# Smart Wallet Contract - Blockchain Developer Certification Project

A comprehensive Solidity smart contract implementing a multi-signature wallet with guardian-based ownership transfer and allowance management system. This project is designed for educational purposes as part of blockchain developer certification training.

## Overview

The `ContractWallet` is a sophisticated smart wallet that provides:
- **Multi-signature functionality** with guardian-based ownership transfer
- **Allowance management** for delegated spending
- **Owner and guardian permissions** with different access levels
- **Secure fund transfers** with validation and error handling

## Contract Architecture

### Main Components

1. **ContractWallet** - The main wallet contract
2. **Consumer** - A simple contract for testing wallet interactions

## Key Features

### 🔐 Access Control
- **Owner**: Full control over the wallet, can set allowances and manage guardians
- **Guardians**: Can vote on ownership transfers (requires 3 confirmations)
- **Allowance Holders**: Can transfer funds up to their allocated allowance

### 💰 Fund Management
- **Receive Function**: Allows the contract to receive ETH
- **Transfer Function**: Enables secure fund transfers with payload support
- **Allowance System**: Delegates spending power to specific addresses

### 🛡️ Security Features
- **Guardian System**: Multi-signature ownership transfer mechanism
- **Allowance Validation**: Prevents unauthorized spending
- **Transaction Validation**: Ensures successful external calls

## Contract Variables

```solidity
address payable public owner;                    // Current wallet owner
address payable nextOwner;                      // Proposed new owner
mapping(address => uint) public allowance;      // Spending allowances
mapping(address => bool) public isAllowedToSend; // Transfer permissions
mapping(address => bool) public guardians;      // Guardian addresses
mapping(address => mapping(address => bool)) nextOwnerGuardiansVoted; // Voting tracking
uint guardiansResetCount;                       // Current vote count
uint public constant confirmationsFromGuardiansReset = 3; // Required confirmations
```

## Functions

### Core Functions

#### `transfer(address payable to, uint amount, bytes memory payload)`
Transfers funds from the wallet to a specified address.

**Parameters:**
- `to`: Recipient address
- `amount`: Amount to transfer (in wei)
- `payload`: Data to send with the transaction

**Access Control:**
- Owner: Can transfer any amount
- Non-owners: Must have sufficient allowance and transfer permission

**Validation Messages:**
- `"Insufficient allowance: You are trying to transfer more funds than your allocated allowance"`
- `"Transfer not authorized: Your address is not authorized to send funds from this wallet"`
- `"Transfer failed: The external call to the recipient address failed. Please check the recipient address and ensure it can receive funds"`

#### `setAllowance(address receiver, uint amount)`
Sets spending allowance for a specific address.

**Access Control:** Owner only

**Validation Message:**
- `"Access denied: Only the wallet owner can set allowances for other addresses"`

#### `addGuardian(address guardian, bool isGuardian)`
Adds or removes guardian addresses.

**Access Control:** Owner only

**Validation Message:**
- `"Access denied: Only the wallet owner can add or remove guardians"`

#### `setNewOwner(address payable newOwner)`
Proposes a new owner (requires guardian consensus).

**Access Control:** Guardians only

**Validation Messages:**
- `"Access denied: Only registered guardians can propose new owners"`
- `"Vote already cast: You have already voted for this proposed owner"`

**Ownership Transfer Process:**
1. Guardian proposes new owner
2. Other guardians vote on the proposal
3. When 3 guardians vote for the same address, ownership transfers automatically

### Consumer Contract Functions

#### `getBalance()`
Returns the current ETH balance of the contract.

#### `deposit()`
Allows ETH deposits to the contract.

## Usage Examples

### Setting Up the Wallet

```solidity
// Deploy the contract (deployer becomes owner)
ContractWallet wallet = new ContractWallet();

// Add guardians
wallet.addGuardian(guardian1, true);
wallet.addGuardian(guardian2, true);
wallet.addGuardian(guardian3, true);

// Set allowance for a trusted address
wallet.setAllowance(trustedAddress, 1 ether);
```

### Transferring Funds

```solidity
// Owner can transfer any amount
wallet.transfer{value: 1 ether}(recipient, 1 ether, "");

// Allowance holder can transfer up to their allowance
wallet.transfer{value: 0.5 ether}(recipient, 0.5 ether, "");
```

### Ownership Transfer

```solidity
// Guardian proposes new owner
wallet.setNewOwner(newOwnerAddress);

// Other guardians vote (requires 3 total votes)
// After 3 votes, ownership automatically transfers
```

## Security Considerations

### ✅ Security Features
- **Multi-signature ownership transfer** prevents single-point-of-failure
- **Allowance system** limits potential damage from compromised addresses
- **Guardian validation** ensures only authorized addresses can vote
- **Comprehensive error messages** help identify issues quickly

### ⚠️ Important Notes
- **Guardian Management**: Only the owner can add/remove guardians
- **Allowance Limits**: Non-owners are restricted by their allowance
- **Vote Tracking**: Each guardian can only vote once per proposal
- **External Calls**: Transfer function uses low-level calls - ensure recipient can handle ETH

## Error Handling

The contract includes comprehensive error messages for better debugging:

- **Insufficient Allowance**: Clear indication when trying to spend more than allocated
- **Authorization Errors**: Specific messages for access control violations
- **Transfer Failures**: Detailed information about failed external calls
- **Voting Errors**: Clear feedback about guardian voting restrictions

## Testing

The contract includes a `Consumer` contract for testing purposes:

```solidity
Consumer consumer = new Consumer();
consumer.deposit{value: 1 ether}();
uint balance = consumer.getBalance(); // Returns 1 ether
```

## Learning Objectives

This project demonstrates key blockchain development concepts:

### 🎓 Educational Value
- **Smart Contract Architecture**: Understanding contract structure and state management
- **Access Control Patterns**: Implementing owner, guardian, and allowance-based permissions
- **Multi-signature Logic**: Learning consensus mechanisms for ownership transfer
- **Error Handling**: Best practices for user-friendly validation messages
- **Security Considerations**: Understanding common vulnerabilities and mitigations

### 📚 Certification Skills Demonstrated
- Solidity programming fundamentals
- Smart contract security patterns
- Access control implementation
- State management and mappings
- External call handling
- Multi-signature wallet architecture

## Disclaimer

⚠️ **Educational Purpose Only**: This contract is created for learning and certification purposes. It should not be used in production environments without thorough security audits and additional testing.

---

*This wallet contract serves as an educational example demonstrating secure fund management with multi-signature capabilities and delegated spending controls for blockchain developer certification.*
