// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {PriceConverter} from "./PriceConverter.sol";

contract FundMe {
    using PriceConverter for uint;
    address[] public funders;
    address public immutable i_owner;
    mapping(address => uint) public addressToAmountFunded;
    uint public constant MINIMUM_USD = 1 ether;

    error FunMe__NotOwner();
    error FunMe__NotEnoughETH();
    error FunMe__CallFailed();

    modifier onlyOwner() {
        if (msg.sender != i_owner) {
            revert FunMe__NotOwner();
        }
        _;
    }

    constructor() {
        i_owner = msg.sender;
    }

    function fund() public payable {
        if (msg.value.getConversionRate() < MINIMUM_USD) {
            revert FunMe__NotEnoughETH();
        }

        funders.push(msg.sender);

        addressToAmountFunded[msg.sender] += msg.value;
    }

    function withdraw() public onlyOwner {
        uint256 funderIndex;
        for (funderIndex = 0; funderIndex < funders.length; funderIndex++) {
            address funder = funders[funderIndex];
            addressToAmountFunded[funder] = 0;
        }
        funders = new address[](0);

        (bool success, ) = payable(msg.sender).call{
            value: address(this).balance
        }("");
        if (!success) {
            revert FunMe__CallFailed();
        }
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }
}
