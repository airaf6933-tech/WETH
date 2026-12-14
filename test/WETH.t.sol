
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";
import {WETH} from "../src/WETH.sol";

contract WETHTest is Test {
    WETH weth;
    address alice = makeAddr("alice");

    function setUp() public {
        weth = new WETH();
        vm.deal(alice, 10 ether);
    }

    function testDepositMintsWETH() public {
        console.log("========== BEFORE DEPOSIT ==========");
        console.log("Alice ETH:", alice.balance / 1 ether);
        console.log("Alice WETH:", weth.balanceOf(alice) / 1 ether);

        vm.prank(alice);
        weth.deposit{value: 1 ether}();

        console.log("========== AFTER DEPOSIT ==========");
        console.log("Alice ETH:", alice.balance / 1 ether);
        console.log("Alice WETH:", weth.balanceOf(alice) / 1 ether);
        console.log("Contract ETH:", address(weth).balance / 1 ether);
        console.log("Total WETH Supply:", weth.totalSupply() / 1 ether);

        assertEq(weth.balanceOf(alice), 1 ether);
        assertEq(address(weth).balance, 1 ether);
    }

    function testWithdrawReturnsETH() public {
        vm.startPrank(alice);

        weth.deposit{value: 1 ether}();

        console.log("========== BEFORE WITHDRAW ==========");
        console.log("Alice WETH:", weth.balanceOf(alice) / 1 ether);
        console.log("Contract ETH:", address(weth).balance / 1 ether);

        weth.withdraw(1 ether);

        console.log("========== AFTER WITHDRAW ==========");
        console.log("Alice ETH:", alice.balance / 1 ether);
        console.log("Alice WETH:", weth.balanceOf(alice) / 1 ether);
        console.log("Contract ETH:", address(weth).balance / 1 ether);
        console.log("Total WETH Supply:", weth.totalSupply() / 1 ether);

        vm.stopPrank();

        assertEq(weth.balanceOf(alice), 0);
        assertEq(alice.balance, 10 ether);
    }

    function testDirectETHTransferMintsWETH() public {
        vm.prank(alice);
        (bool success, ) = address(weth).call{value: 2 ether}("");

        assertTrue(success);
        assertEq(weth.balanceOf(alice), 2 ether);
    }
}
