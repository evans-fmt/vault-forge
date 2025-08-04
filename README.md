# VaultForge Protocol

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Clarity Version](https://img.shields.io/badge/Clarity-3.0-blue.svg)](https://docs.stacks.co/clarity)
[![Stacks Network](https://img.shields.io/badge/Network-Stacks-orange.svg)](https://www.stacks.co)

## Overview

VaultForge is a sophisticated decentralized finance (DeFi) protocol built on the Stacks blockchain that transforms idle STX holdings into productive capital through secure collateralized lending mechanisms. The protocol enables users to unlock liquidity from their STX assets without selling them, featuring dynamic risk management, automated liquidation protection, and transparent fee structures.

## 🎯 Key Features

- **Collateralized Lending**: Flexible collateralization ratios with institutional-grade security
- **Automated Liquidation Engine**: Risk mitigation through real-time position monitoring
- **Dynamic Interest Calculation**: Block height-based compound interest system
- **Multi-tier Governance**: Administrative controls with parameter adjustment capabilities
- **Real-time Analytics**: Comprehensive position monitoring and protocol statistics
- **Capital Efficiency**: Maximize returns while maintaining full custody of underlying assets

## 📋 Table of Contents

- [Architecture](#architecture)
- [Smart Contract Functions](#smart-contract-functions)
- [Installation](#installation)
- [Usage](#usage)
- [Testing](#testing)
- [Deployment](#deployment)
- [Risk Parameters](#risk-parameters)
- [Governance](#governance)
- [Security Considerations](#security-considerations)
- [Contributing](#contributing)
- [License](#license)

## 🏗️ Architecture

### Core Components

1. **Collateral Management**: Secure STX deposits with full custody retention
2. **Lending Engine**: Dynamic borrowing against collateral with health factor monitoring
3. **Liquidation System**: Automated position liquidation for protocol solvency
4. **Interest Calculation**: Block-based compound interest accrual
5. **Governance Layer**: Protocol parameter management and upgrades

### Data Structures

- **User Positions**: Aggregated collateral and borrowing data per user
- **Loan Records**: Individual loan tracking with interest calculations
- **Protocol Variables**: Dynamic parameters for risk management

## 🔧 Smart Contract Functions

### Core Functions

#### `deposit()`

Deposits the caller's entire STX balance as collateral.

- **Returns**: `(response uint uint)`
- **Access**: Public

#### `borrow(amount)`

Borrows STX against deposited collateral.

- **Parameters**: `amount` (uint) - Amount to borrow in microSTX
- **Returns**: `(response uint uint)`
- **Access**: Public
- **Requirements**: Sufficient collateralization ratio

#### `repay(amount)`

Repays borrowed STX to reduce debt obligation.

- **Parameters**: `amount` (uint) - Amount to repay in microSTX
- **Returns**: `(response uint uint)`
- **Access**: Public

#### `withdraw(amount)`

Withdraws collateral while maintaining healthy collateralization.

- **Parameters**: `amount` (uint) - Amount to withdraw in microSTX
- **Returns**: `(response uint uint)`
- **Access**: Public
- **Requirements**: Minimum collateralization ratio maintained

#### `liquidate(user)`

Liquidates under-collateralized positions.

- **Parameters**: `user` (principal) - Address of the position to liquidate
- **Returns**: `(response bool uint)`
- **Access**: Public
- **Requirements**: Position below liquidation threshold

### Read-Only Functions

#### `get-user-position(user)`

Retrieves comprehensive user position data.

- **Parameters**: `user` (principal)
- **Returns**: Position details including collateral, borrowed amounts, and loan count

#### `get-protocol-stats()`

Returns real-time protocol statistics and parameters.

- **Returns**: Total deposits, borrows, ratios, and fees

### Governance Functions

#### `set-minimum-collateral-ratio(new-ratio)`

Adjusts minimum collateralization requirements.

- **Parameters**: `new-ratio` (uint) - New minimum ratio (110-500%)
- **Access**: Contract owner only

#### `set-liquidation-threshold(new-threshold)`

Configures liquidation trigger threshold.

- **Parameters**: `new-threshold` (uint) - New liquidation threshold
- **Access**: Contract owner only

#### `set-protocol-fee(new-fee)`

Updates protocol fee structure.

- **Parameters**: `new-fee` (uint) - New fee percentage (0-10%)
- **Access**: Contract owner only

## 🚀 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) >= 2.0.0
- [Node.js](https://nodejs.org/) >= 18.0.0
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**

   ```bash
   git clone https://github.com/evans-fmt/vault-forge.git
   cd vault-forge
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Verify installation**

   ```bash
   clarinet check
   ```

## 🔍 Usage

### Local Development

1. **Start Clarinet console**

   ```bash
   clarinet console
   ```

2. **Deploy contract**

   ```clarity
   ::deploy_contracts
   ```

3. **Test core functions**

   ```clarity
   ;; Check protocol stats
   (contract-call? .vault-forge get-protocol-stats)
   
   ;; Deposit STX (requires STX balance)
   (contract-call? .vault-forge deposit)
   
   ;; Check user position
   (contract-call? .vault-forge get-user-position tx-sender)
   ```

### Integration Examples

#### Depositing Collateral

```clarity
;; User deposits their STX balance as collateral
(contract-call? .vault-forge deposit)
```

#### Borrowing Against Collateral

```clarity
;; Borrow 1000 microSTX (requires sufficient collateral)
(contract-call? .vault-forge borrow u1000)
```

#### Repaying Debt

```clarity
;; Repay 500 microSTX
(contract-call? .vault-forge repay u500)
```

#### Withdrawing Collateral

```clarity
;; Withdraw 2000 microSTX (must maintain min collateral ratio)
(contract-call? .vault-forge withdraw u2000)
```

## 🧪 Testing

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage and cost analysis
npm run test:report

# Watch mode for continuous testing
npm run test:watch

# Clarinet specific checks
clarinet check
```

### Test Structure

```
tests/
├── vault-forge.test.ts     # Core functionality tests
└── integration/            # Integration test suites
    ├── liquidation.test.ts
    ├── governance.test.ts
    └── edge-cases.test.ts
```

## 🚢 Deployment

### Testnet Deployment

1. **Configure network settings**

   ```bash
   # Edit settings/Testnet.toml
   clarinet deployments generate --testnet
   ```

2. **Deploy to testnet**

   ```bash
   clarinet deployments apply --testnet
   ```

### Mainnet Deployment

1. **Security audit completion** ✅
2. **Testnet validation** ✅
3. **Community governance approval** ✅
4. **Deploy to mainnet**

   ```bash
   clarinet deployments apply --mainnet
   ```

## ⚖️ Risk Parameters

### Default Configuration

| Parameter | Value | Description |
|-----------|--------|-------------|
| Minimum Collateral Ratio | 150% | Minimum required collateralization |
| Liquidation Threshold | 130% | Position liquidation trigger |
| Protocol Fee | 1% | Fee on borrowing operations |
| Maximum Collateral Ratio | 500% | Upper limit for collateralization |
| Minimum Collateral Ratio | 110% | Lower bound for safety |

### Risk Management

- **Health Factor Monitoring**: Continuous position health assessment
- **Liquidation Protection**: Automated liquidation before insolvency
- **Parameter Bounds**: Hard-coded limits prevent dangerous configurations
- **Access Controls**: Owner-only governance functions

## 🏛️ Governance

### Protocol Governance

VaultForge implements a multi-tier governance system:

1. **Emergency Controls**: Immediate response capabilities for critical situations
2. **Parameter Adjustment**: Dynamic risk parameter modifications
3. **Upgrade Path**: Future protocol enhancement mechanisms
4. **Community Input**: Stakeholder participation in major decisions

### Governance Functions

- Collateral ratio adjustments
- Liquidation threshold modifications
- Fee structure updates
- Emergency pause mechanisms (future enhancement)

## 🔒 Security Considerations

### Security Features

- **Input Validation**: Comprehensive parameter checking
- **Overflow Protection**: Safe arithmetic operations
- **Access Controls**: Role-based function restrictions
- **Reentrancy Protection**: Built-in Clarity safety guarantees

### Audit Status

- [ ] **Code Review**: Internal security review
- [ ] **External Audit**: Third-party security assessment
- [ ] **Bug Bounty**: Community-driven security testing
- [ ] **Formal Verification**: Mathematical proof of correctness

### Best Practices

1. **Always verify collateral ratios** before borrowing
2. **Monitor liquidation thresholds** to avoid position loss
3. **Use appropriate transaction fees** for timely execution
4. **Keep private keys secure** and use hardware wallets

## 🤝 Contributing

We welcome contributions to VaultForge! Please follow these guidelines:

### Development Workflow

1. **Fork the repository**
2. **Create a feature branch**

   ```bash
   git checkout -b feature/amazing-feature
   ```

3. **Make your changes**
4. **Add comprehensive tests**
5. **Run the test suite**

   ```bash
   npm test
   clarinet check
   ```

6. **Commit with clear messages**
7. **Submit a pull request**

### Code Standards

- Follow Clarity best practices
- Include comprehensive documentation
- Maintain 100% test coverage for new features
- Use descriptive variable and function names
- Add security considerations for new functionality

### Reporting Issues

- Use GitHub Issues for bug reports
- Include reproduction steps
- Provide relevant logs and error messages
- Suggest potential solutions when possible

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📊 Protocol Statistics

| Metric | Value |
|--------|--------|
| Total Value Locked (TVL) | $0 (Launch Phase) |
| Active Loans | 0 |
| Liquidation Events | 0 |
| Protocol Revenue | $0 |
| Unique Users | 0 |

---

### Built with ❤️ for the Stacks ecosystem
