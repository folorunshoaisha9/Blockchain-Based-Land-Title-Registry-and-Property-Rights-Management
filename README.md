# Blockchain-Based Land Title Registry and Property Rights Management

A comprehensive smart contract system built on the Stacks blockchain for managing property ownership, title transfers, liens, boundary disputes, and land use regulations.

## System Overview

This system provides a secure, transparent, and immutable record of property ownership and related transactions. It consists of five interconnected smart contracts that handle different aspects of property rights management.

## Contracts

### 1. Property Ownership Verification Contract (`property-ownership.clar`)
- **Purpose**: Maintains a secure and transparent record of property ownership
- **Features**:
    - Register new properties with unique identifiers
    - Verify current ownership
    - Track property details and metadata
    - Ownership history tracking

### 2. Title Transfer Recording Contract (`title-transfer.clar`)
- **Purpose**: Records property sales and ownership changes immutably
- **Features**:
    - Execute property transfers between parties
    - Validate transfer conditions
    - Record transfer history
    - Handle transfer fees and validation

### 3. Lien and Encumbrance Tracking Contract (`lien-tracking.clar`)
- **Purpose**: Manages mortgages, tax liens, and other claims against properties
- **Features**:
    - Record various types of liens (mortgage, tax, mechanic's)
    - Track lien amounts and terms
    - Handle lien releases and payments
    - Priority management for multiple liens

### 4. Boundary Dispute Resolution Contract (`boundary-dispute.clar`)
- **Purpose**: Provides a mechanism for resolving property boundary disputes
- **Features**:
    - File boundary dispute claims
    - Evidence submission system
    - Voting mechanism for resolution
    - Dispute status tracking

### 5. Land Use Regulation Enforcement Contract (`land-use-regulation.clar`)
- **Purpose**: Ensures compliance with zoning laws and building codes
- **Features**:
    - Define zoning classifications
    - Track building permits and approvals
    - Violation reporting and tracking
    - Compliance verification

## Key Features

- **Immutable Records**: All property transactions and changes are permanently recorded
- **Transparency**: Public verification of ownership and property status
- **Security**: Cryptographic proof of ownership and transaction validity
- **Efficiency**: Automated processes reduce paperwork and processing time
- **Dispute Resolution**: Built-in mechanisms for handling property disputes

## Data Structures

### Property
- Property ID (unique identifier)
- Owner principal
- Property address
- Property type
- Registration date
- Property value
- Status

### Transfer
- Transfer ID
- Property ID
- Previous owner
- New owner
- Transfer date
- Sale price
- Transfer type

### Lien
- Lien ID
- Property ID
- Lien holder
- Lien type
- Amount
- Priority level
- Status

## Error Codes

- `ERR-NOT-AUTHORIZED (u100)`: Caller not authorized for this action
- `ERR-PROPERTY-NOT-FOUND (u101)`: Property does not exist
- `ERR-INVALID-OWNER (u102)`: Invalid property owner
- `ERR-TRANSFER-FAILED (u103)`: Property transfer failed
- `ERR-LIEN-EXISTS (u104)`: Lien already exists
- `ERR-INVALID-INPUT (u105)`: Invalid input parameters
- `ERR-DISPUTE-EXISTS (u106)`: Dispute already exists for property
- `ERR-INSUFFICIENT-FUNDS (u107)`: Insufficient funds for transaction

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   npm install
   \`\`\`

3. Run tests:
   \`\`\`bash
   npm test
   \`\`\`

4. Deploy contracts:
   \`\`\`bash
   clarinet deploy
   \`\`\`

## Testing

The system includes comprehensive tests using Vitest:
- Unit tests for each contract function
- Integration tests for cross-contract interactions
- Edge case and error condition testing

Run tests with:
\`\`\`bash
npm test
\`\`\`

## Usage Examples

### Register a Property
\`\`\`clarity
(contract-call? .property-ownership register-property
"123 Main St, City, State"
"residential"
u500000)
\`\`\`

### Transfer Property
\`\`\`clarity
(contract-call? .title-transfer execute-transfer
u1
'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
u450000)
\`\`\`

### Record a Lien
\`\`\`clarity
(contract-call? .lien-tracking record-lien
u1
"mortgage"
u400000
u1)
\`\`\`

## Security Considerations

- All functions include proper authorization checks
- Input validation prevents malicious data entry
- State changes are atomic and consistent
- Access control ensures only authorized parties can modify records

## Future Enhancements

- Integration with external property databases
- Mobile application for property owners
- Advanced dispute resolution mechanisms
- Integration with government land registries
- Multi-signature support for high-value transactions

## License

MIT License - see LICENSE file for details

## Contributing

Please read CONTRIBUTING.md for details on our code of conduct and the process for submitting pull requests.
