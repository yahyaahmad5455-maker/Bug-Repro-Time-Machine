# Bug Repro Time Machine

Reconstructs the exact universe where the bug actually happens.

## Overview

The Bug Repro Time Machine is a comprehensive smart contract system designed to capture, preserve, and replay the exact environmental conditions that lead to software bugs. By creating an immutable, blockchain-based record of bug reproduction environments, this system enables developers to deterministically recreate bugs regardless of when or where they occur.

## Architecture

This project consists of two core smart contracts that work together to provide complete bug reproduction capabilities:

### 1. Environment Fingerprint Capturer

Captures and stores comprehensive snapshots of the execution environment at the moment a bug occurs, including:

- **Operating System Details**: OS type, version, architecture, and kernel information
- **Runtime Versions**: Programming language versions, framework versions, compiler versions
- **Configuration Flags**: Environment variables, feature flags, build configurations
- **System State**: CPU architecture, memory state, timezone, locale settings
- **Cosmic Rays**: Random environmental factors that might affect execution

### 2. Nondeterminism Tamer

Stabilizes flaky and non-deterministic bug reproductions by:

- **Deterministic Seeds**: Stores and manages random seeds to ensure reproducible randomness
- **Mock Management**: Maintains mock configurations for external dependencies and services
- **Time Control**: Captures exact timestamps and provides time-travel capabilities
- **Execution Ordering**: Records and replays thread/process execution orders
- **Network State**: Preserves network conditions and response data

## Features

- **Immutable Bug Records**: All bug reproduction data is stored on-chain, ensuring permanent accessibility
- **Version Control**: Track changes in bug environments over time
- **Collaborative Debugging**: Share exact bug conditions across teams and organizations
- **Automated Replay**: Reconstruct bug environments automatically from stored fingerprints
- **Privacy Controls**: Owner-based access control for sensitive bug information
- **Searchable History**: Query bugs by ID, timestamp, or environment characteristics

## Use Cases

1. **Production Bug Analysis**: Capture production environment state when bugs occur in the wild
2. **QA & Testing**: Share exact test failure conditions between team members
3. **Security Audits**: Preserve exploit conditions for security vulnerability analysis
4. **Compliance**: Maintain immutable audit trails of software behavior
5. **Research**: Study patterns in software failures across different environments

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Stacks Blockchain](https://www.stacks.co/) - Layer-1 blockchain for Bitcoin

### Installation

```bash
# Clone the repository
git clone https://github.com/yahyaahmad5455-maker/Bug-Repro-Time-Machine.git

# Navigate to the project directory
cd Bug-Repro-Time-Machine

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Functions

### Environment Fingerprint Capturer

- `capture-environment`: Record a complete environment snapshot
- `get-environment`: Retrieve environment data by bug ID
- `update-os-info`: Update operating system details
- `update-version-info`: Update runtime version information
- `get-bug-count`: Get total number of captured environments
- `delete-environment`: Remove environment data (owner only)

### Nondeterminism Tamer

- `store-seed`: Save a deterministic random seed
- `store-mock`: Register a mock configuration
- `store-execution-order`: Record execution ordering information
- `get-seed`: Retrieve a random seed by bug ID
- `get-mock`: Retrieve mock configuration
- `get-execution-order`: Get execution order data
- `update-seed`: Modify existing seed value (owner only)
- `delete-seed`: Remove seed data (owner only)

## Smart Contract Design Principles

- **Simplicity**: Clean, readable code without unnecessary complexity
- **Security**: Owner-based access controls for sensitive operations
- **Gas Efficiency**: Optimized data structures for minimal transaction costs
- **Composability**: Contracts work independently but complement each other
- **Extensibility**: Easy to add new environment capture capabilities

## Data Structures

### Environment Record
```clarity
{
  bug-id: uint,
  os-type: string,
  os-version: string,
  architecture: string,
  runtime-version: string,
  flags: string,
  timestamp: uint,
  owner: principal
}
```

### Seed Record
```clarity
{
  bug-id: uint,
  seed-value: uint,
  algorithm: string,
  timestamp: uint,
  owner: principal
}
```

### Mock Record
```clarity
{
  bug-id: uint,
  service-name: string,
  mock-data: string,
  enabled: bool,
  owner: principal
}
```

## Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/environment-fingerprint-capturer_test.ts
clarinet test tests/nondeterminism-tamer_test.ts
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

### Development Workflow

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Run tests (`clarinet test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

## Security Considerations

- **Access Control**: Only contract owners can modify or delete their own data
- **Data Validation**: All inputs are validated before storage
- **Integer Overflow**: Safe arithmetic operations prevent overflow errors
- **Privacy**: Sensitive bug information is tied to principal addresses

## Roadmap

- [ ] Add encryption for sensitive environment data
- [ ] Implement cross-contract communication for advanced workflows
- [ ] Add support for binary data storage
- [ ] Create web interface for bug environment visualization
- [ ] Integrate with popular CI/CD platforms

## License

MIT License - See LICENSE file for details

## Contact

- GitHub: [@yahyaahmad5455-maker](https://github.com/yahyaahmad5455-maker)
- Project Link: [https://github.com/yahyaahmad5455-maker/Bug-Repro-Time-Machine](https://github.com/yahyaahmad5455-maker/Bug-Repro-Time-Machine)

## Acknowledgments

- Stacks Foundation for the Clarity language
- Hiro Systems for Clarinet development tools
- The blockchain developer community for best practices and guidance

---

**Built with ❤️ using Clarity and Stacks Blockchain**
