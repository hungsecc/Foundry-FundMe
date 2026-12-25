// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/interfaces/AggregatorV3Interface.sol";
import {SafeCast} from "@chainlink/contracts/src/v0.8/dev/vendor/openzeppelin-solidity/v.4.8.0/contracts/utils/SafeCast.sol";

library PriceConverter {
    error PriceConverter__InvalidPrice();
    error PriceConverter__IncompleteRound();
    error PriceConverter__StalePrice();

    uint256 private constant PRICE_TIMEOUT = 3 hours;
    uint256 private constant ADDITIONAL_FEED_PRECISION = 1e10;
    uint256 private constant PRECISION = 1e18;

    function getPrice(
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        ) = priceFeed.latestRoundData();

        if (answer <= 0) {
            revert PriceConverter__InvalidPrice();
        }
        if (startedAt == 0 || updatedAt < startedAt || answeredInRound < roundId) {
            revert PriceConverter__IncompleteRound();
        }

        uint256 secondsSinceUpdate = block.timestamp - updatedAt;
        if (secondsSinceUpdate > PRICE_TIMEOUT) {
            revert PriceConverter__StalePrice();
        }

        return SafeCast.toUint256(answer) * ADDITIONAL_FEED_PRECISION;
    }

    function getConversionRate(
        uint256 ethAmount,
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        return (ethPrice * ethAmount) / PRECISION;
    }
}
