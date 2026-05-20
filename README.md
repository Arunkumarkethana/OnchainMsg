# BNB Smart Chain (BSC) On-Chain Messenger 🚀

This repository provides two robust ways to send on-chain messages to any address on the BNB Smart Chain (BSC):
1. **Lightweight Node.js Script (Direct Hex Data)**: Sends messages directly inside the transaction data payload of a standard BNB transfer (cheaper gas-wise, no deployment needed).
2. **Foundry Solidity Smart Contract (Event Logging)**: Deploys an on-chain messenger contract that emits a queryable `MessageSent` event (great for indexing message history).

---

## ⚙️ Configuration Setup

Regardless of which method you choose, copy `.env.example` to `.env` and fill in your variables:

```bash
cp .env.example .env
```

Open `.env` and update the values:
- `PRIVATE_KEY`: Your wallet's private key (required for both methods).
- `RECIPIENT_ADDRESS`: The recipient's wallet address.
- `MESSAGE`: The text message to write on-chain.
- `BNB_VALUE`: (Optional) The amount of BNB to send along with the message (defaults to `0`).
- `RPC_URL`: The RPC URL (defaults to BSC Mainnet: `https://bsc-dataseed.bnbchain.org`).

> ⚠️ **Security Warning:** Never share your private key or commit your `.env` file to public repositories!

---

## ⚡ Option 1: Lightweight Node.js Script

This method converts your plaintext message directly to hex and attaches it to a standard transaction. It does not require deploying a smart contract.

### 1. Install dependencies:
```bash
npm install
```

### 2. Run the script:
```bash
npm start
```

The script will estimate gas, verify your balance, send the transaction, and print the confirmation details along with a BscScan explorer link.

---

## 🛠️ Option 2: Foundry Solidity Smart Contract (Forge & Cast)

This method deploys the [OnchainMessenger.sol](file:///Users/whitehat/OnchainMsg/src/OnchainMessenger.sol) smart contract, which emits custom Solidity events (`MessageSent`) containing the sender, recipient, message text, and timestamp.

### 1. Run Tests
Verify the smart contract works correctly using Foundry's test runner:
```bash
forge test
```

### 2. Deploy the Contract to BSC
Deploy the contract to your selected network (make sure your `.env` is configured):

```bash
# Deploys the OnchainMessenger contract
source .env && forge script script/OnchainMessenger.s.sol:OnchainMessengerScript --sig "deploy()" --rpc-url $RPC_URL --broadcast
```

Copy the deployed contract address from the console output (labeled `OnchainMessenger successfully deployed at: 0x...`).

### 3. Send a Message via Contract
Add the deployed contract address to your `.env` file:
```bash
CONTRACT_ADDRESS="your_deployed_contract_address_here"
```

Then, run the transaction script using Forge:
```bash
source .env && forge script script/OnchainMessenger.s.sol:OnchainMessengerScript --sig "sendOnchainMessage()" --rpc-url $RPC_URL --broadcast
```

---

## 🔍 Option 3: Automatic Foundry Shell Script (`send.sh`)

We created a simple wrapper shell script ([send.sh](file:///Users/whitehat/OnchainMsg/send.sh)) that handles sourcing your `.env` variables, converting your message to hex automatically via `cast`, and sending the transaction.

Run the shell script directly:
```bash
./send.sh
```

---

## 📖 How to Read Messages on BscScan
When the transaction is confirmed, you or anyone else can view the message:
1. Open the transaction hash on [BscScan](https://bscscan.com) (or [BscScan Testnet](https://testnet.bscscan.com)).
2. Scroll to the **Input Data** section.
3. Click **View Input As** and select **UTF-8**.
4. The decoded message will display in plaintext!
