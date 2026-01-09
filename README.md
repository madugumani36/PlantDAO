PlantDAO is a decentralized autonomous organization focused on funding verified conservation work through blockchain-based grants. Our smart contract system enables transparent, accountable, and efficient distribution of funds for reforestation and environmental conservation projects.

## Overview

The PlantDAO system allows:
- **Conservation Organizations** to submit grant proposals for reforestation projects
- **Community Members** to stake STX tokens and participate in governance
- **Verifiers** to validate and approve completed conservation work
- **Transparent Fund Management** through on-chain tracking of all grants and milestones

## Key Features

### 🏛️ Decentralized Governance
- Community-driven decision making through STX token staking
- Weighted voting based on stake amount and participation history
- Democratic approval process for grant proposals

### 💰 Grant Management
- Structured grant lifecycle from proposal to completion
- Milestone-based fund distribution
- Automatic fund release upon verification
- Emergency fund recovery mechanisms

### 🌍 Conservation Verification
- Multi-step verification process for environmental impact
- Authorized verifier network
- Evidence-based approval system
- Transparent reporting of conservation outcomes

### 📊 Treasury Management
- Community-controlled treasury funds
- Secure fund allocation and distribution
- Real-time tracking of grant utilization
- Automated compliance and reporting

## Smart Contract Architecture

### Core Functions

#### Grant Proposal System
- `submit-proposal`: Submit new conservation grant proposals
- `vote-on-proposal`: Community voting on pending proposals
- `approve-proposal`: Final approval and fund allocation

#### Milestone Management
- `submit-milestone`: Conservation organizations submit completed work
- `verify-milestone`: Verifiers validate milestone completion
- `release-funds`: Automatic fund release upon verification

#### Governance & Staking
- `stake-tokens`: Stake STX to participate in governance
- `unstake-tokens`: Withdraw staked tokens (with cooldown period)
- `delegate-voting`: Delegate voting power to trusted community members

#### Treasury Operations
- `contribute-funds`: Add funds to the community treasury
- `withdraw-treasury`: Emergency treasury operations (governance required)
- `update-settings`: Modify system parameters through governance

## Grant Lifecycle

1. **Proposal Submission**: Conservation organization submits detailed project proposal
2. **Community Review**: 14-day review period for community feedback
3. **Voting Phase**: 7-day voting period for staked community members
4. **Approval & Funding**: Approved projects receive initial milestone funding
5. **Work Execution**: Organizations execute conservation work
6. **Milestone Submission**: Submit evidence of completed work
7. **Verification**: Authorized verifiers review and approve milestones
8. **Fund Release**: Automatic release of next milestone payment
9. **Project Completion**: Final verification and reporting

## Technical Specifications

- **Blockchain**: Stacks blockchain using Clarity smart contracts
- **Token Standard**: STX for staking and governance
- **Minimum Proposal Amount**: 1,000 STX
- **Maximum Grant Size**: 100,000 STX per project
- **Voting Period**: 7 days
- **Verification Timeout**: 30 days per milestone
- **Stake Cooldown**: 14 days for unstaking

## Security Features

- **Multi-signature Requirements**: Large transactions require multiple approvals
- **Time Locks**: Critical operations have mandatory waiting periods
- **Emergency Pause**: Governance can pause system in case of emergencies
- **Fund Recovery**: Unclaimed funds can be recovered after timeout periods
- **Slashing Protection**: Safeguards against malicious verifier behavior

## Getting Started

### For Conservation Organizations
1. Review grant guidelines and requirements
2. Prepare detailed project proposal with milestones
3. Submit proposal through the smart contract
4. Engage with community during review period
5. Execute approved project work
6. Submit milestone evidence for verification

### For Community Members
1. Acquire STX tokens for staking
2. Stake tokens to participate in governance
3. Review and vote on active proposals
4. Monitor project progress and outcomes
5. Participate in system governance decisions

### For Verifiers
1. Apply for verifier status through governance
2. Review and validate milestone submissions
3. Provide detailed verification reports
4. Maintain reputation through accurate assessments

## Development

### Prerequisites
- Clarinet CLI
- Node.js 16+
- Stacks Wallet for testing

### Installation
```bash
git clone https://github.com/plantdao/smart-contracts
cd PlantDAO
clarinet check
```

### Testing
```bash
clarinet test
```

### Deployment
```bash
clarinet deploy --network testnet
```

## Governance

PlantDAO operates as a decentralized autonomous organization where all major decisions are made through community governance:

- **Proposal Threshold**: 1% of total staked tokens required to submit governance proposals
- **Voting Period**: 14 days for governance decisions
- **Quorum Requirement**: 10% of staked tokens must participate
- **Approval Threshold**: 60% majority required for approval

## Tokenomics

- **Staking Rewards**: Active governance participants earn rewards
- **Verification Incentives**: Verifiers receive compensation for accurate assessments
- **Treasury Growth**: Portion of platform fees contributes to treasury
- **Sustainable Funding**: Long-term model for continuous conservation funding

## Environmental Impact

PlantDAO aims to make measurable environmental impact through:
- **Verified Reforestation**: Only funding projects with verified tree planting
- **Carbon Sequestration**: Tracking and reporting carbon capture outcomes
- **Biodiversity Conservation**: Supporting projects that protect endangered ecosystems
- **Community Engagement**: Empowering local communities in conservation efforts

## Contributing

We welcome contributions from developers, conservationists, and community members:

1. Fork the repository
2. Create a feature branch
3. Implement changes with tests
4. Submit pull request with detailed description
5. Participate in code review process

## License

MIT License - see LICENSE file for details

## Contact

- Website: https://plantdao.org
- Twitter: @PlantDAO
- Discord: https://discord.gg/plantdao
- Email: contact@plantdao.org

## Roadmap

### Phase 1 (Current)
- ✅ Core smart contract development
- ✅ Basic governance implementation
- ✅ Grant proposal system

### Phase 2 (Next)
- 🔄 Verifier network expansion
- 🔄 Mobile application development
- 🔄 Integration with satellite monitoring

### Phase 3 (Future)
- 📋 Cross-chain expansion
- 📋 Carbon credit marketplace
- 📋 AI-powered impact verification

---

*Together, we can create a sustainable future through verified conservation work and blockchain technology.* 🌍🌱