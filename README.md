# EcoRewards - Carbon Credit Marketplace on Stacks

## Overview

EcoRewards is a decentralized carbon offsetting platform built on the Stacks blockchain that enables individuals and organizations to offset their carbon footprint while earning verifiable carbon credits. The platform creates transparency in environmental impact through blockchain technology.

## Core Features

### Carbon Offsetting
- Offset your carbon footprint by locking STX tokens
- Receive carbon credit tokens proportional to your offset amount
- Support various environmental projects (reforestation, renewable energy, ocean cleanup)
- Track your environmental impact on an immutable ledger

### Weekly Streak System
The platform tracks consecutive weekly participation to encourage sustained environmental action. Users who maintain regular offsetting patterns build longer streaks, demonstrating commitment to environmental causes.

### Eco Bonus Program
Users who offset significant amounts of carbon (15x the minimum threshold) become eligible for bonus carbon credits. This one-time bonus rewards major environmental contributors with 12% additional credits.

## Technical Specifications

### Smart Contract Components

**Fungible Token**: `carbon-credit`
- Represents verified carbon offset credits
- Minted 1:1 with STX offset amount
- Tradeable and transferable

**Data Structures**:
- `offsetter-stats`: Tracks user offset history and bonuses
- `offset-ledger`: Permanent record of all carbon offset transactions

### Minimum Offset Amount
Default: 0.5 STX (500,000 microSTX)
- Configurable by contract owner
- Ensures meaningful environmental impact per transaction

## Getting Started

### Prerequisites
- Stacks wallet (Hiro, Xverse, or Leather)
- STX tokens for carbon offsetting
- Basic understanding of blockchain transactions

### Offsetting Carbon

```clarity
(contract-call? .eco-rewards offset-carbon u1000000 (some "reforestation"))
```

Parameters:
- `amount`: STX amount in microSTX (1 STX = 1,000,000 microSTX)
- `project`: Optional project type (up to 64 characters)

### Claiming Eco Bonus

```clarity
(contract-call? .eco-rewards claim-eco-bonus)
```

Requirements:
- Total offset ≥ 15x minimum amount
- Bonus not previously claimed

## Read-Only Functions

### Check Your Profile
```clarity
(contract-call? .eco-rewards get-offsetter-profile 'SP...)
```

Returns:
- Total carbon offset
- Number of offset transactions
- Last offset block height
- Bonus redemption status
- Current weekly streak

### Platform Statistics
```clarity
(contract-call? .eco-rewards get-platform-stats)
```

Provides global metrics including total carbon offset, active users, and system status.

## Administrative Functions

### Set Minimum Offset
```clarity
(contract-call? .eco-rewards set-minimum-offset u750000)
```

### System Pause Toggle
Emergency function to pause all offsetting operations during maintenance or security concerns.

### Withdraw Funds
```clarity
(contract-call? .eco-rewards withdraw-funds u5000000)
```

## Error Codes

| Code | Description |
|------|-------------|
| u200 | Not authorized (admin only) |
| u201 | Amount below minimum threshold |
| u202 | Invalid action attempted |
| u203 | Eco bonus already redeemed |
| u205 | System paused for maintenance |
| u207 | Insufficient carbon credits |
| u209 | Record not found |
| u210 | Zero amount not allowed |

## Environmental Impact

EcoRewards partners with verified carbon offset projects worldwide:
- **Reforestation**: Tree planting initiatives in deforested regions
- **Renewable Energy**: Solar and wind farm development
- **Ocean Cleanup**: Marine plastic removal operations
- **Methane Capture**: Converting waste emissions to energy

Every STX locked represents a commitment to measurable environmental benefit.

## Security Considerations

- Contract ownership is immutable (set at deployment)
- All offset transactions are permanently recorded
- System pause mechanism for emergency situations
- Bonus claims are one-time only per address

## Roadmap

**Q4 2025**
- NFT certificates for major offsetters
- Integration with carbon project verifiers
- Mobile app launch

**Q1 2026**
- Corporate offset programs
- Carbon credit trading marketplace
- DAO governance transition

**Q2 2026**
- Cross-chain carbon credit bridges
- Real-world impact reporting dashboard

## Contributing

We welcome contributions from developers passionate about climate action:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add carbon project verification'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Testing

```bash
clarinet test
```

Run the comprehensive test suite covering:
- Carbon offsetting flows
- Streak calculation accuracy
- Bonus eligibility verification
- Administrative controls
