A blockchain-based solution for collecting and recording public feedback on aid projects with complete transparency and immutability.

## Overview

This Clarity smart contract enables NGOs to create aid projects and collect verified feedback from beneficiaries in a transparent, immutable manner. All feedback is permanently recorded on-chain, ensuring accountability and building trust in humanitarian operations.

## Core Features

### NGO Registration & Verification
- NGOs register on-chain with their organization details
- Contract owner verifies legitimate organizations
- Only verified NGOs can create projects
- Performance metrics tracked automatically

### Project Management
- Create detailed aid projects with budget, location, and timeline
- Track project status (active, completed, suspended)
- Monitor beneficiary participation
- Real-time feedback aggregation

### Beneficiary Participation
- Beneficiaries register to provide feedback
- Verification system for authentic participants
- One feedback submission per project per beneficiary
- Anonymous yet accountable feedback mechanism

### Feedback Collection
- Rating system (1-5 scale)
- Sentiment classification (positive, neutral, negative)
- Written comments up to 500 characters
- Automatic statistical calculations
- Verified vs unverified feedback tracking

### Analytics & Reporting
- Project-level statistics (average rating, sentiment distribution)
- NGO performance metrics
- Verified feedback counts
- Historical data preservation

## Smart Contract Architecture

### Data Structures

**NGOs**
- Unique ID and registration details
- Verification status
- Project count tracking
- Active/inactive status

**Projects**
- Project metadata (name, description, location)
- Timeline and budget information
- Status tracking
- Aggregated feedback metrics

**Beneficiaries**
- Registration and verification status
- Feedback submission history
- Activity status

**Feedback**
- Immutable submission records
- Ratings, sentiment, and comments
- Timestamp and verification markers
- Project and beneficiary linkage

### Key Functions

#### Public Functions
- `register-ngo` - NGO registration
- `verify-ngo` - Admin verification of NGOs
- `create-project` - Launch new aid projects
- `register-beneficiary` - Beneficiary registration
- `verify-beneficiary` - Admin verification of beneficiaries
- `submit-feedback` - Submit project feedback
- `update-project-status` - Change project status
- `set-contract-pause` - Emergency pause functionality
- `deactivate-ngo` - Disable NGO access

#### Read-Only Functions
- `get-ngo` - Retrieve NGO information
- `get-project` - Project details
- `get-beneficiary` - Beneficiary information
- `get-feedback` - Individual feedback records
- `get-project-stats` - Project statistics
- `get-ngo-metrics` - NGO performance data
- `has-submitted-feedback` - Check submission status
- `get-counters` - System-wide counters
- `get-project-feedback-summary` - Comprehensive project summary

## Usage Workflow

### For NGOs
1. Register organization using `register-ngo`
2. Wait for contract owner verification
3. Create projects with `create-project`
4. Monitor feedback through read-only functions
5. Update project status as work progresses

### For Beneficiaries
1. Register with `register-beneficiary`
2. Optionally get verified for weighted feedback
3. Submit honest feedback using `submit-feedback`
4. View project statistics

### For Contract Owner
1. Verify legitimate NGOs and beneficiaries
2. Monitor system health
3. Take administrative action when needed

## Security Features

- Owner-only administrative functions
- Duplicate submission prevention
- Input validation on all parameters
- Contract pause mechanism for emergencies
- Verified vs unverified participant tracking
- Authorization checks throughout

## Data Integrity

All feedback is:
- **Immutable** - Cannot be altered after submission
- **Timestamped** - Block height recorded
- **Verifiable** - Linked to verified participants when applicable
- **Transparent** - Publicly readable on-chain
- **Permanent** - Stored forever on the blockchain

## Error Codes

- `u100` - Owner-only operation
- `u101` - Record not found
- `u102` - Already exists
- `u103` - Unauthorized access
- `u104` - Invalid input parameters
- `u105` - Project inactive
- `u106` - Feedback already submitted
- `u107` - Invalid rating value
- `u108` - Invalid status
- `u109` - NGO not verified
- `u110` - Beneficiary not registered

## Project Statistics

The contract tracks:
- Total ratings and average scores
- Sentiment distribution (positive/neutral/negative)
- Verified feedback counts
- Project completion rates
- NGO performance metrics

## Benefits

### For NGOs
- Build trust through transparency
- Demonstrate impact to donors
- Receive authentic feedback
- Track project performance

### For Beneficiaries
- Voice heard and recorded permanently
- Accountability from aid organizations
- Anonymous yet verifiable feedback

### For Donors & Public
- Verify aid effectiveness
- Hold organizations accountable
- Make informed donation decisions
- Track historical performance

## Technical Requirements

- Clarity smart contract language
- Stacks blockchain
- Clarinet development environment

## Development

```bash
# Check contract syntax
clarinet check

# Run tests
npm install
npm test

# Deploy to testnet
clarinet deploy --testnet
```

## License

This project is open source and available for humanitarian use.

## Contributing

Contributions welcome to enhance transparency in humanitarian aid.
