// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "lib/openzeppelin-contracts/contracts/token/ERC20/extensions/ERC20Capped.sol";
import "lib/openzeppelin-contracts/contracts/token/ERC20/extensions/ERC20Permit.sol";

contract MockCollateralToken is ERC20Capped, ERC20Permit {

    constructor()
        ERC20("Mock Collateral", "MCOL")
        ERC20Capped(1_000_000e18)
        ERC20Permit("Mock Collateral")
    {
        _mint(msg.sender, 500_000e18);
    }

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
    
    function _update(
        address from,
        address to,
        uint256 value
    )
        internal
        override(ERC20, ERC20Capped)
    {
        super._update(from, to, value);
    }
}
