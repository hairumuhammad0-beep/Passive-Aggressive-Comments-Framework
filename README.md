# Passive-Aggressive-Comments-Framework

A revolutionary code review automation system built on the Stacks blockchain that mirrors your team's authentic communication style. Because sometimes, honest feedback needs a touch of sarcasm.

## Overview

The Passive-Aggressive-Comments-Framework leverages blockchain technology to create an immutable record of code review comments, emoji reactions, and workplace communication patterns. This system transforms vague feedback into actionable insights while preserving the nuanced art of passive-aggressive workplace communication.

## Features

### 🎯 Sarcasm Severity Analyzer
Analyzes and rates PR comments on a sophisticated scale from "friendly suggestion" to "career-ending." Each comment is scored, stored on-chain, and can be referenced for future performance reviews (or therapy sessions).

**Key Capabilities:**
- Real-time sarcasm detection and severity scoring
- Historical comment tracking with immutable blockchain records
- Threshold-based alert system for critical feedback levels
- Statistical analysis of team communication patterns

### 🔗 Subtweet-to-JIRA Bridge
Converts cryptic Slack messages and vague comments into surprisingly specific bug tickets. No more "this doesn't work" tickets—our system extracts context, infers intent, and generates actionable JIRA issues.

**Key Capabilities:**
- Natural language processing for vague feedback
- Automatic ticket creation with detailed descriptions
- Priority assignment based on emoji intensity
- Cross-platform integration (Slack → Blockchain → JIRA)

### 😎 Emoji Translator
Decodes the true meaning behind workplace emoji reactions. Is that 👍 genuine approval or thinly-veiled condescension? Our blockchain-based system provides definitive answers.

**Key Capabilities:**
- Emoji sentiment analysis with context awareness
- Historical reaction pattern recognition
- Multi-emoji combination interpretation
- Real-time translation dashboards

## Smart Contracts

This project includes two core Clarity smart contracts:

### 1. `sarcasm-severity-analyzer.clar`
Manages comment analysis, severity scoring, and threshold tracking. Provides functions for submitting comments, retrieving severity scores, and managing reviewer statistics.

### 2. `emoji-translator.clar`
Handles emoji reaction processing, sentiment mapping, and interpretation history. Includes functionality for registering reactions, querying meanings, and tracking usage patterns.

## Architecture

The system operates on the Stacks blockchain, utilizing Clarity smart contracts for transparent, immutable record-keeping. Each component is designed to work independently while maintaining interoperability through standardized data structures.

```
User Input (Comments/Emojis)
         ↓
  Smart Contract Layer
         ↓
  Blockchain Storage
         ↓
  Analysis & Reporting
```

## Installation

### Prerequisites
- Clarinet CLI installed
- Node.js (v16 or higher)
- Git

### Setup

1. Clone the repository:
```bash
git clone https://github.com/hairumuhammad0-beep/Passive-Aggressive-Comments-Framework.git
cd Passive-Aggressive-Comments-Framework
```

2. Install dependencies:
```bash
npm install
```

3. Run tests:
```bash
clarinet test
```

4. Check contracts:
```bash
clarinet check
```

## Usage

### Analyzing Comment Severity

```clarity
;; Submit a comment for analysis
(contract-call? .sarcasm-severity-analyzer analyze-comment 
  "Nice work on this PR, really stellar effort here 🙃" 
  tx-sender)

;; Get severity score
(contract-call? .sarcasm-severity-analyzer get-comment-severity comment-id)
```

### Translating Emoji Reactions

```clarity
;; Register an emoji reaction
(contract-call? .emoji-translator register-reaction "👍" pr-id tx-sender)

;; Get interpretation
(contract-call? .emoji-translator interpret-emoji "👍" context-data)
```

## Development

### Creating New Contracts

```bash
clarinet contract new <contract-name>
```

### Running Local Tests

```bash
clarinet test
```

### Deployment

Contracts can be deployed to Stacks testnet or mainnet using the Clarinet deployment plans configured in `Clarinet.toml`.

## Data Structures

### Comment Record
- `comment-id`: Unique identifier
- `text`: Comment content
- `severity-score`: Calculated sarcasm level (0-100)
- `reviewer`: Principal of comment author
- `timestamp`: Block height at submission

### Emoji Reaction
- `reaction-id`: Unique identifier
- `emoji`: Unicode character
- `sentiment-score`: Interpreted sentiment (-50 to +50)
- `reactor`: Principal of user who reacted
- `context`: Associated PR or comment ID

## Testing

The project includes comprehensive test suites for both contracts:

```bash
# Run all tests
npm test

# Run specific contract tests
clarinet test tests/sarcasm-severity-analyzer_test.ts
clarinet test tests/emoji-translator_test.ts
```

## Contributing

Contributions are welcome! Please ensure all tests pass and contracts are properly checked before submitting PRs.

1. Fork the repository
2. Create a feature branch
3. Implement your changes
4. Run `clarinet check` and `clarinet test`
5. Submit a pull request

## Security Considerations

- All comment data is stored on-chain and is publicly visible
- Severity scores are calculated deterministically
- Access control is enforced via principal verification
- No sensitive personal data should be included in comments

## Roadmap

- [ ] Machine learning integration for improved sarcasm detection
- [ ] Multi-language support for international teams
- [ ] Integration with GitHub, GitLab, and Bitbucket
- [ ] Advanced analytics dashboard
- [ ] Mobile app for on-the-go passive aggression

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarity on the Stacks blockchain. Inspired by years of cryptic code reviews and ambiguous emoji reactions.

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

---

*Disclaimer: This framework is designed to improve team communication through humor and transparency. Please use responsibly and maintain a respectful workplace environment.*
