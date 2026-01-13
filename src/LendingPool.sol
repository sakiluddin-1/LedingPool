// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";
import "lib/openzeppelin-contracts/contracts/access/Ownable.sol";

interface IERC20 {
    function transferFrom(address, address, uint256) external returns (bool);
    function transfer(address, uint256) external returns (bool);
}

interface IStableCoin {
    function mint(address, uint256) external;
    function burn(address, uint256) external;
}

contract LendingPool is ReentrancyGuard, Ownable {

    IERC20 public collateralToken;
    IStableCoin public stablecoin;

    uint256 public constant LTV = 66;
    uint256 public constant LIQ_THRESHOLD = 80;
    uint256 public constant LIQ_BONUS = 10;
    uint256 public constant INTEREST_RATE = 5e16;

    mapping(address => uint256) public collateral;
    mapping(address => uint256) public debt;
    mapping(address => uint256) public lastUpdate;

    constructor(
        address _collateral,
        address _stable,
        address initialOwner
    )
        ReentrancyGuard()
        Ownable(initialOwner)
    {
        collateralToken = IERC20(_collateral);
        stablecoin = IStableCoin(_stable);
    }

    /* ---------------- DEPOSIT ---------------- */

    function deposit(uint256 amount) external nonReentrant {
        collateralToken.transferFrom(msg.sender, address(this), amount);
        collateral[msg.sender] += amount;
    }

    /* ---------------- BORROW ---------------- */

    function borrow(uint256 amount) external nonReentrant {
        _accrueInterest(msg.sender);

        uint256 maxBorrow = (collateral[msg.sender] * LTV) / 100;
        require(debt[msg.sender] + amount <= maxBorrow, "Borrow limit exceeded");

        debt[msg.sender] += amount;
        lastUpdate[msg.sender] = block.timestamp;

        stablecoin.mint(msg.sender, amount);
    }

    /* ---------------- REPAY ---------------- */

    function repay(uint256 amount) external nonReentrant {
        _accrueInterest(msg.sender);

        stablecoin.burn(msg.sender, amount);
        debt[msg.sender] -= amount;
    }

    /* ---------------- WITHDRAW ---------------- */

    function withdraw(uint256 amount) external nonReentrant {
        _accrueInterest(msg.sender);

        collateral[msg.sender] -= amount;
        require(_healthFactor(msg.sender) >= 1e18, "Health factor too low");

        collateralToken.transfer(msg.sender, amount);
    }

    /* ---------------- LIQUIDATION ---------------- */

    function liquidate(address user) external nonReentrant {
        require(_healthFactor(user) < 1e18, "Position healthy");

        uint256 userDebt = debt[user];
        uint256 seize =
            (userDebt * (100 + LIQ_BONUS)) / 100;

        debt[user] = 0;
        collateral[user] -= seize;

        stablecoin.burn(msg.sender, userDebt);
        collateralToken.transfer(msg.sender, seize);
    }

    /* ---------------- INTERNAL ---------------- */

    function _accrueInterest(address user) internal {
        if (debt[user] == 0) {
            lastUpdate[user] = block.timestamp;
            return;
        }

        uint256 elapsed = block.timestamp - lastUpdate[user];
        uint256 interest =
            (debt[user] * INTEREST_RATE * elapsed) / 1e18 / 365 days;

        debt[user] += interest;
        lastUpdate[user] = block.timestamp;
    }

    function _healthFactor(address user) internal view returns (uint256) {
        if (debt[user] == 0) return type(uint256).max;

        uint256 adjusted =
            (collateral[user] * LIQ_THRESHOLD) / 100;

        return (adjusted * 1e18) / debt[user];
    }
}
