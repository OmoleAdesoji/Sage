# 🌿 Sage — AI Personal Financial Advisor on Mantle

> Connect your wallet. Ask anything. Get honest, plain English financial advice — powered by Claude AI, logged on Mantle Network forever.

**The Turing Test Hackathon 2026** — Agentic Economy Track (Personal CFO Agent) + Best UI/UX + Community Voting

---

## What It Does

Sage is the financial advisor everyone deserves but nobody has. You connect your Mantle wallet, ask questions in plain English, and get real, personalised advice based on your actual on-chain holdings.

- **Ask anything:** "How healthy is my portfolio?" / "Am I taking too much risk?" / "How can I earn yield?"
- **Get plain English answers:** No jargon. No raw data. Actual advice.
- **Follow advice via Byreal:** One click executes the recommendation on-chain
- **Everything logged on Mantle:** Every piece of advice is recorded permanently — your financial journey, verifiable forever

---

## Architecture

```
User connects wallet (Mantle Sepolia)
        │
        ▼
Sage reads: balance, tx history, portfolio composition
        │
        ▼
Claude AI analyses holdings + answers your question
        │
        ▼
Advice card appears: headline, explanation, specific action
        │
        ├── "Follow" → Byreal executes → tx ref stored on-chain
        └── "Skip"   → decision logged on-chain
        │
        ▼
Sage.sol records: advice + decision + health score on Mantle
```

---

## Setup & Deploy

### Step 1 — Deploy the contract

```bash
npm install
cp .env.example .env
# Add your PRIVATE_KEY to .env

npm run deploy:testnet
# Copy the address it prints
```

### Step 2 — Verify on Mantle Explorer

```bash
npx hardhat verify --network mantleTestnet YOUR_CONTRACT_ADDRESS
```

### Step 3 — Configure the frontend

Open `frontend/index.html` and update two lines:

```js
const CONTRACT_ADDR  = '0xYOUR_DEPLOYED_ADDRESS';
const CLAUDE_API_KEY = 'your_anthropic_api_key';
```

### Step 4 — Go live

Push to GitHub → Settings → Pages → branch: main, folder: / (root)

Your app is live at `https://yourusername.github.io/sage`

---

## Smart Contract

`Sage.sol` stores two things on Mantle:

**Advice records** — every AI recommendation includes:
- Wallet address advised
- Category (REBALANCE, YIELD, RISK, DIVERSIFY, etc.)
- Plain English headline + explanation
- Urgency score (1–5)
- Portfolio health score (0–100)
- Block number + timestamp

**User decisions** — every time you Follow or Skip advice:
- Decision status (FOLLOWED / IGNORED / SNOOZED)
- Byreal execution reference (if followed)
- Timestamp

```solidity
function logAdvice(address wallet, AdviceCategory category, string headline, string explanation, string action, uint8 urgency, uint8 healthScore) external returns (uint256 id)

function recordDecision(uint256 adviceId, DecisionStatus decision, bytes32 executionRef) external
```

---

## Why This Wins

**Agentic Economy Track (Byreal)** — Personal CFO Agent is literally in the encouraged directions. The agent reads your portfolio, reasons about it, and executes recommendations. That's the full agentic loop.

**Best UI/UX** — A chat interface anyone can use. No charts to decode. No raw numbers to interpret. Just a conversation with an advisor who knows your portfolio.

**Community Voting** — "An AI that tells you what to do with your crypto in plain English" is something every person with a wallet immediately understands and wants.

---

## Deployment

- Network: Mantle Sepolia Testnet (chainId: 5003)
- Contract: *(update after deploy)*
- Frontend: *(update after deploy)*
- Explorer: *(update after deploy)*

---

## Hackathon Checklist

- [ ] Smart contract deployed on Mantle Testnet
- [ ] Contract verified on Mantle Explorer
- [ ] AI function callable on-chain (logAdvice)
- [ ] Frontend publicly accessible
- [ ] Deployment address in DoraHacks submission
- [ ] Demo video ≥ 2 min
- [x] Open-source GitHub with README
- [x] Architecture overview in README
- [x] Uses Mantle on-chain data (wallet balance + tx history)
- [x] Claude AI for analysis
- [x] Byreal integration for execution
