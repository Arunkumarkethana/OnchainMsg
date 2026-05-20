// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {OnchainMessenger} from "../src/OnchainMessenger.sol";

contract OnchainMessengerTest is Test {
    OnchainMessenger public messenger;
    address public alice = address(0x1);
    address public bob = address(0x2);

    event MessageSent(
        address indexed from,
        address indexed to,
        string message,
        uint256 value,
        uint256 timestamp
    );

    function setUp() public {
        messenger = new OnchainMessenger();
        vm.deal(alice, 10 ether);
    }

    function testSendMessageWithoutValue() public {
        vm.startPrank(alice);
        
        string memory message = "Hello Bob, this is Alice!";
        
        // Expect the MessageSent event to be emitted
        vm.expectEmit(true, true, false, true);
        emit MessageSent(alice, bob, message, 0, block.timestamp);
        
        messenger.sendMessage(bob, message);
        vm.stopPrank();
    }

    function testSendMessageWithValue() public {
        uint256 sendAmount = 1 ether;
        
        vm.startPrank(alice);
        
        string memory message = "Here is 1 BNB, Bob!";
        
        // Expect the MessageSent event to be emitted with value
        vm.expectEmit(true, true, false, true);
        emit MessageSent(alice, bob, message, sendAmount, block.timestamp);
        
        messenger.sendMessage{value: sendAmount}(bob, message);
        vm.stopPrank();
        
        // Check bob received the BNB
        assertEq(bob.balance, sendAmount);
        // Check alice's balance decreased
        assertEq(alice.balance, 9 ether);
    }

    function testSendMessageToZeroAddressReverts() public {
        vm.startPrank(alice);
        vm.expectRevert("Recipient cannot be the zero address");
        messenger.sendMessage(address(0), "Should fail");
        vm.stopPrank();
    }
}
