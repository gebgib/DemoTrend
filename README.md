# DemoTrend

Next-generation consumer behavior oracle minting derivatives tied to emerging demographic spending patterns, digital-native preferences, and youth market momentum indicators.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

DemoTrend is a Clarity smart contract deployed on the Stacks blockchain that creates a decentralized oracle system for tracking consumer behavior across demographic segments. The protocol enables users to mint derivative NFTs representing positions on momentum indicators, stake tokens for rewards, and participate in a novel market tied to real-world spending pattern data.

The system tracks momentum across four demographic categories (Gen Z, Millennial, Gen X, and Digital Native) and five spending categories (Tech, Fashion, Entertainment, Sustainability, and Wellness), creating a comprehensive matrix of consumer behavior indicators.

## Features

### Dual Token System
- **Trend Token (FT)**: Fungible token used for staking and rewards
- **Trend Derivative (NFT)**: Non-fungible tokens representing positions on momentum indicators

### Momentum Indicators
- Track consumer spending patterns across demographic segments
- Real-time updates via authorized oracle network
- Support for both positive and negative momentum scores
- Volume tracking for market depth analysis

### Derivative Trading
- Mint long or short positions on any active momentum indicator
- Entry point tracking for profit/loss calculation
- Transferable NFT derivatives
- Burn mechanism with profit-based returns

### Staking System
- Stake Trend Tokens to participate in the ecosystem
- Track staked amounts and duration per user
- Unstaking functionality with balance verification

### Oracle Network
- Multi-oracle architecture for decentralized data submission
- Authorization system for oracle reporters
- Submission history tracking by block height

### Administrative Controls
- Protocol pause functionality for emergency situations
- Configurable mint pricing
- Indicator activation/deactivation
- Oracle management capabilities

## Technical Specifications

| Property | Value |
|----------|-------|
| Blockchain | Stacks |
| Language | Clarity 3 |
| Epoch | Latest |
| Contract Name | DemoTrend |
| Version | 1.0.0 |
| Default Mint Price | 1,000,000 microSTX (1 STX) |
| Token Reward per Mint | 10,000,000 Trend Tokens |

### Demographic Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `demographic-gen-z` | u1 | Generation Z demographic |
| `demographic-millennial` | u2 | Millennial demographic |
| `demographic-gen-x` | u3 | Generation X demographic |
| `demographic-digital-native` | u4 | Digital native demographic |

### Spending Category Constants

| Constant | Value | Description |
|----------|-------|-------------|
| `category-tech` | u1 | Technology spending |
| `category-fashion` | u2 | Fashion spending |
| `category-entertainment` | u3 | Entertainment spending |
| `category-sustainability` | u4 | Sustainability spending |
| `category-wellness` | u5 | Wellness spending |

### Error Codes

| Error | Code | Description |
|-------|------|-------------|
| `err-owner-only` | u100 | Caller is not the contract owner |
| `err-not-authorized` | u101 | Caller lacks required authorization |
| `err-invalid-indicator` | u102 | Invalid indicator parameters |
| `err-indicator-exists` | u103 | Indicator already exists for segment |
| `err-indicator-not-found` | u104 | Requested indicator does not exist |
| `err-insufficient-balance` | u105 | Insufficient token balance |
| `err-derivative-not-found` | u106 | Requested derivative does not exist |
| `err-invalid-amount` | u107 | Invalid amount specified |
| `err-oracle-not-set` | u108 | Oracle address not configured |
| `err-already-claimed` | u109 | Reward already claimed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher (for testing)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-org/DemoTrend.git
cd DemoTrend
```

2. Navigate to the contract directory:
```bash
cd DemoTrend_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run the test suite:
```bash
clarinet test
```

## Usage Examples

### Creating a Momentum Indicator

Contract owner creates a new indicator for Gen Z technology spending:

```clarity
(contract-call? .DemoTrend create-indicator u1 u1)
;; Returns: (ok u1) - the new indicator ID
```

### Submitting Oracle Data

Authorized oracle submits momentum data:

```clarity
(contract-call? .DemoTrend submit-momentum-data u1 50 u1000000)
;; indicator-id: u1
;; momentum-score: 50 (positive momentum)
;; volume: u1000000
```

### Minting a Derivative

User mints a long position derivative:

```clarity
(contract-call? .DemoTrend mint-derivative u1 "long")
;; Returns: (ok u1) - the new derivative ID
;; Requires: 1 STX payment
;; Rewards: 10,000,000 Trend Tokens
```

### Minting a Short Position

User bets against the indicator momentum:

```clarity
(contract-call? .DemoTrend mint-derivative u1 "short")
;; Profits when momentum decreases
```

### Staking Tokens

User stakes their Trend Tokens:

```clarity
(contract-call? .DemoTrend stake-tokens u5000000)
;; Stakes 5,000,000 Trend Tokens
```

### Burning a Derivative

User burns derivative to claim value:

```clarity
(contract-call? .DemoTrend burn-derivative u1)
;; Returns: Full mint price if profitable, half if not
```

### Querying Indicator Data

