# Merge-Conflict-Mediator

## Overview

Merge-Conflict-Mediator is a Clarity smart contract system designed to resolve Git merge conflicts with diplomatic, blame-free suggestions. This decentralized solution analyzes conflicting code changes and provides intelligent resolution recommendations while maintaining transparency and auditability on the blockchain.

## Description

The system resolves Git wars with diplomatic suggestions and blame-free language, helping development teams navigate merge conflicts with confidence and clarity.

## Architecture

This project consists of two complementary smart contracts:

### 1. conflict-intention-parser
Infers what each side was trying to accomplish from diff context. This contract analyzes code changes, commit messages, and contextual information to understand the intent behind conflicting modifications.

**Key Features:**
- Parses diff context and extracts meaningful patterns
- Identifies developer intent from code changes
- Stores conflict analysis on-chain for transparency
- Provides structured data for resolution scoring

### 2. resolution-confidence-scorer
Rates auto-merge safety and flags when human judgment is required. This contract evaluates potential resolutions and assigns confidence scores to help teams make informed decisions.

**Key Features:**
- Calculates safety scores for automated merges
- Flags high-risk conflicts requiring human review
- Tracks resolution success rates
- Provides actionable recommendations

## Technical Stack

- **Language:** Clarity
- **Platform:** Stacks Blockchain
- **Development Tool:** Clarinet
- **Testing Framework:** Vitest

## Project Structure

```
Merge-Conflict-Mediator/
├── contracts/
│   ├── conflict-intention-parser.clar
│   └── resolution-confidence-scorer.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for testing)

### Setup
```bash
git clone <repository-url>
cd Merge-Conflict-Mediator
npm install
```

## Usage

### Check Contracts
```bash
clarinet check
```

### Run Tests
```bash
npm test
```

### Deploy to Devnet
```bash
clarinet integrate
```

## Contract Interactions

### conflict-intention-parser
- Submit conflict context for analysis
- Retrieve parsed intent data
- Query historical conflict patterns

### resolution-confidence-scorer
- Request confidence scores for proposed resolutions
- Get safety ratings for auto-merge candidates
- Access resolution recommendations

## Development Workflow

1. Main branch contains initialization files and documentation
2. Development branch contains active contract development
3. All contracts are tested with `clarinet check` before commits
4. Pull requests require passing tests and clean syntax

## Contributing

1. Fork the repository
2. Create a feature branch from `development`
3. Make your changes with proper tests
4. Run `clarinet check` to ensure validity
5. Submit a pull request

## Security Considerations

- All conflict data is stored on-chain for transparency
- Smart contracts are immutable once deployed
- Confidence scores are deterministic and auditable
- No cross-contract dependencies to minimize attack surface

## License

This project is open source and available for community use.

## Contact

For questions or contributions, please open an issue on GitHub.

---

**Built with Clarity on Stacks Blockchain**
