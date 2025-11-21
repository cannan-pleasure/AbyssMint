# AbyssMint

Deep ocean exploration protocol providing synthetic exposure to marine research technology, subsea infrastructure, and ocean development.

## Overview

AbyssMint is a comprehensive smart contract protocol built on the Stacks blockchain using Clarity. It combines fungible token functionality (ABYSS), non-fungible tokens representing ocean exploration assets, staking mechanisms with rewards, research contribution tracking, and decentralized governance to create a complete ecosystem for marine research and ocean development.

## Features

### Fungible Token (ABYSS)
- SIP-010 compliant fungible token
- Initial supply: 1 billion tokens (1,000,000,000)
- 6 decimal precision
- Standard transfer, balance checking, and supply management

### Token Staking
- Stake ABYSS tokens to earn rewards
- 10% Annual Percentage Yield (APY)
- Flexible staking: claim rewards without unstaking
- Minimum stake amount: 1 token (1,000,000 units with decimals)
- Configurable minimum stake by contract owner

### Ocean Asset NFTs
- Mint unique non-fungible tokens representing ocean exploration discoveries
- Store comprehensive metadata including:
  - Asset type (research vessel, subsea infrastructure, etc.)
  - Depth in meters
  - Geographic location
  - Discovery date
  - Research value
- Transferable ownership
- Automatic research contribution tracking upon minting

### Research Contribution System
- Track total contributions per researcher
- Mission completion counter
- Reputation scoring based on research value
- Reputation influences governance participation

### Decentralized Governance
- Propose protocol changes and initiatives
- Vote on proposals using weighted voting power
- Voting power calculated from:
  - Staked token amount
  - Research reputation score
- Time-limited voting periods
- Proposal creation requires either:
  - Active token stake, OR
  - Minimum reputation score of 100

### Administrative Controls
- Protocol activation toggle
- Configurable minimum stake amount
- Owner-only access to administrative functions

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010
- **Token Name**: AbyssMint Token
- **Token Symbol**: ABYSS
- **Token Decimals**: 6
- **Initial Supply**: 1,000,000,000 ABYSS (1,000,000,000,000,000 units)
- **Staking APY**: 10%
- **Blocks Per Year**: 52,560 (approximate on Stacks)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Node.js (v16 or higher)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AbyssMint
```

2. Navigate to the contract directory:
```bash
cd AbyssMint_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests:
```bash
npm test
```

5. Run tests with coverage and cost analysis:
```bash
npm run test:report
```

6. Run tests in watch mode:
```bash
npm run test:watch
```

## Usage Examples

### Token Operations

#### Transfer Tokens
```clarity
(contract-call? .AbyssMint transfer u1000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 none)
```

