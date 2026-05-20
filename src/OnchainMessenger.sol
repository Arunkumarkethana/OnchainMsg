// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title OnchainMessenger
 * @dev A simple smart contract to send and log messages on-chain.
 */
contract OnchainMessenger {
    // Event emitted when a message is successfully sent
    event MessageSent(
        address indexed from,
        address indexed to,
        string message,
        uint256 value,
        uint256 timestamp
    );

    /**
     * @notice Sends a message on-chain to a specific address, optionally forwarding BNB.
     * @param to The recipient's wallet or contract address.
     * @param message The text message to be written on-chain.
     */
    function sendMessage(address to, string calldata message) external payable {
        require(to != address(0), "Recipient cannot be the zero address");
        
        // Forward BNB to recipient if value is attached
        if (msg.value > 0) {
            (bool success, ) = to.call{value: msg.value}("");
            require(success, "BNB transfer failed");
        }
        
        emit MessageSent(msg.sender, to, message, msg.value, block.timestamp);
    }
}
