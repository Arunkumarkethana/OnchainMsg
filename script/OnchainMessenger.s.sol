// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {OnchainMessenger} from "../src/OnchainMessenger.sol";

contract OnchainMessengerScript is Script {
    function setUp() public {}

    /**
     * @notice Deploys the OnchainMessenger contract to the network.
     * To run: forge script script/OnchainMessenger.s.sol:OnchainMessengerScript --sig "deploy()" --rpc-url <RPC_URL> --broadcast
     */
    function deploy() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        
        vm.startBroadcast(deployerPrivateKey);
        OnchainMessenger messenger = new OnchainMessenger();
        console.log("OnchainMessenger successfully deployed at:", address(messenger));
        vm.stopBroadcast();
    }

    /**
     * @notice Sends a message to a recipient using the deployed contract.
     * To run: forge script script/OnchainMessenger.s.sol:OnchainMessengerScript --sig "sendOnchainMessage()" --rpc-url <RPC_URL> --broadcast
     */
    function sendOnchainMessage() public {
        uint256 senderPrivateKey = vm.envUint("PRIVATE_KEY");
        address contractAddress = vm.envAddress("CONTRACT_ADDRESS");
        address recipient = vm.envAddress("RECIPIENT_ADDRESS");
        string memory message = vm.envString("MESSAGE");
        
        // Retrieve BNB_VALUE if defined, otherwise default to 0
        uint256 bnbValue = vm.envOr("BNB_VALUE", uint256(0));

        OnchainMessenger messengerInstance = OnchainMessenger(payable(contractAddress));

        vm.startBroadcast(senderPrivateKey);
        messengerInstance.sendMessage{value: bnbValue}(recipient, message);
        console.log("On-chain message sent to recipient:", recipient);
        console.log("Message text:", message);
        console.log("Forwarded BNB amount:", bnbValue);
        vm.stopBroadcast();
    }
}
