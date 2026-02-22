# Merge Conflict Relationship Counseling Bot

## Overview

The **Merge Conflict Relationship Counseling Bot** is a Clarity smart contract system designed to mediate Git collaboration disputes and track the social dynamics of version control conflicts. This project brings therapeutic intervention to your development workflow by quantifying the interpersonal damage caused by common Git disasters and monitoring the intensity of technical debates that derail productivity.

## Problem Statement

Software development teams often experience relationship strain due to version control conflicts. When `git merge` results in `<<<<<<< HEAD` and tensions rise, professional relationships suffer. This system provides data-driven insights into:

- **Social Impact of Force Pushes**: Measuring the friendship destruction caused by obliterating a coworker's commits, especially at inopportune times like 4:59 PM on Friday
- **Debate Intensity Tracking**: Monitoring unproductive religious wars between rebase and merge advocates that consume Slack channels but accomplish zero actual work

## Architecture

This system consists of two independent smart contracts:

### 1. Force Push Friendship Destruction Impact Contract
Calculates and tracks the social damage metrics when developers force push changes that destroy their teammates' work.

**Key Features:**
- Records force push incidents with timestamp, perpetrator, and victim data
- Calculates damage scores based on timing, branch importance, and work lost
- Maintains a leaderboard of most destructive force pushers
- Provides reputation scoring for team harmony analysis

### 2. Rebase vs Merge Religious War Intensity Contract
Tracks and quantifies the heated debates about Git workflow strategies that accomplish nothing productive.

**Key Features:**
- Logs debate sessions with participant tracking
- Measures argument intensity based on message volume and duration
- Tracks productivity loss metrics
- Identifies most passionate debaters and repeat offenders

## Smart Contract Design

Both contracts are implemented in Clarity and follow these principles:

- **Autonomous Operation**: No cross-contract dependencies or trait usage
- **Data Integrity**: Immutable incident records with tamper-proof tracking
- **Transparency**: All metrics and incidents are publicly queryable
- **Decentralization**: Community-driven reputation system without central authority

## Technology Stack

- **Language**: Clarity (Stacks Blockchain)
- **Development Framework**: Clarinet
- **Testing**: Clarinet Test Framework
- **Blockchain**: Stacks (Bitcoin-anchored smart contracts)

## Use Cases

### 1. Team Harmony Monitoring
Development managers can query the contracts to identify:
- Developers with repeated force push violations
- Teams with excessive workflow debate overhead
- Patterns of conflict escalation requiring intervention

### 2. Incident Documentation
Create immutable records of:
- Git disasters with quantified impact
- Technical debates with productivity cost calculations
- Team dynamics trends over time

### 3. Gamification and Awareness
Use leaderboards and metrics to:
- Encourage better Git hygiene through transparency
- Foster awareness of collaboration costs
- Inject humor into serious version control education

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for contract deployment
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Merge-Conflict-Relationship-Counseling-Bot

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local development environment
clarinet integrate
```

### Contract Deployment

```bash
# Deploy to testnet
clarinet deployments generate --testnet
clarinet deployments apply --testnet

# Deploy to mainnet
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Contract Interaction Examples

### Recording a Force Push Incident
```clarity
(contract-call? .force-push-friendship-destruction-impact 
  record-incident 
  u1709222400 ;; timestamp
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 ;; perpetrator
  'SP3FGQ8Z7JY9BWYZ5WM53E0M9NK7WHJF0691NZ159 ;; victim
  u100 ;; commits-destroyed
  true) ;; is-friday-evening
```

### Logging a Debate Session
```clarity
(contract-call? .rebase-vs-merge-religious-war-intensity
  log-debate
  u60 ;; duration-minutes
  u47 ;; message-count
  (list 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
        'SP3FGQ8Z7JY9BWYZ5WM53E0M9NK7WHJF0691NZ159))
```

## Project Structure

```
Merge-Conflict-Relationship-Counseling-Bot/
├── contracts/
│   ├── force-push-friendship-destruction-impact.clar
│   └── rebase-vs-merge-religious-war-intensity.clar
├── tests/
│   ├── force-push-friendship-destruction-impact_test.ts
│   └── rebase-vs-merge-religious-war-intensity_test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/force-push-friendship-destruction-impact_test.ts
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Write tests for new functionality
4. Ensure all tests pass (`clarinet check && clarinet test`)
5. Commit changes with descriptive messages
6. Push to your branch
7. Open a Pull Request

## Security Considerations

- All contract functions include proper authorization checks
- Input validation prevents malicious data injection
- Immutable records prevent historical manipulation
- No private keys or sensitive data stored on-chain

## Future Enhancements

- Integration with GitHub webhooks for automatic incident reporting
- Slack bot for real-time conflict mediation suggestions
- Machine learning models for predicting team conflict probability
- Token-based incentive system for collaborative behavior
- Cross-chain incident correlation with other development metrics

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built on the Stacks blockchain for Bitcoin-level security
- Inspired by real developer pain points and humorous therapy
- Dedicated to all developers who have lost commits to force pushes

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Join our Discord community
- Contact the development team

---

**Disclaimer**: This project is intended for educational and humorous purposes. While metrics are tracked on-chain, please resolve actual team conflicts through professional communication and established conflict resolution processes.
