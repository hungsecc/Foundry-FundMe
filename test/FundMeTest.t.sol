// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    DeployFundMe deployFundMe;

    function setUp() external {
        deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        console.log("FundMe contract deployed at: ", address(fundMe));
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.i_owner(), msg.sender);
        console.log("Owner is: ", fundMe.i_owner());
    }

    function testMinimumDollar() public view {
        assertEq(fundMe.MINIMUM_USD(), 1 ether);
        console.log("Minimum USD is: ", fundMe.MINIMUM_USD());
    }

    function testPriceFeedVersion() public view {
        assertEq(fundMe.getVersion(), 4);
        console.log("Price Feed Version is: ", fundMe.getVersion());
    }
}
