# MunicipalBallot

A decentralized voting platform for city council elections and local ordinance decisions built on the Stacks blockchain using Clarity smart contracts.

## Description

MunicipalBallot enables secure, transparent municipal voting with comprehensive voter registration, ballot creation, and vote tallying functionality. The platform ensures election integrity through blockchain immutability while providing a user-friendly interface for municipal governance participation.

## Features

- **Voter Registration Management**: Secure voter registration and deregistration controlled by contract administrators
- **Ballot Creation**: Create customizable ballots with titles, descriptions, voting periods, and up to 10 options
- **Secure Voting**: One-vote-per-voter system with comprehensive validation checks
- **Real-time Vote Tallying**: Transparent vote counting with publicly accessible results
- **Time-based Voting Windows**: Configurable voting periods with automatic enforcement
- **Ballot Management**: Administrative controls for opening and closing ballots
- **Vote Verification**: Check voting status and retrieve individual voter choices
- **Complete Audit Trail**: All voting activities recorded on the blockchain

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Maximum Options per Ballot**: 10
- **Title Length**: Up to 100 ASCII characters
- **Description Length**: Up to 500 ASCII characters
- **Option Text Length**: Up to 50 ASCII characters per option

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd MunicipalBallot
```

2. Navigate to the contract directory:
```bash
cd MunicipalBallot_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Deploy Contract

```bash
clarinet deploy --testnet
```

### Voter Registration

```clarity
;; Register a voter (only contract owner)
(contract-call? .MunicipalBallot register-voter 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Create a Ballot

```clarity
;; Create a new ballot for city council election
(contract-call? .MunicipalBallot create-ballot
  "City Council Election 2024"
  "Vote for your preferred candidate for city council district 1"
  u1000  ;; voting duration in blocks (~1 week)
  (list "John Smith" "Jane Doe" "Bob Johnson")
)
```

### Cast a Vote

```clarity
;; Vote for option index 1 (Jane Doe) on ballot 1
(contract-call? .MunicipalBallot vote u1 u1)
```

### Check Results

```clarity
;; Get ballot results
(contract-call? .MunicipalBallot get-ballot-results u1)
```

## Contract Functions

### Public Functions

#### Administrative Functions

- `register-voter(voter: principal)` - Register a voter (owner only)
- `unregister-voter(voter: principal)` - Remove voter registration (owner only)
- `create-ballot(title, description, voting-duration, options)` - Create new ballot (owner only)
- `close-ballot(ballot-id: uint)` - Manually close ballot (owner only)

#### Voting Functions

- `vote(ballot-id: uint, option-index: uint)` - Cast vote on specified ballot

### Read-Only Functions

#### Voter Information
- `is-voter-registered(voter: principal)` - Check voter registration status
- `has-voter-voted(ballot-id: uint, voter: principal)` - Check if voter participated in ballot
- `get-voter-choice(ballot-id: uint, voter: principal)` - Get voter's selection for ballot

#### Ballot Information
- `get-ballot(ballot-id: uint)` - Retrieve complete ballot information
- `get-next-ballot-id()` - Get next available ballot ID
- `get-vote-count(ballot-id: uint, option-index: uint)` - Get votes for specific option
- `get-ballot-results(ballot-id: uint)` - Get complete vote tallies for ballot

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| u101 | ERR_BALLOT_NOT_FOUND | Specified ballot does not exist |
| u102 | ERR_VOTING_CLOSED | Voting period has ended or not started |
| u103 | ERR_ALREADY_VOTED | Voter has already participated in this ballot |
| u104 | ERR_NOT_REGISTERED | Voter is not registered |
| u105 | ERR_INVALID_OPTION | Selected option index is invalid |
| u106 | ERR_BALLOT_ALREADY_EXISTS | Ballot with this ID already exists |

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`
2. Ensure thorough testing on testnet
3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

### Verification

After deployment, verify contract functionality:

1. Register test voters
2. Create sample ballot
3. Cast test votes
4. Verify results accuracy

## Security Notes

### Access Controls
- **Owner Privileges**: Only contract deployer can register voters, create ballots, and close ballots
- **Voter Restrictions**: Only registered voters can participate in elections
- **Single Vote Enforcement**: Cryptographic prevention of double voting

### Blockchain Security
- **Immutable Records**: All votes permanently recorded on Stacks blockchain
- **Transparent Counting**: Vote tallies publicly verifiable
- **Tamper Resistance**: Blockchain consensus prevents vote manipulation

### Best Practices
- Regularly audit voter registration lists
- Validate ballot options before creation
- Monitor voting periods and close ballots promptly
- Backup contract state and transaction history
- Test all functions thoroughly before mainnet deployment

### Known Limitations
- Maximum 10 options per ballot
- Owner dependency for administrative functions
- Block-height-based voting periods (consider network delays)
- No vote modification after submission (by design)

## Development

### Testing

Run the complete test suite:
```bash
clarinet test
```

### Code Quality

Check contract syntax and best practices:
```bash
clarinet check
```

### Local Development

Start local development environment:
```bash
clarinet integrate
```

## Contributing

1. Fork the repository
2. Create feature branch
3. Add comprehensive tests
4. Ensure all tests pass
5. Submit pull request with detailed description

## License

This project is open source. Please review the license file for specific terms and conditions.

## Support

For technical support or questions about municipal voting implementation, please open an issue in the project repository.