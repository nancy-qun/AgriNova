# AgriNova

AgTech innovation protocol for tracking vertical farming, alt-protein, and food system disruption on the Stacks blockchain.

## Overview

AgriNova is a decentralized smart contract built with Clarity that enables the registration, tracking, and verification of agricultural technology innovations. The protocol provides a transparent and immutable registry for documenting advancements in vertical farming, alternative protein sources, and food system improvements, complete with performance metrics and verification mechanisms.

## Features

- **Innovation Registry**: Register and track AgTech innovations across three main categories
- **Category Management**: Organized tracking of vertical farming, alternative protein, and food system innovations
- **Performance Metrics**: Track yield, sustainability, and scalability metrics for each innovation
- **Verification System**: Authorize trusted verifiers to validate innovation claims
- **Creator Tracking**: Monitor all innovations submitted by specific addresses
- **Protocol Controls**: Owner-managed protocol activation and verifier authorization
- **Decentralized Storage**: Immutable record of innovations on the Stacks blockchain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Contract Name**: AgriNova
- **Version**: 1.0.0
- **Epoch**: Latest

### Innovation Categories

1. **Vertical Farming** (category-vertical-farming: u1)
2. **Alternative Protein** (category-alt-protein: u2)
3. **Food System** (category-food-system: u3)

### Error Codes

