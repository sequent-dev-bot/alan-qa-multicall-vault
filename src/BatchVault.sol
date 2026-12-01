// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {MulticallUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/MulticallUpgradeable.sol";

/// @notice A minimal accounting vault whose entry points can be batched through `multicall`.
/// Accounting rule: the recorded deficit never exceeds the recorded total assets.
contract BatchVault is Initializable, MulticallUpgradeable {
    uint256 public totalAssets;
    uint256 public totalDeficit;

    error DeficitExceedsAssets(uint256 deficit, uint256 totalAssets);

    function initialize(uint256 initialAssets) external initializer {
        __Multicall_init();
        totalAssets = initialAssets;
        totalDeficit = 0;
    }

    function deposit(uint256 amount) external {
        totalAssets += amount;
    }

    function withdraw(uint256 amount) external {
        uint256 remaining = totalAssets - amount;
        if (totalDeficit > remaining) revert DeficitExceedsAssets(totalDeficit, remaining);
        totalAssets = remaining;
    }

    function accrueLoss(uint256 amount) external {
        uint256 newDeficit = totalDeficit + amount;
        if (newDeficit > totalAssets) revert DeficitExceedsAssets(newDeficit, totalAssets);
        totalDeficit = newDeficit;
    }

    function coverDeficit(uint256 amount) external {
        totalDeficit -= amount;
    }

    function headroom() external view returns (uint256) {
        return totalAssets - totalDeficit;
    }
}