#### Check Balance
```clarity
(contract-call? .AbyssMint get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Total Supply
```clarity
(contract-call? .AbyssMint get-total-supply)
```

### Staking Operations

#### Stake Tokens
```clarity
;; Stake 100 ABYSS tokens (100000000 units with 6 decimals)
(contract-call? .AbyssMint stake-tokens u100000000)
```

#### Claim Rewards
```clarity
(contract-call? .AbyssMint claim-rewards)
```

#### Unstake Tokens
```clarity
(contract-call? .AbyssMint unstake-tokens)
```

#### Calculate Pending Rewards
```clarity
(contract-call? .AbyssMint calculate-rewards 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Stake Information
```clarity
(contract-call? .AbyssMint get-stake-info tx-sender)
```

### Ocean Asset NFT Operations

#### Mint Ocean Asset
```clarity
(contract-call? .AbyssMint mint-ocean-asset
    "Research Vessel"
    u3500
    "Mariana Trench, Pacific Ocean"
    u10000)
```

#### Transfer Ocean Asset
```clarity
(contract-call? .AbyssMint transfer-ocean-asset
    u1
    tx-sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Get Ocean Asset Details
```clarity
(contract-call? .AbyssMint get-ocean-asset u1)
```

#### Get Asset Owner
```clarity
(contract-call? .AbyssMint get-asset-owner u1)
```

### Research Contributions

#### Get Research Profile
```clarity
(contract-call? .AbyssMint get-research-profile 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Governance Operations

#### Create Proposal
```clarity
;; Create proposal with 1440 blocks duration (~10 days)
(contract-call? .AbyssMint create-proposal
    u"Proposal to increase minimum stake amount"
    u1440)
```

#### Vote on Proposal
```clarity
;; Vote 'true' for support, 'false' against
(contract-call? .AbyssMint vote-on-proposal u1 true)
```

#### Get Proposal Details
```clarity
(contract-call? .AbyssMint get-proposal u1)
```

#### Calculate Voting Power
```clarity
(contract-call? .AbyssMint calculate-voting-power tx-sender)
```

### Administrative Operations

#### Set Protocol Status
```clarity
;; Only contract owner can call
(contract-call? .AbyssMint set-protocol-status true)
```

#### Set Minimum Stake Amount
```clarity
;; Only contract owner can call
(contract-call? .AbyssMint set-min-stake-amount u5000000)
```

## Contract Functions Documentation

### SIP-010 Standard Functions

#### `transfer`
Transfers tokens from sender to recipient.
- **Parameters**:
  - `amount` (uint): Amount to transfer
  - `sender` (principal): Token sender
  - `recipient` (principal): Token recipient
  - `memo` (optional buff 34): Optional transfer memo
- **Returns**: `(response bool uint)`
- **Authorization**: Sender must be tx-sender or contract-caller

#### `get-name`
Returns the token name.
- **Returns**: `(response (string-ascii 32) uint)` - "AbyssMint Token"

#### `get-symbol`
Returns the token symbol.
- **Returns**: `(response (string-ascii 32) uint)` - "ABYSS"

#### `get-decimals`
Returns the token decimal places.
- **Returns**: `(response uint uint)` - 6

#### `get-balance`
Returns the token balance for a principal.
- **Parameters**: `who` (principal): Address to check
- **Returns**: `(response uint uint)`

#### `get-total-supply`
Returns the total token supply.
- **Returns**: `(response uint uint)`

#### `get-token-uri`
Returns the token metadata URI.
- **Returns**: `(response (optional (string-utf8 256)) uint)`

### Staking Functions

#### `stake-tokens`
Stakes tokens to earn rewards.
- **Parameters**: `amount` (uint): Amount to stake (minimum 1 token)
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-invalid-amount` (u105): Amount below minimum
  - `err-already-staked` (u103): User already has active stake

#### `unstake-tokens`
Unstakes all tokens and claims accumulated rewards.
- **Returns**: `(response {unstaked: uint, rewards: uint} uint)`
- **Errors**: `err-not-staked` (u104): No active stake found

#### `claim-rewards`
Claims staking rewards without unstaking.
- **Returns**: `(response uint uint)` - Amount of rewards claimed
- **Errors**:
  - `err-not-staked` (u104): No active stake
  - `err-invalid-amount` (u105): No rewards available

#### `calculate-rewards`
Calculates pending rewards for a staker (read-only).
- **Parameters**: `staker` (principal): Address to check
- **Returns**: `(response uint uint)` - Pending reward amount

#### `get-stake-info`
Returns stake information for an address (read-only).
- **Parameters**: `staker` (principal): Address to check
- **Returns**: `(response (optional {amount: uint, stake-block: uint, last-claim-block: uint}) uint)`

#### `get-total-staked`
Returns the total amount staked in the protocol (read-only).
- **Returns**: `(response uint uint)`

#### `get-min-stake-amount`
Returns the minimum stake amount (read-only).
- **Returns**: `(response uint uint)`

### Ocean Asset NFT Functions

#### `mint-ocean-asset`
Mints a new ocean exploration asset NFT.
- **Parameters**:
  - `asset-type` (string-ascii 50): Type of asset
  - `depth-meters` (uint): Depth in meters
  - `location` (string-ascii 100): Geographic location
  - `research-value` (uint): Research contribution value
- **Returns**: `(response uint uint)` - New asset ID
- **Errors**: `err-unauthorized` (u107): Protocol not active

#### `transfer-ocean-asset`
Transfers an ocean asset NFT to another address.
- **Parameters**:
  - `asset-id` (uint): NFT ID to transfer
  - `sender` (principal): Current owner
  - `recipient` (principal): New owner
- **Returns**: `(response bool uint)`
- **Errors**: `err-not-token-owner` (u101): Sender is not the owner

#### `get-ocean-asset`
Returns metadata for an ocean asset (read-only).
- **Parameters**: `asset-id` (uint): Asset ID to query
- **Returns**: `(response (optional {owner, asset-type, depth-meters, location, discovery-date, research-value}) uint)`

#### `get-asset-owner`
Returns the owner of an ocean asset (read-only).
- **Parameters**: `asset-id` (uint): Asset ID to query
- **Returns**: `(response (optional principal) uint)`

#### `get-total-ocean-assets`
Returns the total number of ocean assets minted (read-only).
- **Returns**: `(response uint uint)`

### Research Contribution Functions

#### `get-research-profile`
Returns the research profile for an address (read-only).
- **Parameters**: `researcher` (principal): Address to query
- **Returns**: `(response (optional {total-contribution, missions-completed, reputation-score}) uint)`

### Governance Functions

#### `create-proposal`
Creates a new governance proposal.
- **Parameters**:
  - `description` (string-utf8 500): Proposal description
  - `duration-blocks` (uint): Voting period in blocks
- **Returns**: `(response uint uint)` - New proposal ID
- **Requirements**: Must have active stake OR reputation score >= 100
- **Errors**: `err-unauthorized` (u107): Insufficient stake or reputation

#### `vote-on-proposal`
Votes on an active proposal.
- **Parameters**:
  - `proposal-id` (uint): Proposal to vote on
  - `vote-for` (bool): true for support, false against
- **Returns**: `(response bool uint)`
- **Errors**:
  - `err-invalid-parameters` (u109): Proposal expired or not found
  - `err-unauthorized` (u107): No voting power
  - `err-already-exists` (u108): Already voted

#### `get-proposal`
Returns proposal details (read-only).
- **Parameters**: `proposal-id` (uint): Proposal ID to query
- **Returns**: `(response (optional {proposer, description, votes-for, votes-against, expiry-block, executed}) uint)`

#### `calculate-voting-power`
Calculates voting power for an address (read-only).
- **Parameters**: `user` (principal): Address to calculate
- **Returns**: `uint` - Total voting power
- **Calculation**: Staked amount + (reputation score * 1000)

### Administrative Functions

#### `set-protocol-status`
Enables or disables the protocol (owner only).
- **Parameters**: `active` (bool): Protocol status
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only` (u100): Not contract owner

#### `set-min-stake-amount`
Sets the minimum stake amount (owner only).
- **Parameters**: `amount` (uint): New minimum stake
- **Returns**: `(response bool uint)`
- **Errors**: `err-owner-only` (u100): Not contract owner

#### `get-protocol-status`
Returns the current protocol status (read-only).
- **Returns**: `(response bool uint)`

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function restricted to contract owner |
| u101 | err-not-token-owner | Not the owner of the token/NFT |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-already-staked | User already has an active stake |
| u104 | err-not-staked | No active stake found |
| u105 | err-invalid-amount | Invalid amount (below minimum or zero) |
| u106 | err-nft-not-found | NFT does not exist |
| u107 | err-unauthorized | Unauthorized action |
| u108 | err-already-exists | Resource already exists (e.g., duplicate vote) |
| u109 | err-invalid-parameters | Invalid function parameters |

## Deployment Guide

### Local Development Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. The contract automatically initializes upon deployment, minting the initial supply to the contract owner.

3. Test contract functions in the console:
```clarity
(contract-call? .AbyssMint get-total-supply)
```

### Testnet Deployment

1. Configure your testnet settings in `Clarinet.toml`:
```toml
[network]
name = "testnet"
```

2. Generate a testnet deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `Clarinet.toml`:
```toml
[network]
name = "mainnet"
```

2. Generate a mainnet deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully.

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Verify the deployment:
- Check contract on Stacks Explorer
- Verify initial supply minted correctly
- Test read-only functions

## Security Notes

### Smart Contract Security

1. **Ownership Controls**: Administrative functions are restricted to the contract owner. Ensure the owner address is a secure multi-sig wallet for production deployments.

2. **Staking Mechanism**: The staking system uses block-based reward calculations. The reward rate is fixed at deployment and cannot be changed without contract upgrade.

3. **Integer Overflow Protection**: Clarity provides automatic integer overflow protection, preventing arithmetic vulnerabilities.

4. **Re-entrancy Protection**: The contract follows checks-effects-interactions pattern and uses Clarity's built-in protections against re-entrancy attacks.

5. **Access Control**:
   - Transfer functions verify sender authorization
   - NFT transfers validate ownership
   - Governance proposals require stake or reputation
   - Administrative functions restricted to contract owner

### Operational Security

1. **Stake Carefully**: Staked tokens are transferred to the contract. Ensure you understand the unstaking process before staking large amounts.

2. **NFT Metadata**: Ocean asset metadata is immutable once minted. Verify all information is correct before minting.

3. **Governance Participation**: Vote weights are based on stake amounts and reputation. Consider the implications of concentrated voting power.

4. **Protocol Status**: The contract owner can disable protocol functionality. Monitor the protocol status if you have active stakes or assets.

### Best Practices

1. **Start Small**: Test with small amounts on testnet before committing significant value.

2. **Verify Transactions**: Always verify transaction details before signing, especially for transfers and staking.

3. **Monitor Rewards**: Regularly check pending rewards and claim them to compound benefits.

4. **Backup Keys**: Secure your private keys and consider using hardware wallets for significant holdings.

5. **Community Engagement**: Participate in governance to have a say in protocol development.

### Known Limitations

1. **Single Stake**: Users can only have one active stake at a time. Must unstake before staking a different amount.

2. **Fixed Reward Rate**: The 10% APY is fixed at deployment and applies uniformly to all stakers.

3. **Proposal Execution**: Proposals track votes but do not include automatic execution logic. Execution must be implemented separately.

4. **NFT Uniqueness**: The contract does not enforce uniqueness constraints on ocean asset locations or types.

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party smart contract audit
- Economic model review
- Governance mechanism analysis
- Stress testing with high transaction volumes
- Community review period

## License

ISC

## Contributing

Contributions are welcome. Please submit issues and pull requests to the repository.

## Contact

For questions, issues, or collaboration inquiries, please open an issue on the repository.

## Disclaimer

This smart contract is provided as-is. Users should conduct their own research and due diligence before interacting with the contract. The developers are not responsible for any losses incurred through the use of this contract.
