#!/bin/bash

# Load environment variables
if [ -f .env ]; then
    source .env
else
    echo "Error: .env file not found. Please copy .env.example to .env first."
    exit 1
fi

# Automatically add local Foundry installation path if present
if [ -d "$HOME/.foundry/bin" ] && [[ ":$PATH:" != *":$HOME/.foundry/bin:"* ]]; then
    export PATH="$PATH:$HOME/.foundry/bin"
fi

# Colors for high-quality console logs
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Validation checks
if [ -z "$PRIVATE_KEY" ] || [ "$PRIVATE_KEY" = "your_private_key_here" ]; then
    echo -e "${RED}Error: PRIVATE_KEY is not configured in .env${NC}"
    exit 1
fi

if [ -z "$RECIPIENT_ADDRESS" ] || [ "$RECIPIENT_ADDRESS" = "recipient_address_here" ]; then
    echo -e "${RED}Error: RECIPIENT_ADDRESS is not configured in .env${NC}"
    exit 1
fi

if [ -z "$MESSAGE" ]; then
    echo -e "${RED}Error: MESSAGE is empty or not configured in .env${NC}"
    exit 1
fi

# Set defaults if not defined
RPC_URL=${RPC_URL:-"https://bsc-dataseed.bnbchain.org"}
BNB_VALUE=${BNB_VALUE:-"0"}

echo -e "${CYAN}===============================================${NC}"
echo -e "          BSC CAST MESSENGER (CLI)             "
echo -e "${CYAN}===============================================${NC}"
echo -e "Recipient Address : ${GREEN}${RECIPIENT_ADDRESS}${NC}"
echo -e "BNB Value Sent    : ${GREEN}${BNB_VALUE} BNB${NC}"
echo -e "Message to Send   : ${YELLOW}\"${MESSAGE}\"${NC}"
echo -e "Network RPC       : ${GREEN}${RPC_URL}${NC}"
echo -e "${CYAN}-----------------------------------------------${NC}"

# 1. Automatically convert message to hex format using Foundry's cast
echo -e "Converting message string to hex..."
HEX_MSG=$(cast from-utf8 "$MESSAGE" 2>/dev/null)

if [ $? -ne 0 ] || [ -z "$HEX_MSG" ]; then
    echo -e "${RED}Error: Failed to convert message to hex. Ensure Foundry is installed and cast is on PATH.${NC}"
    exit 1
fi

echo -e "Generated Hex     : ${CYAN}${HEX_MSG}${NC}"
echo -e "${CYAN}-----------------------------------------------${NC}"

# 2. Execute cast send command
echo -e "${YELLOW}Broadcasting transaction to BSC network...${NC}\n"
cast send --rpc-url "$RPC_URL" --private-key "$PRIVATE_KEY" "$RECIPIENT_ADDRESS" --value "$BNB_VALUE" --data "$HEX_MSG"

if [ $? -eq 0 ]; then
    echo -e "\n${GREEN}🎉 Message successfully broadcast and confirmed on-chain!${NC}"
else
    echo -e "\n${RED}❌ Transaction broadcast failed. Please check your gas fees, network connection, or private key balance.${NC}"
    exit 1
fi
