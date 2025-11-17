
## Overview

ComicFi is a decentralized marketplace built on the Stacks blockchain for creators, collectors, and enthusiasts of digital comic art. The platform enables artists to mint, list, and sell their comic artwork as NFTs while maintaining full control over intellectual property rights and royalties.

## Core Features

### For Creators
- **Mint Comic NFTs**: Transform digital comic pages, covers, and complete series into blockchain-verified NFTs
- **Set Royalties**: Configure perpetual royalty percentages for secondary sales
- **Collection Management**: Organize comics into series with metadata tracking
- **Price Control**: List, unlist, and adjust pricing dynamically
- **IP Protection**: Immutable ownership records with creator attribution

### For Collectors
- **Browse Marketplace**: Discover available comic NFTs with complete metadata
- **Purchase Comics**: Acquire digital comics with instant ownership transfer
- **Resale Market**: List owned comics for secondary sales with automatic royalty distribution
- **Collection Tracking**: View owned comics and transaction history
- **Verified Authenticity**: Blockchain-confirmed provenance and authenticity

### Marketplace Mechanics
- **Direct Sales**: Peer-to-peer transactions without intermediaries
- **Listing System**: Flexible listing and unlisting capabilities
- **Royalty Enforcement**: Automatic royalty payments to original creators on resales
- **Edition Tracking**: Support for unique and limited edition comics
- **Metadata Storage**: On-chain storage of title, issue number, and creator information

## Technical Architecture

### Smart Contract Components

**NFT Core**
- ERC-721-like implementation for Clarity
- Unique token identifiers with owner mapping
- Transfer and ownership verification functions

**Marketplace Logic**
- Listing management with price tracking
- Purchase execution with payment routing
- Royalty calculation and distribution
- Secondary sale support

**Creator Controls**
- Minting with metadata attachment
- Royalty percentage configuration (0-25%)
- Collection series management
- Creator verification

**Data Structures**
- Token metadata (title, issue, creator, series)
- Listing information (price, seller, status)
- Royalty configuration per token
- Ownership and approval mappings

## Use Cases

1. **Independent Comic Artists**: Mint and sell original digital comics without traditional publishers
2. **Collectors**: Build verifiable collections of rare and exclusive comic artwork
3. **Comic Studios**: Release limited edition covers and variant editions
4. **Fan Communities**: Trade and collect comics from favorite creators
5. **IP Licensing**: Establish provable ownership for licensing opportunities

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>

# Navigate to project
cd comicfi

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Contract Deployment

```bash
# Deploy to Devnet
clarinet integrate

# Deploy to Testnet
clarinet deploy --testnet
```

## Contract Functions

### Minting
```clarity
(mint-comic (title (string-ascii 256)) (issue uint) (series (string-ascii 128)) (royalty-percent uint))
```

### Marketplace
```clarity
(list-comic (token-id uint) (price uint))
(unlist-comic (token-id uint))
(buy-comic (token-id uint))
```

### Transfers
```clarity
(transfer (token-id uint) (sender principal) (recipient principal))
```

### Queries
```clarity
(get-owner (token-id uint))
(get-comic-metadata (token-id uint))
(get-listing (token-id uint))
```

## Security Considerations

- **Ownership Validation**: All transfers require owner authorization
- **Reentrancy Protection**: State updates before external calls
- **Price Manipulation**: Listing prices must be positive values
- **Royalty Limits**: Capped at 25% to ensure fair pricing
- **STX Transfer Safety**: Built-in Clarity transfer functions for secure payments

## Roadmap

- [ ] Multi-edition support for variant covers
- [ ] Auction mechanism for rare releases
- [ ] Collection bundles and series packs
- [ ] Off-chain metadata integration (IPFS)
- [ ] Creator verification badges
- [ ] Advanced search and filtering

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome! Please submit pull requests or open issues for bugs and feature requests.

## Contact

For questions, support, or partnership inquiries, reach out through GitHub issues.

---

**Built with Clarity on Stacks - Empowering Digital Comic Creators**
