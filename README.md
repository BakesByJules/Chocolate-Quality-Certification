# Chocolate Quality Certification System

A Stacks blockchain smart contract for certifying and verifying chocolate quality standards. This contract enables authorized inspectors to certify chocolate batches with comprehensive quality metrics and provides a transparent verification system for consumers and stakeholders.

## Features

- **Inspector Management**: Contract owner can add and revoke certified inspectors
- **Chocolate Certification**: Authorized inspectors can certify chocolate batches with detailed quality metrics
- **Quality Verification**: Public verification of chocolate quality against minimum score thresholds
- **Comprehensive Tracking**: Records producer, cocoa percentage, quality score, origin country, and organic status
- **Audit Trail**: Immutable certification records with timestamps and certifier information

## Contract Architecture

### Data Structures

#### Chocolate Certifications Map
```clarity
chocolate-certifications: {
  batch-id: string-ascii 50
} -> {
  producer: principal,
  cocoa-percentage: uint,
  quality-score: uint,
  certification-date: uint,
  certifier: principal,
  origin-country: string-ascii 30,
  is-organic: bool
}
```

#### Certified Inspectors Map
```clarity
certified-inspectors: {
  inspector: principal
} -> {
  is-active: bool,
  certification-count: uint
}
```

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | `err-owner-only` | Action restricted to contract owner |
| u101 | `err-not-found` | Inspector or certification not found |
| u102 | `err-already-certified` | Batch already has certification |
| u103 | `err-invalid-score` | Quality score outside valid range (1-100) |
| u104 | `err-inspector-not-active` | Inspector is not active |
| u105 | `err-invalid-input` | Invalid input parameters |

## Public Functions

### `add-inspector`
Adds a new certified inspector to the system.

**Access**: Contract owner only

**Parameters**:
- `inspector: principal` - The principal to be added as an inspector

**Validations**:
- Only contract owner can call this function
- Inspector cannot be the contract owner

**Returns**: `(ok true)` on success

### `certify-chocolate`
Certifies a chocolate batch with quality metrics.

**Access**: Active inspectors only

**Parameters**:
- `batch-id: string-ascii 50` - Unique identifier for the chocolate batch
- `producer: principal` - The chocolate producer's principal
- `cocoa-percentage: uint` - Percentage of cocoa content (0-100)
- `quality-score: uint` - Quality score (1-100)
- `origin-country: string-ascii 30` - Country of origin
- `is-organic: bool` - Whether the chocolate is organic certified

**Validations**:
- Caller must be an active inspector
- Batch ID must not be empty and unique
- Producer cannot be the certifying inspector (prevents self-certification)
- Cocoa percentage must be ≤ 100
- Quality score must be between 1 and 100
- Origin country must not be empty
- Boolean validation for organic status

**Returns**: `(ok true)` on success

### `revoke-inspector`
Revokes an inspector's certification privileges.

**Access**: Contract owner only

**Parameters**:
- `inspector: principal` - The inspector to be revoked

**Validations**:
- Only contract owner can call this function
- Inspector must exist in the system
- Cannot revoke the contract owner

**Returns**: `(ok true)` on success

## Read-Only Functions

### `get-certification`
Retrieves certification details for a chocolate batch.

**Parameters**:
- `batch-id: string-ascii 50` - The batch identifier

**Returns**: `(optional certification-data)` - Certification details or none if not found

### `get-inspector-status`
Retrieves the status and statistics of an inspector.

**Parameters**:
- `inspector: principal` - The inspector's principal

**Returns**: `(optional inspector-data)` - Inspector status and certification count or none if not found

### `verify-quality`
Verifies if a chocolate batch meets a minimum quality threshold.

**Parameters**:
- `batch-id: string-ascii 50` - The batch identifier
- `minimum-score: uint` - The minimum quality score threshold

**Returns**: `bool` - True if the batch meets or exceeds the minimum score, false otherwise

## Usage Examples

### Adding an Inspector
```clarity
;; Contract owner adds a new inspector
(contract-call? .quality-certification add-inspector 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KXW28M5JS8QE)
```

### Certifying Chocolate
```clarity
;; Inspector certifies a chocolate batch
(contract-call? .quality-certification certify-chocolate 
  "BATCH-2024-001" 
  'SP2PRODUCER123 
  u85 
  u92 
  "Ecuador" 
  true)
```

### Verifying Quality
```clarity
;; Check if batch meets minimum quality of 90
(contract-call? .quality-certification verify-quality "BATCH-2024-001" u90)
```

### Getting Certification Details
```clarity
;; Retrieve full certification details
(contract-call? .quality-certification get-certification "BATCH-2024-001")
```

## Security Features

1. **Access Control**: Only contract owner can manage inspectors
2. **Self-Certification Prevention**: Producers cannot certify their own products
3. **Input Validation**: Comprehensive validation of all user inputs
4. **Immutable Records**: Certifications cannot be modified once created
5. **Active Inspector Checks**: Only active inspectors can certify products

## Development

### Requirements
- Clarinet 0.31.1 or later
- Stacks blockchain environment

### Testing
```bash
# Check contract syntax and static analysis
clarinet check

# Run unit tests (add your tests in tests/ directory)
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

### Contract Deployment
The contract can be deployed to Stacks mainnet or testnet using Clarinet or other Stacks deployment tools. Ensure proper testing on testnet before mainnet deployment.

## License

This smart contract is provided as-is for educational and commercial use. Please review and audit the code thoroughly before production deployment.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Add comprehensive tests for new functionality
4. Ensure `clarinet check` passes without warnings
5. Submit a pull request with detailed description

## Support

For questions, issues, or contributions, please open an issue in the repository or contact the development team.