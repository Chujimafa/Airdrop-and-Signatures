# A Secure and Efficient ERC20 Airdrop Contract

## ✨ Features
- ✅ **Merkle Proof Validation** — Efficient inclusion proof to verify user eligibility
- ✅ **EIP-712 Typed Data Signatures** — Ensures gasless claims via off-chain signed messages
- ✅ **ECDSA Signature Recovery** — Validates the authenticity of signed claims
- ✅ **Supports Any ERC20 Token** — Token address is passed during deployment
- ✅ **Re-entrancy Safe** — Uses the CEI (Checks-Effects-Interactions) pattern and SafeERC20

## 🔧 Contract Overview

### 📝 MerkleAirdrop.sol
Main airdrop contract.

#### Constructor
```
constructor(bytes32 merkleRoot, IERC20 airdropToken)
```

- merkleRoot: The root hash of the Merkle Tree representing the eligible airdrop list.

- airdropToken: The ERC20 token to be distributed.

#### Claim Function
```
function claim(
    address account,
    uint256 amount,
    bytes32[] calldata merkleProof,
    uint8 v, bytes32 r, bytes32 s
) external
```
Steps:

- Verifies if the address has already claimed.

- Validates the EIP-712 signature (off-chain signed message).

- Verifies Merkle Proof.

- Transfers tokens to the claimer.

### 🔐 Security Mechanisms
#### 🔸 Merkle Proof
Each user's eligibility is encoded as a Merkle leaf:
```
leaf = keccak256(abi.encode(account, amount))
```
The contract verifies this against the stored Merkle root using MerkleProof.verify(...).

#### 🔸 EIP-712 Signature
Off-chain signatures prevent unauthorized claims. Each claim must be signed off-chain by the claimer:

```
struct AirdropClaim {
    address account;
    uint256 amount;
}
```

On-chain, the signature is recovered using:
```
ECDSA.tryRecover(digest, v, r, s)
```

## 🚀 Deployment & Claiming
### 🛠 Deploy Script
```
DeployMerkleAirdrop.s.sol
```
- Deploys ERC20 Token.
- Mints and transfers tokens to the airdrop contract.
- Deploys MerkleAirdrop with the given Merkle root.

### 🪙 Claim Script
```
ClaimAirdrop.s.sol
```
Uses a known Merkle proof and EIP-712 signature to call the claim function.
Can be executed by any gas payer.

### 📦 Requirements
- Solidity ^0.8.24
- OpenZeppelin Contracts
- Foundry for scripting and testing

