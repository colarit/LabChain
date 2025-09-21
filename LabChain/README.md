# LabChain 🧬⚗️

**A Decentralized Science Grant Platform with Phase-Based Funding and Community Governance**

LabChain revolutionizes scientific research funding by creating a transparent, community-driven platform where researchers can propose experiments, backers can fund promising science, and results are tracked through verifiable phases on the Stacks blockchain.

---

## 🌟 Features

### For Researchers
- **Phase-Based Funding**: Break down research into manageable phases with dedicated budgets
- **Transparent Proposals**: Submit detailed thesis statements and methodology outlines
- **Progress Tracking**: Document and share results at each phase completion
- **Direct Funding**: Receive STX tokens directly upon phase completion approval

### For Backers/Funders
- **Democratic Voting**: Stake STX tokens to vote on research proposals
- **Weighted Influence**: Voting power proportional to stake amount
- **Community Governance**: 62% quorum threshold ensures community consensus
- **Risk Mitigation**: Phase-based releases reduce funding risk

### Platform Features
- **Smart Contract Security**: Built on Stacks blockchain with Clarity smart contracts
- **Decentralized Governance**: No single point of control or censorship
- **Transparent Operations**: All transactions and votes publicly verifiable
- **Anti-Spam Protection**: Minimum stake requirements prevent ballot stuffing

---

## 🏗️ Architecture

### Core Components

#### Research Grants
Each grant proposal contains:
- **Thesis Title**: Concise research objective (12+ characters)
- **Methods Outline**: Detailed experimental approach (30+ characters)
- **Total Budget**: Maximum funding amount (up to 8,000 STX)
- **Phase Structure**: Up to 6 experimental phases
- **Review Timeline**: 10-day community review period

#### Experiment Phases
Individual phases include:
- **Phase Budget**: Specific funding allocation
- **Phase Plan**: Detailed experimental procedures
- **Status Tracking**: PREPARING → PEER_REVIEW → RELEASED
- **Results Documentation**: Immutable result links

#### Community Voting
Backer participation through:
- **Minimum Stake**: 0.03 STX minimum to prevent spam
- **Binary Voting**: Endorse or express skepticism
- **Weighted Consensus**: Stake-weighted democratic decision making
- **Quorum Requirements**: 62% representation threshold

---

## 📋 Smart Contract Functions

### Public Functions

#### `propose-grant`
Submit a new research proposal
```clarity
(propose-grant 
  thesis-title 
  methods-outline 
  total-grant 
  phase-count)
```

#### `draft-experiment-phase`
Define experimental phases for approved grants
```clarity
(draft-experiment-phase 
  grant-id 
  phase-id 
  phase-budget 
  phase-plan)
```

#### `cast-backer-ballot`
Vote on research proposals with STX stake
```clarity
(cast-backer-ballot 
  grant-id 
  endorse 
  stake-amount)
```

#### `submit-results`
Upload experimental results for peer review
```clarity
(submit-results 
  grant-id 
  phase-id 
  results-link)
```

#### `authorize-phase-payout`
Release funds upon successful phase completion (admin only)
```clarity
(authorize-phase-payout 
  grant-id 
  phase-id)
```

### Read-Only Functions

#### `get-grant`
Retrieve complete grant information
```clarity
(get-grant grant-id)
```

#### `get-grant-outcome`
Check current funding status
```clarity
(get-grant-outcome grant-id)
```
Returns: `"FUNDED"` | `"REJECTED"` | `"REVIEW_ACTIVE"`

#### `get-phase`
View specific phase details
```clarity
(get-phase grant-id phase-id)
```

#### `get-backer-ballot`
Check individual voting records
```clarity
(get-backer-ballot grant-id backer-address)
```

---

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for staking/funding
- Access to Stacks blockchain (mainnet/testnet)

### Deployment
1. Deploy the LabChain smart contract to Stacks blockchain
2. Set the admin steward address during deployment
3. Configure platform parameters if needed

### For Researchers

#### Step 1: Prepare Your Proposal
- Draft a compelling thesis title (12+ characters)
- Create detailed methodology outline (30+ characters)
- Plan your experimental phases (max 6 phases)
- Calculate realistic budget requirements

#### Step 2: Submit Proposal
```clarity
(contract-call? .labchain propose-grant 
  "Novel CRISPR Applications in Plant Genetics" 
  "We will test modified Cas9 proteins on three plant species using controlled greenhouse conditions..." 
  u500000 
  u3)
```

#### Step 3: Define Experimental Phases
For each approved phase:
```clarity
(contract-call? .labchain draft-experiment-phase 
  u1 
  u0 
  u150000 
  "Phase 1: Protein synthesis and initial plant cell cultures...")
```

#### Step 4: Execute and Report
- Complete experimental work
- Submit results with documentation links
- Await community review and admin approval

### For Backers

#### Step 1: Review Proposals
- Browse active research proposals
- Evaluate methodology and feasibility
- Consider researcher track record

#### Step 2: Cast Your Vote
```clarity
(contract-call? .labchain cast-backer-ballot 
  u1 
  true 
  u100000)
```
- `grant-id`: Target research proposal
- `endorse`: true (support) or false (skeptical)
- `stake-amount`: STX amount (min 0.03 STX)

#### Step 3: Monitor Progress
- Track experimental phases
- Review submitted results
- Participate in ongoing governance

---

## 🛡️ Security Features

### Anti-Spam Measures
- **Minimum Stake Requirements**: 0.03 STX minimum prevents low-effort spam
- **One Vote Per Address**: Duplicate voting prevention
- **Time-Limited Reviews**: 10-day windows prevent indefinite delays

### Fund Protection
- **Phase-Based Releases**: Funds released incrementally based on progress
- **Community Oversight**: Democratic approval required for funding
- **Admin Checks**: Final authorization layer for fund disbursement

### Transparency
- **Public Voting Records**: All votes permanently recorded on blockchain
- **Immutable Results**: Research outcomes cannot be altered post-submission
- **Open Source**: Smart contract code publicly auditable

---

## 📊 Platform Parameters

| Parameter | Value | Description |
|-----------|--------|-------------|
| Min Backer Stake | 0.03 STX | Minimum to cast vote |
| Review Window | 10 days | Voting period duration |
| Backer Quorum | 62% | Required consensus threshold |
| Max Grant Budget | 8,000 STX | Maximum single grant funding |
| Min Thesis Length | 12 chars | Minimum title length |
| Min Methods Length | 30 chars | Minimum methodology length |
| Max Phases | 6 | Maximum experimental phases |

---

## 🔗 Integration Examples

### Web3 Frontend Integration
```javascript
// Connect to Stacks
import { StacksMainnet } from '@stacks/network';
import { makeContractCall } from '@stacks/transactions';

// Vote on proposal
const voteTransaction = await makeContractCall({
  contractAddress: 'SPXXX...', // LabChain contract address
  contractName: 'labchain',
  functionName: 'cast-backer-ballot',
  functionArgs: [uintCV(1), trueCV(), uintCV(100000)],
  network: new StacksMainnet(),
  anchorMode: AnchorMode.Any,
});
```

### Research Data Integration
```python
# Python example for result submission
import requests
from stacks_transactions import make_contract_call

def submit_research_results(grant_id, phase_id, ipfs_hash):
    # Upload data to IPFS first
    results_link = f"ipfs://{ipfs_hash}"
    
    # Submit to LabChain
    tx = make_contract_call(
        contract_address="SPXXX...",
        contract_name="labchain",
        function_name="submit-results",
        function_args=[grant_id, phase_id, results_link]
    )
    return tx
```

---
