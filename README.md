# Decentralized Public Occupational Safety and Health System

A comprehensive blockchain-based system for managing workplace safety and health using Clarity smart contracts on the Stacks blockchain.

## Overview

This system provides a decentralized approach to occupational safety and health management through five interconnected smart contracts:

1. **Workplace Safety Inspection Scheduling** - Coordinates safety inspections of businesses and job sites
2. **Occupational Injury Reporting** - Tracks workplace accidents and identifies safety trends
3. **Safety Training Certification** - Manages required safety training for various occupations
4. **Hazardous Material Handling Oversight** - Monitors businesses that use dangerous chemicals or materials
5. **Workers Compensation Claims Processing** - Handles injury claims and coordinates medical treatment

## Key Features

### Workplace Safety Inspection Scheduling
- Schedule inspections for businesses and job sites
- Track inspection status and results
- Manage inspector assignments
- Generate compliance reports

### Occupational Injury Reporting
- Report workplace accidents and incidents
- Track injury severity and types
- Identify safety trends and patterns
- Maintain injury statistics

### Safety Training Certification
- Issue and verify safety training certificates
- Track certification expiration dates
- Manage training requirements by occupation
- Validate trainer credentials

### Hazardous Material Handling Oversight
- Register businesses handling hazardous materials
- Monitor compliance with safety protocols
- Track material types and quantities
- Manage safety permits and licenses

### Workers Compensation Claims Processing
- File and process injury claims
- Coordinate medical treatment approvals
- Track claim status and payments
- Manage claim documentation

## Contract Architecture

Each contract operates independently while maintaining data integrity through standardized data structures and validation mechanisms.

### Data Types

- **Principal**: Stacks addresses for users, businesses, and inspectors
- **Uint**: Numeric identifiers and amounts
- **String-ascii**: Text data for names, descriptions, and statuses
- **Bool**: Boolean flags for status indicators

### Error Handling

All contracts implement comprehensive error handling with descriptive error codes:
- Input validation errors
- Authorization errors
- State management errors
- Business logic errors

## Security Features

- Role-based access control
- Input validation and sanitization
- State consistency checks
- Immutable audit trails
- Transparent operations

## Getting Started

### Prerequisites
- Clarinet CLI
- Node.js and npm
- Stacks wallet for testing

### Installation

1. Clone the repository
2. Install dependencies: \`npm install\`
3. Run tests: \`npm test\`
4. Deploy contracts: \`clarinet deploy\`

### Testing

The system includes comprehensive test suites for each contract using Vitest:

\`\`\`bash
npm test
\`\`\`

### Deployment

Deploy to local testnet:
\`\`\`bash
clarinet integrate
\`\`\`

Deploy to mainnet:
\`\`\`bash
clarinet deploy --network mainnet
\`\`\`

## Usage Examples

### Scheduling an Inspection
\`\`\`clarity
(contract-call? .workplace-safety-inspection schedule-inspection
"ACME Corp"
"123 Main St"
u1234567890)
\`\`\`

### Reporting an Injury
\`\`\`clarity
(contract-call? .occupational-injury-reporting report-injury
"ACME Corp"
"Slip and fall"
u2
u1234567890)
\`\`\`

### Issuing a Certificate
\`\`\`clarity
(contract-call? .safety-training-certification issue-certificate
'SP1234...
"Forklift Operation"
u1234567890
u1893456000)
\`\`\`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions and support, please open an issue in the repository.
