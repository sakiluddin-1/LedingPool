# 🏦 DeFi Lending Protocol – Foundry Practice

This project is a **practice DeFi protocol** built using **Foundry**. It includes:

* ERC20 / ERC20Capped / ERC20Permit tokens
* Lending & borrowing logic
* Interest accrual (basic)
* Liquidation logic (simplified)
* OpenZeppelin security modules
* Tests and scripts using Foundry

---

## 📦 Requirements

Make sure you have the following installed:

* **Foundry**

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

* **Node.js (for OpenZeppelin)**

```bash
node -v
```

---

## 📁 Project Structure

```text
src/
 ├── LendingPool.sol
 ├── StableCoin.sol
 ├── MockCollateralToken.sol

test/
 ├── LendingPool.t.sol

script/
 ├── Deploy.s.sol

lib/
 └── openzeppelin-contracts/
```

---

## 📥 Install Dependencies

Install OpenZeppelin contracts:

```bash
forge install OpenZeppelin/openzeppelin-contracts --no-commit
```

Verify:

```bash
ls lib/openzeppelin-contracts/contracts
```

---

## 🔨 Build Contracts

Compile everything:

```bash
forge build
```

---

## 🧪 Run ALL Tests

Run the full test suite:

```bash
forge test
```

With logs:

```bash
forge test -vv
```

With maximum debug output:

```bash
forge test -vvvv
```

---

## 🧪 Run a SPECIFIC Test File

Example:

```bash
forge test --match-path test/LendingPool.t.sol
```

---

## 🧪 Run a SPECIFIC Test Function

Example:

```bash
forge test --match-test testBorrow
```

Another example:

```bash
forge test --match-test testLiquidation
```

---

## 🧪 Run Tests with Gas Report

```bash
forge test --gas-report
```

---

## 📜 Run Script (Dry Run – NO ENV REQUIRED)

This runs the script **without broadcasting**:

```bash
forge script script/Deploy.s.sol
```

Use this for:

* Practice
* Debugging
* Learning deployment flow

---

## 📡 Run Script on Local Chain (Anvil)

Start local blockchain:

```bash
anvil
```

In another terminal:

```bash
forge script script/Deploy.s.sol \
  --broadcast \
  --rpc-url http://127.0.0.1:8545 \
  --private-key <ANVIL_PRIVATE_KEY>
```

---

## 🌐 Run Script on Testnet / Mainnet

Create `.env`:

```env
RPC_URL=https://...
PRIVATE_KEY=0x...
```

Load env:

```bash
source .env
```

Deploy:

```bash
forge script script/Deploy.s.sol \
  --broadcast \
  --rpc-url $RPC_URL
```

---

## 🧠 Useful Foundry Commands

```bash
forge clean        # clean build artifacts
forge fmt          # format Solidity code
forge snapshot     # gas snapshots
forge inspect      # inspect storage/layout
```

---

## 🐉 Goal of This Repo

This project is meant for:

* DeFi protocol architecture
* Smart contract interviews
* Understanding lending/borrowing internals
* Foundry mastery
