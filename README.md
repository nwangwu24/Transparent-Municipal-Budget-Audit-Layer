# 🏛️ Transparent Municipal Budget Audit Layer

> 🔍 **Bringing accountability to public spending through blockchain transparency**

A Clarity smart contract that enables transparent municipal budget management with citizen-driven verification tools. Every dollar spent is recorded on-chain with immutable proof, empowering citizens to hold their local government accountable.

## 🌟 Features

- 📝 **Budget Proposals**: Municipal officials can submit budget proposals with detailed descriptions
- 💰 **Spending Tracking**: Record actual spending with proof hashes and recipient details  
- 🗳️ **Citizen Voting**: Community members can vote on budget proposals
- ✅ **Spending Verification**: Citizens verify spending records through collaborative auditing
- 🔒 **Immutable Records**: All data stored permanently on Stacks blockchain
- 👥 **Role Management**: Authorized officials and registered citizen verifiers

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation
```bash
git clone <repository-url>
cd Transparent-Municipal-Budget-Audit-Layer
clarinet console
```

## 📋 Usage

### For Municipal Officials

#### 1. Get Authorization
The contract owner must first authorize you as an official:
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer add-authorized-official 'SP1EXAMPLE...)
```

#### 2. Create Budget Proposal
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer 
    create-budget-proposal 
    "New Park Construction" 
    "Building a community park on Main Street with playground equipment" 
    u500000 
    "Infrastructure")
```

#### 3. Record Spending
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer 
    record-spending 
    u1 
    "Purchased playground equipment from ABC Company" 
    u150000 
    "ABC Playground Equipment Co" 
    "a1b2c3d4e5f6...")
```

### For Citizens

#### 1. Register as Verifier
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer register-as-verifier)
```

#### 2. Vote on Budget Proposals
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer vote-on-proposal u1 true)
```

#### 3. Verify Spending Records
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer 
    verify-spending 
    u1 
    true 
    "Receipts verified, legitimate purchase")
```

## 🔍 Query Functions

### View Budget Proposal
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer get-budget-proposal u1)
```

### View Spending Record
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer get-spending-record u1)
```

### Check Contract Stats
```clarity
(contract-call? .Transparent-Municipal-Budget-Audit-Layer get-contract-info)
```

## 🏗️ Contract Architecture

### Data Structures

- **Budget Proposals**: Title, description, amount, category, official, timestamps, voting results
- **Spending Records**: Linked to proposals, includes proof hash, recipient, verification status
- **Verifications**: Citizen votes on proposals and spending record validations
- **Role Management**: Authorized officials and registered citizen verifiers

### Key Functions

| Function | Purpose | Access |
|----------|---------|---------|
| `create-budget-proposal` | Submit new budget proposal | Authorized Officials |
| `record-spending` | Log spending against proposals | Authorized Officials |
| `vote-on-proposal` | Vote on budget proposals | Registered Citizens |
| `verify-spending` | Verify spending legitimacy | Registered Citizens |
| `register-as-verifier` | Become a citizen verifier | Anyone |

## 🛡️ Security Features

- ✅ **Role-based access control** for officials and verifiers
- ✅ **Proof hash validation** for spending records
- ✅ **One vote per citizen** per proposal/spending record
- ✅ **Immutable audit trail** of all transactions
- ✅ **Amount validation** against budget limits

## 🌍 Impact

This smart contract enables:

- 📊 **Real-time budget transparency**
- 🤝 **Community engagement** in municipal decisions  
- 🔍 **Fraud detection** through crowd-sourced verification
- 📈 **Increased public trust** in local government
- 💡 **Data-driven policy** making

## 🧪 Testing

```bash
clarinet test
```

## 📄 License

MIT License - See LICENSE file for details

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

*Built with ❤️ for government transparency and civic accountability*
