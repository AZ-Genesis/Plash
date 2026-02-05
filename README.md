# Fungible Token Module

## Overview
This module is a smart contract built on the Sui blockchain that offers a complete set of functionalities for managing fungible tokens. With this module, you can mint new tokens, burn existing ones, update token metadata, manage supply, and remove specific operational restrictions.

## Features

### 1. Minting
- Authorized users can mint and assign tokens.
- Increases the overall token supply.

### 2. Burning
- Users can burn a specified amount of tokens.
- Reduces the overall token supply.

### 3. Metadata Updating
- Allows updating token metadata.

### 4. Total Supply & Treasury Management
- Manage both the total token supply and the treasury reserve.
- Provides functions to retrieve current supply details.

### 5. Delete Cap Functionality
- Lets you remove specific restrictions, including:
  - **Mint Cap** (controls minting limits)
  - **Burn Cap** (controls burning limits)
  - **Metadata Cap** (controls metadata updates)
  - **General Cap** (controls overall token management)

## Implementation Notes
This repository contains the current implementation of the module. Future updates might include minor changes such as tweaks to module identifiers or adjustments to hardcoded token names in the initialization function.

## Security & Audits
The module has undergone an initial security audit. Future iterations will continue to incorporate improvements and optimizations to enhance security.

## Contact
For any questions or to contribute, please open an issue or submit a pull request on GitHub.
