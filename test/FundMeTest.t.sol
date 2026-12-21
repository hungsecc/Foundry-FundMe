// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    function setUp() external {
        fundMe = new FundMe();
        console.log("This first appeared during testing.");
        console.log("FundMe contract deployed at: ", address(fundMe));
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.i_owner(), address(this));
        console.log("Owner is: ", fundMe.i_owner());
    }

    function testMinimumDollar() public view {
        assertEq(fundMe.MINIMUM_USD(), 1 ether);
        console.log("Minimum USD is: ", fundMe.MINIMUM_USD());
    }
}