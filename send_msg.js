import { ethers } from "ethers";
import dotenv from "dotenv";

// Load environment variables from .env file
dotenv.config();

// Color codes for prettier console logs
const colors = {
  reset: "\x1b[0m",
  bright: "\x1b[1m",
  green: "\x1b[32m",
  yellow: "\x1b[33m",
  blue: "\x1b[34m",
  cyan: "\x1b[36m",
  red: "\x1b[31m"
};

async function main() {
  console.log(`${colors.bright}${colors.cyan}===============================================`);
  console.log("   BSC ON-CHAIN MESSENGER");
  console.log(`===============================================${colors.reset}\n`);

  // 1. Validate environment variables
  const privateKey = process.env.PRIVATE_KEY;
  const recipient = process.env.RECIPIENT_ADDRESS;
  const message = process.env.MESSAGE;
  const rpcUrl = process.env.RPC_URL || "https://bsc-dataseed.bnbchain.org"; // Default to BSC Mainnet public RPC
  const valueBnb = process.env.BNB_VALUE || "0"; // Default to 0 BNB

  if (!privateKey) {
    console.error(`${colors.red}Error: PRIVATE_KEY is not set in the .env file.${colors.reset}`);
    process.exit(1);
  }

  if (!recipient) {
    console.error(`${colors.red}Error: RECIPIENT_ADDRESS is not set in the .env file.${colors.reset}`);
    process.exit(1);
  }

  if (!message) {
    console.error(`${colors.red}Error: MESSAGE is not set in the .env file.${colors.reset}`);
    process.exit(1);
  }

  // Basic address validation
  if (!ethers.isAddress(recipient)) {
    console.error(`${colors.red}Error: RECIPIENT_ADDRESS "${recipient}" is not a valid EVM address.${colors.reset}`);
    process.exit(1);
  }

  console.log(`${colors.yellow}Initializing connection to RPC: ${rpcUrl}...${colors.reset}`);
  
  // 2. Setup Provider and Wallet
  let provider;
  try {
    provider = new ethers.JsonRpcProvider(rpcUrl);
  } catch (error) {
    console.error(`${colors.red}Error connecting to RPC provider: ${error.message}${colors.reset}`);
    process.exit(1);
  }

  let wallet;
  try {
    // Standardize private key (ensure it has 0x prefix)
    const formattedPrivateKey = privateKey.startsWith("0x") ? privateKey : `0x${privateKey}`;
    wallet = new ethers.Wallet(formattedPrivateKey, provider);
  } catch (error) {
    console.error(`${colors.red}Error initializing wallet: ${error.message}${colors.reset}`);
    console.error(`${colors.yellow}Please ensure your PRIVATE_KEY in the .env file is correct.${colors.reset}`);
    process.exit(1);
  }

  // Get network details to confirm chain
  try {
    const network = await provider.getNetwork();
    console.log(`${colors.green}Connected successfully! Chain ID: ${network.chainId}${colors.reset}`);
  } catch (error) {
    console.error(`${colors.red}Failed to fetch network information. Is the RPC URL correct?${colors.reset}`);
    console.error(error.message);
    process.exit(1);
  }

  const senderAddress = wallet.address;
  const balance = await provider.getBalance(senderAddress);
  const balanceBnb = ethers.formatEther(balance);

  console.log(`Sender Wallet: ${colors.green}${senderAddress}${colors.reset}`);
  console.log(`Sender Balance: ${colors.green}${balanceBnb} BNB${colors.reset}`);
  console.log(`Recipient: ${colors.cyan}${recipient}${colors.reset}`);
  console.log(`Value to send: ${colors.cyan}${valueBnb} BNB${colors.reset}`);
  console.log(`Message to encode: "${colors.yellow}${message}${colors.reset}"`);

  // Convert message to hex representation
  const utf8Bytes = ethers.toUtf8Bytes(message);
  const hexData = ethers.hexlify(utf8Bytes);
  console.log(`Encoded Message (hex): ${colors.cyan}${hexData}${colors.reset}\n`);

  // Check if sender has enough balance
  const sendValueWei = ethers.parseEther(valueBnb);
  if (balance < sendValueWei) {
    console.error(`${colors.red}Error: Insufficient balance. You want to send ${valueBnb} BNB, but only have ${balanceBnb} BNB.${colors.reset}`);
    process.exit(1);
  }

  // 3. Construct transaction
  const tx = {
    to: recipient,
    value: sendValueWei,
    data: hexData
  };

  // Estimate gas
  console.log(`${colors.yellow}Estimating gas for transaction...${colors.reset}`);
  let gasLimit;
  try {
    gasLimit = await provider.estimateGas({
      from: senderAddress,
      ...tx
    });
    // Add 10% buffer to gas limit
    gasLimit = (gasLimit * 110n) / 100n;
    console.log(`Estimated Gas Limit (with 10% buffer): ${colors.green}${gasLimit.toString()}${colors.reset}`);
  } catch (error) {
    console.error(`${colors.red}Gas estimation failed: ${error.message}${colors.reset}`);
    console.error(`${colors.yellow}Warning: Transaction might fail if processed. Proceeding with fallback gas limit of 100,000.${colors.reset}`);
    gasLimit = 100000n;
  }

  // Fetch gas price details
  let feeData;
  try {
    feeData = await provider.getFeeData();
    console.log(`Gas Price: ${colors.green}${ethers.formatUnits(feeData.gasPrice || 0n, "gwei")} gwei${colors.reset}`);
  } catch (error) {
    console.error(`${colors.red}Failed to fetch current gas price: ${error.message}${colors.reset}`);
    process.exit(1);
  }

  // Calculate estimated cost
  const gasPrice = feeData.gasPrice || ethers.parseUnits("3", "gwei"); // Fallback to 3 gwei for BSC if query fails
  const estimatedGasCostWei = gasLimit * gasPrice;
  const totalCostWei = sendValueWei + estimatedGasCostWei;

  console.log(`Estimated Transaction Fee: ${colors.yellow}${ethers.formatEther(estimatedGasCostWei)} BNB${colors.reset}`);
  
  if (balance < totalCostWei) {
    console.error(`${colors.red}Error: Insufficient balance to cover transaction amount + gas fees.${colors.reset}`);
    console.error(`Required: ${ethers.formatEther(totalCostWei)} BNB`);
    console.error(`Available: ${balanceBnb} BNB`);
    process.exit(1);
  }

  tx.gasLimit = gasLimit;
  tx.gasPrice = gasPrice;

  // 4. Send transaction
  console.log(`\n${colors.bright}${colors.green}Sending transaction...${colors.reset}`);
  
  try {
    const txResponse = await wallet.sendTransaction(tx);
    console.log(`Transaction submitted! Hash: ${colors.cyan}${txResponse.hash}${colors.reset}`);
    console.log(`${colors.yellow}Waiting for block confirmation...${colors.reset}`);
    
    const receipt = await txResponse.wait();
    
    console.log(`\n${colors.bright}${colors.green}🎉 Transaction confirmed in block ${receipt.blockNumber}!${colors.reset}`);
    console.log(`Gas Used: ${receipt.gasUsed.toString()}`);
    
    // Construct BscScan links
    const isTestnet = rpcUrl.includes("testnet") || rpcUrl.includes("prebsc");
    const explorerBaseUrl = isTestnet ? "https://testnet.bscscan.com" : "https://bscscan.com";
    
    console.log(`\n${colors.bright}View Transaction on BscScan:`);
    console.log(`${colors.blue}${explorerBaseUrl}/tx/${txResponse.hash}${colors.reset}`);
    console.log(`\nTo view your message on BscScan, go to the URL above, scroll down to "Input Data", and select "View Input As -> UTF-8".`);
    
  } catch (error) {
    console.error(`\n${colors.red}Transaction failed!${colors.reset}`);
    console.error(error);
  }
}

main().catch((error) => {
  console.error("Fatal error:", error);
  process.exit(1);
});