```clarity
(contract-call? .DemoTrend get-indicator u1)
;; Returns indicator details

(contract-call? .DemoTrend get-indicator-by-segment u1 u1)
;; Get indicator for Gen Z + Tech segment
```

## Contract Functions

### Public Functions

#### Oracle Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `set-oracle` | `(oracle principal)` | Set the primary oracle address (owner only) |
| `add-oracle-reporter` | `(reporter principal)` | Add an authorized oracle reporter (owner only) |
| `remove-oracle-reporter` | `(reporter principal)` | Remove oracle authorization (owner only) |

#### Indicator Management

| Function | Parameters | Description |
|----------|------------|-------------|
| `create-indicator` | `(demographic uint) (category uint)` | Create a new momentum indicator (owner only) |
| `submit-momentum-data` | `(indicator-id uint) (momentum-score int) (volume uint)` | Submit oracle data for an indicator |
| `deactivate-indicator` | `(indicator-id uint)` | Deactivate an indicator (owner only) |

#### Derivative Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `mint-derivative` | `(indicator-id uint) (position-type (string-ascii 5))` | Mint a derivative NFT (long/short) |
| `transfer-derivative` | `(derivative-id uint) (recipient principal)` | Transfer derivative to another user |
| `burn-derivative` | `(derivative-id uint)` | Burn derivative and claim value |

#### Token Operations

| Function | Parameters | Description |
|----------|------------|-------------|
| `stake-tokens` | `(amount uint)` | Stake Trend Tokens |
| `unstake-tokens` | `(amount uint)` | Unstake Trend Tokens |

#### Administrative Functions

| Function | Parameters | Description |
|----------|------------|-------------|
| `set-mint-price` | `(new-price uint)` | Update the derivative mint price (owner only) |
| `set-protocol-paused` | `(paused bool)` | Pause or unpause the protocol (owner only) |

### Read-Only Functions

| Function | Parameters | Returns |
|----------|------------|---------|
| `get-indicator` | `(indicator-id uint)` | Indicator data or none |
| `get-indicator-by-segment` | `(demographic uint) (category uint)` | Indicator for demographic-category pair |
| `get-derivative` | `(derivative-id uint)` | Derivative data or none |
| `get-staked-balance` | `(user principal)` | User's staked balance info |
| `get-total-indicators` | - | Total number of indicators |
| `get-total-derivatives` | - | Total derivatives minted |
| `get-mint-price` | - | Current mint price |
| `is-paused` | - | Protocol pause status |
| `get-oracle-submission` | `(indicator-id uint) (block uint)` | Oracle submission at specific block |
| `is-authorized-oracle` | `(oracle principal)` | Check if principal is authorized oracle |
| `get-trend-balance` | `(account principal)` | Trend Token balance |
| `get-derivative-owner` | `(derivative-id uint)` | NFT owner principal |
| `estimate-derivative-value` | `(derivative-id uint)` | Estimated current value |

## Deployment Guide

### Local Development

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL environment.

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Apply the deployment:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Generate mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Apply with signing:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

1. Set the primary oracle address:
```clarity
(contract-call? .DemoTrend set-oracle 'SP...)
```

2. Create initial momentum indicators for each demographic-category pair:
```clarity
(contract-call? .DemoTrend create-indicator u1 u1) ;; Gen Z + Tech
(contract-call? .DemoTrend create-indicator u1 u2) ;; Gen Z + Fashion
;; ... continue for all combinations
```

3. Add additional oracle reporters as needed:
```clarity
(contract-call? .DemoTrend add-oracle-reporter 'SP...)
```

## Security Notes

### Access Control

- **Contract Owner**: The deploying principal becomes the immutable contract owner with exclusive access to administrative functions
- **Oracle Authorization**: Only authorized oracles can submit momentum data; manage the oracle whitelist carefully
- **Protocol Pause**: Emergency pause functionality halts derivative minting but not transfers or burns

### Financial Considerations

- **Mint Price**: Users pay STX to mint derivatives; ensure adequate contract balance for burn payouts
- **Profit Calculation**: Derivatives return full mint price if profitable, half if not; this creates asymmetric risk
- **Token Minting**: 10 million Trend Tokens are minted per derivative; consider inflation implications

### Best Practices

1. **Oracle Security**: Use multiple trusted oracles to prevent single points of failure
2. **Monitoring**: Track oracle submissions for anomalies or manipulation attempts
3. **Gradual Rollout**: Start with limited indicators and expand based on demand
4. **Balance Management**: Ensure contract holds sufficient STX for derivative redemptions
5. **Upgrade Path**: Consider proxy patterns for future contract upgrades

### Known Limitations

- Contract owner is set at deployment and cannot be transferred
- Derivatives can only be long or short (5-character ASCII limit on position type)
- Momentum scores are signed integers; ensure oracle data remains within bounds
- No built-in slippage protection for derivative minting

### Audit Recommendations

Before mainnet deployment:

1. Conduct a formal security audit
2. Test all edge cases with property-based testing
3. Verify oracle data validation logic
4. Stress test token economics under various market conditions
5. Review access control for all public functions

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

For questions, issues, or contributions, please open an issue on the GitHub repository.
