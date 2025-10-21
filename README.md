# Hydration-Aspiration-vs-Reality-Engine

> Reconciles the gap between '8 glasses a day' goals and actual coffee consumption.

## 🚰 Overview

The Hydration Aspiration vs Reality Engine is a blockchain-based system that tracks the eternal struggle between our hydration goals and our actual beverage consumption patterns. Built on the Stacks blockchain using Clarity smart contracts, this system provides a humorous yet functional approach to monitoring office hydration habits.

## 🎯 Project Description

This project consists of two main smart contracts that work together to document and analyze hydration patterns in office environments:

1. **Water Bottle Abandonment Logger** - Documents forgotten water bottles found around the office
2. **Caffeine Justification Generator** - Produces increasingly creative reasons why coffee counts as hydration

## 🏗️ Architecture

### Smart Contracts

#### Water Bottle Abandonment Logger (`water-bottle-abandonment-logger.clar`)
- **Purpose**: Documents forgotten water bottles found around the office from 2023
- **Features**:
  - Track water bottle locations and abandonment dates
  - Record bottle types and estimated abandonment duration
  - Generate statistics on office hydration commitment levels
  - Maintain a registry of repeat offenders

#### Caffeine Justification Generator (`caffeine-justification-generator.clar`)
- **Purpose**: Produces increasingly creative reasons why coffee counts as hydration
- **Features**:
  - Generate contextual justifications based on time of day
  - Track creativity levels and justification frequency
  - Maintain a database of approved coffee-to-water conversion ratios
  - Provide seasonal and mood-based justification variations

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks development environment
- Node.js (v16 or higher)
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/abrahamlinchol240-lab/Hydration-Aspiration-vs-Reality-Engine.git
cd Hydration-Aspiration-vs-Reality-Engine
```

2. Install dependencies:
```bash
npm install
```

3. Run contract checks:
```bash
clarinet check
```

### Development

To create a new contract:
```bash
clarinet contract new <contract-name>
```

To run tests:
```bash
clarinet test
```

To deploy to devnet:
```bash
clarinet integrate
```

## 📋 Contract Specifications

### Data Types

- **Water Bottle Entry**: Location, abandonment date, bottle type, finder information
- **Justification Record**: Reason text, creativity score, timestamp, context
- **User Profile**: Hydration goals, reality scores, justification history

### Key Functions

- `log-abandoned-bottle`: Record a newly discovered abandoned water bottle
- `generate-justification`: Create a new coffee justification
- `calculate-hydration-gap`: Compute the difference between goals and reality
- `update-user-stats`: Maintain user hydration tracking

## 🧪 Testing

The project includes comprehensive tests for both contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/water-bottle-abandonment-logger_test.ts
clarinet test tests/caffeine-justification-generator_test.ts
```

## 📊 Usage Examples

### Logging an Abandoned Water Bottle

```clarity
(contract-call? .water-bottle-abandonment-logger log-abandoned-bottle 
    "Conference Room B" 
    "Plastic 16oz" 
    u1640995200 ;; timestamp
    tx-sender)
```

### Generating a Coffee Justification

```clarity
(contract-call? .caffeine-justification-generator generate-justification 
    "morning-meeting" 
    u9 ;; 9 AM
    tx-sender)
```

## 🔧 Configuration

The project uses standard Clarinet configuration files:

- `Clarinet.toml` - Main project configuration
- `settings/Devnet.toml` - Development network settings
- `settings/Testnet.toml` - Testnet configuration
- `settings/Mainnet.toml` - Mainnet deployment settings

## 📈 Roadmap

- [ ] Integration with office IoT water fountain sensors
- [ ] Mobile app for real-time bottle abandonment reporting
- [ ] AI-powered justification creativity scoring
- [ ] Integration with calendar apps for meeting-based hydration tracking
- [ ] NFT rewards for consistent hydration goal achievement

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋 Support

For questions and support:

- Create an issue in this repository
- Contact the development team
- Check the [Clarinet documentation](https://docs.hiro.so/clarinet)

## 📝 Changelog

### v1.0.0 (Initial Release)
- Basic water bottle abandonment logging
- Coffee justification generation system
- User profile management
- Comprehensive test suite

---

*"Bridging the gap between hydration aspirations and caffeinated reality, one smart contract at a time."* ☕💧