- `u100`: Owner-only operation
- `u101`: Innovation not found
- `u102`: Innovation already exists
- `u103`: Invalid category
- `u104`: Unauthorized operation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2.0 or higher
- [Node.js](https://nodejs.org/) v18 or higher

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AgriNova
```

2. Navigate to the contract directory:
```bash
cd AgriNova_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run Clarinet check:
```bash
clarinet check
```

5. Run tests:
```bash
npm test
```

## Usage Examples

### Register an Innovation

Register a new vertical farming innovation with performance metrics:

```clarity
(contract-call? .AgriNova register-innovation
    u1  ;; category: vertical farming
    "Hydroponic LED System"  ;; title
    "Advanced LED-based hydroponic system with automated nutrient delivery"  ;; description
    u850  ;; yield metric (e.g., 850% compared to traditional farming)
    u95   ;; sustainability metric (0-100 scale)
    u80   ;; scalability metric (0-100 scale)
)
```

### Update Innovation Metrics

Update performance metrics for an existing innovation:

```clarity
(contract-call? .AgriNova update-innovation-metrics
    u1    ;; innovation-id
    u900  ;; updated yield metric
    u97   ;; updated sustainability metric
    u85   ;; updated scalability metric
)
```

### Verify an Innovation

Authorized verifiers can verify innovations:

```clarity
(contract-call? .AgriNova verify-innovation u1)
```

### Query Innovations

Get innovation details:

```clarity
(contract-call? .AgriNova get-innovation u1)
```

Get all innovations by a creator:

```clarity
(contract-call? .AgriNova get-creator-innovations 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Get innovations by category:

```clarity
(contract-call? .AgriNova get-category-innovations u1)
```

Get total innovation count:

```clarity
(contract-call? .AgriNova get-innovation-count)
```

## Contract Functions Documentation

### Public Functions

#### register-innovation

Register a new agricultural technology innovation.

**Parameters:**
- `category` (uint): Innovation category (1-3)
- `title` (string-ascii 100): Innovation title
- `description` (string-ascii 500): Detailed description
- `yield-metric` (uint): Yield performance metric
- `sustainability-metric` (uint): Sustainability score
- `scalability-metric` (uint): Scalability score

**Returns:** Innovation ID (uint)

**Requirements:**
- Protocol must be active
- Valid category must be provided
- Creator automatically set to tx-sender

#### update-innovation-metrics

Update performance metrics for an existing innovation.

**Parameters:**
- `innovation-id` (uint): ID of the innovation to update
- `yield-metric` (uint): Updated yield metric
- `sustainability-metric` (uint): Updated sustainability metric
- `scalability-metric` (uint): Updated scalability metric

**Returns:** Boolean success indicator

**Requirements:**
- Only the innovation creator can update
- Innovation must exist
- Protocol must be active

#### verify-innovation

Mark an innovation as verified.

**Parameters:**
- `innovation-id` (uint): ID of the innovation to verify

**Returns:** Boolean success indicator

**Requirements:**
- Caller must be contract owner or authorized verifier
- Innovation must exist
- Protocol must be active

#### add-verifier

Authorize a new verifier address.

**Parameters:**
- `verifier` (principal): Address to authorize as verifier

**Returns:** Boolean success indicator

**Requirements:**
- Only contract owner can add verifiers

#### remove-verifier

Remove verifier authorization.

**Parameters:**
- `verifier` (principal): Address to deauthorize

**Returns:** Boolean success indicator

**Requirements:**
- Only contract owner can remove verifiers

#### toggle-protocol

Activate or deactivate the protocol.

**Parameters:**
- `active` (bool): Protocol active status

**Returns:** Boolean success indicator

**Requirements:**
- Only contract owner can toggle protocol

### Read-Only Functions

#### get-innovation

Retrieve innovation details by ID.

**Parameters:**
- `innovation-id` (uint): Innovation ID

**Returns:** Optional innovation data

#### get-creator-innovations

Get list of innovation IDs created by an address.

**Parameters:**
- `creator` (principal): Creator address

**Returns:** List of innovation IDs (max 100)

#### get-category-innovations

Get list of innovation IDs in a category.

**Parameters:**
- `category` (uint): Category identifier

**Returns:** List of innovation IDs (max 200)

#### get-innovation-count

Get total number of registered innovations.

**Returns:** Total count (uint)

#### is-verifier

Check if an address is an authorized verifier.

**Parameters:**
- `address` (principal): Address to check

**Returns:** Boolean verification status

#### is-protocol-active

Check if the protocol is currently active.

**Returns:** Boolean active status

## Deployment Guide

### Local Development Deployment

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .AgriNova is-protocol-active)
```

### Testnet Deployment

1. Configure your Clarinet.toml for testnet deployment

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p <deployment-plan> --testnet
```

### Mainnet Deployment

1. Review and audit the contract thoroughly

2. Configure mainnet deployment settings

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p <deployment-plan> --mainnet
```

## Data Structure

### Innovation Object

```clarity
{
    creator: principal,              ;; Innovation creator address
    category: uint,                  ;; Category identifier (1-3)
    title: (string-ascii 100),       ;; Innovation title
    description: (string-ascii 500), ;; Detailed description
    metrics-yield: uint,             ;; Yield performance metric
    metrics-sustainability: uint,    ;; Sustainability score
    metrics-scalability: uint,       ;; Scalability score
    timestamp: uint,                 ;; Block height at registration
    verified: bool                   ;; Verification status
}
```

## Security Notes

### Access Control

- **Contract Owner**: Only the contract deployer can add/remove verifiers and toggle protocol status
- **Innovation Creators**: Only the creator of an innovation can update its metrics
- **Verifiers**: Authorized verifiers and the contract owner can verify innovations
- **Protocol Status**: All state-changing operations require the protocol to be active

### Limitations

- Maximum 100 innovations per creator
- Maximum 200 innovations per category
- Title limited to 100 ASCII characters
- Description limited to 500 ASCII characters
- Once verified, innovations cannot be unverified

### Best Practices

1. **Verify Before Registering**: Ensure all metrics are accurate before registration
2. **Regular Updates**: Keep innovation metrics current through the update function
3. **Verification Process**: Establish clear criteria for innovation verification
4. **Metric Standardization**: Use consistent scales for all performance metrics
5. **Category Selection**: Choose the most appropriate category for each innovation

## Testing

Run the test suite:

```bash
npm test
```

Run Clarinet check for syntax validation:

```bash
clarinet check
```

## Project Structure

```
AgriNova/
├── AgriNova_contract/
│   ├── contracts/
│   │   └── AgriNova.clar          # Main smart contract
│   ├── tests/
│   │   └── AgriNova.test.ts       # Contract tests
│   ├── settings/
│   ├── Clarinet.toml              # Clarinet configuration
│   ├── package.json               # Node dependencies
│   ├── tsconfig.json              # TypeScript configuration
│   └── vitest.config.js           # Test configuration
└── README.md                      # This file
```

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass before submitting
2. Code follows Clarity best practices
3. Documentation is updated for new features
4. Security considerations are addressed

## License

[Specify your license here]

## Contact

[Add contact information or links to project resources]

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
