# Laptop Battery Integrity Tester

## Overview

The Laptop Battery Integrity Tester is a blockchain-based system that proves the fundamental truth: **100% battery means 37% under real conditions**. This smart contract suite provides cryptographic proof of battery degradation and system resource consumption patterns.

## Problem Statement

Modern laptop batteries claim to be at "100% charge," yet real-world usage reveals a harsh reality:
- Opening multiple Chrome tabs converts battery capacity directly into heat
- Sleep mode becomes an active party rather than a restful hibernation
- The gap between reported and actual battery capacity is never properly documented

This project brings transparency and immutability to battery performance metrics through blockchain technology.

## Architecture

The system consists of two primary smart contracts:

### 1. Chrome Tab Thermodynamics Contract
Tracks and measures the conversion efficiency of browser tabs into thermal energy. This contract:
- Records tab opening events and their energy impact
- Calculates heat generation with Nobel Prize-worthy precision
- Maintains a ledger of tab-to-heat conversion ratios
- Provides proof of thermodynamic inefficiency

### 2. Sleep Mode Insomniac Contract
Monitors and documents the paradox of laptop sleep behavior. This contract:
- Tracks "lid-closed" events versus actual system activity
- Records background processes that refuse to sleep
- Documents battery drain during alleged "sleep" periods
- Proves that sleep mode is merely a suggestion, not a command

## Key Features

- **Immutable Records**: All battery performance data is stored permanently on the blockchain
- **Transparent Metrics**: No more hiding behind vague "battery health" percentages
- **Proof of Inefficiency**: Mathematical proof that modern laptops convert battery into heat faster than expected
- **Decentralized Truth**: Community-verified battery performance metrics

## Use Cases

1. **Consumer Protection**: Provide evidence for warranty claims and manufacturer accountability
2. **Research Data**: Academic studies on real-world battery performance vs. specifications
3. **Product Reviews**: Data-backed laptop reviews with actual battery performance metrics
4. **Developer Insights**: Understanding resource consumption patterns of applications

## Technical Stack

- **Language**: Clarity (Stacks Blockchain)
- **Development Tool**: Clarinet
- **Testing Framework**: Vitest
- **Smart Contract Platform**: Stacks 2.0

## Project Structure

```
Laptop-Battery-Integrity-Tester/
├── contracts/
│   ├── chrome-tab-thermodynamics.clar
│   └── sleep-mode-insomniac.clar
├── tests/
│   ├── chrome-tab-thermodynamics.test.ts
│   └── sleep-mode-insomniac.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v14 or higher
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone https://github.com/balkisuabdullahi6478-art/Laptop-Battery-Integrity-Tester.git

# Navigate to project directory
cd Laptop-Battery-Integrity-Tester

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm test

# Open Clarinet console
clarinet console
```

## Smart Contract Details

### Chrome Tab Thermodynamics

**Key Functions:**
- `record-tab-opening`: Log a new tab event with metadata
- `calculate-heat-generated`: Compute thermal output from tab activity
- `get-total-tabs-opened`: Retrieve cumulative tab count
- `get-efficiency-ratio`: Calculate the tabs-to-heat conversion efficiency

### Sleep Mode Insomniac

**Key Functions:**
- `record-sleep-event`: Log when lid is closed
- `record-wake-activity`: Log background activity during "sleep"
- `calculate-drain-rate`: Compute battery drain during sleep mode
- `get-sleep-integrity-score`: Calculate how "asleep" the laptop really was

## Contributing

Contributions are welcome! Whether you've discovered new battery inefficiency patterns or want to add monitoring for other resource-hungry applications, please feel free to:

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## Testing

```bash
# Run all tests
npm test

# Run specific contract tests
npm test chrome-tab-thermodynamics
npm test sleep-mode-insomniac
```

## Deployment

The contracts can be deployed to:
- **Devnet**: For local development and testing
- **Testnet**: For public testing with test STX tokens
- **Mainnet**: For production deployment

Refer to Clarinet documentation for deployment procedures.

## License

MIT License - Feel free to use this to prove your battery's betrayal

## Acknowledgments

- Every laptop user who has experienced the "100% means 37%" phenomenon
- Chrome developers for creating the ultimate battery drain simulator
- Hardware manufacturers for their creative interpretation of "sleep mode"

## Support

For issues, questions, or battery-related existential crises:
- Open an issue on GitHub
- Check existing issues for similar problems
- Review the Clarinet documentation

---

**Remember**: Your battery may claim 100%, but the blockchain never lies.
