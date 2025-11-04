# School Bus Route Safety

A blockchain-based school bus tracking and safety management system built on Stacks using Clarity smart contracts. This system provides transparent tracking of bus routes, real-time incident reporting, and automated guardian alerts for enhanced student safety.

## Overview

The School Bus Route Safety system leverages blockchain technology to create an immutable, transparent record of school bus operations, ensuring accountability and providing peace of mind to parents and school administrators.

## Features

### Core Capabilities

- **Route Management**: Track bus routes with stop locations, timings, and vehicle information
- **Real-Time Tracking**: Monitor bus locations and schedule adherence
- **Incident Reporting**: Log and track safety incidents with severity levels
- **Guardian Alerts**: Automated notification system for route changes and incidents
- **Driver Accountability**: Secure driver ID verification and tracking
- **Capacity Management**: Monitor and enforce bus capacity limits
- **Audit Trail**: Complete immutable history of all route changes and incidents

## Smart Contracts

### 1. route-registry

Manages school bus routes with comprehensive tracking capabilities.

**Key Functions:**
- Register new bus routes with complete details
- Update stop locations and timings
- Track driver assignments via ID hashes
- Monitor vehicle capacity and utilization
- Manage route modifications

**Data Stored:**
- Route ID and route name
- Stop locations with GPS coordinates
- Scheduled arrival/departure times
- Driver ID hash (privacy-preserving)
- Vehicle ID and specifications
- Passenger capacity limits
- Active/inactive status
- Last update timestamp

### 2. incident-log

Comprehensive incident tracking and reporting system.

**Key Functions:**
- Log safety incidents with detailed information
- Categorize by event type and severity
- Attach supporting documentation via checksums
- Track follow-up actions and resolution status
- Query incident history

**Data Stored:**
- Incident ID and timestamp
- Event type (delay, accident, mechanical, behavioral, weather)
- Location data (GPS coordinates)
- Severity level (low, medium, high, critical)
- Attachment checksums for evidence
- Description and notes
- Follow-up status
- Resolution timestamp

## Use Cases

1. **School Transportation Management**: Monitor and manage entire fleet operations
2. **Parent Communication**: Real-time updates on bus location and delays
3. **Safety Compliance**: Maintain regulatory compliance with complete audit trails
4. **Incident Response**: Quick identification and response to safety issues
5. **Route Optimization**: Data-driven route planning based on historical performance
6. **Driver Performance**: Track and evaluate driver safety records

## Technical Architecture

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Data Integrity**: Cryptographic checksums for document verification
- **Access Control**: Role-based permissions (administrators, drivers, monitors)
- **Privacy**: Hash-based driver identification
- **Scalability**: Efficient data structures for high-volume operations

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js (for testing)
- Stacks wallet (for deployment)

### Installation

```bash
# Clone the repository
git clone https://github.com/michaelladis241-bit/School-Bus-Route-Safety.git

# Navigate to project directory
cd School-Bus-Route-Safety

# Install dependencies
npm install
```

### Development

```bash
# Check contract syntax
clarinet check

# Run tests
clarinet test

# Start local console
clarinet console
```

## Project Structure

```
School-Bus-Route-Safety/
├── contracts/
│   ├── route-registry.clar
│   └── incident-log.clar
├── tests/
│   ├── route-registry.test.ts
│   └── incident-log.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Security Considerations

- Driver IDs stored as hashes to protect privacy
- Only authorized principals can create/modify routes
- Incident reports are immutable once created
- Supporting documents verified via checksums
- Multi-level access control for different user roles
- All operations logged with timestamps

## Data Privacy

This system is designed with privacy in mind:
- Personal student information should NOT be stored on-chain
- Driver identification uses cryptographic hashes
- Location data is aggregated at the route level
- Incident reports focus on operational data, not personal details

## Guardian Alert System

The system enables automated alerts for:
- Route changes (new stops, timing modifications)
- Significant delays (> 15 minutes)
- Safety incidents affecting the route
- Driver changes
- Vehicle changes

*Note: Alert delivery mechanisms are implemented off-chain*

## Compliance & Regulations

This system helps maintain compliance with:
- School transportation safety regulations
- Data retention requirements
- Incident reporting mandates
- Driver qualification tracking
- Vehicle inspection records

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Run tests and syntax checks
5. Submit a pull request

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or contributions, please open an issue on GitHub.

## Roadmap

- [ ] Integration with GPS tracking devices
- [ ] Mobile app for guardians
- [ ] Advanced analytics dashboard
- [ ] Weather-based delay predictions
- [ ] Route optimization algorithms
- [ ] Multi-language support

## Acknowledgments

Built to enhance student safety and provide transparency in school transportation operations.

---

**Safety First** 🚌 | Built with Clarity on Stacks
