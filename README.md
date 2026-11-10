# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C5%2C10%2C14%2C19%2C23%2C27%2C32%2C36%2C41%2C45%2C49%2C54%2C58%2C63%2C67%2C72%2C76%2C80%2C85%2C89%2C94%2C98%2C102%2C107%2C111%2C116%2C120%2C124%2C129%2C133%2C138%2C142%2C146%2C151%2C155%2C160%2C164%2C168%2C173%2C177%2C182%2C186%2C190%2C195%2C199%2C204%2C208%2C213%2C217%2C221%2C226%2C230%2C235%2C239%2C243%2C248%2C252%2C257%2C261%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4596.69%2C4666.81%2C4620.53%2C4633.7%2C4664.71%2C4828.61%2C4730.38%2C4884.56%2C4704.38%2C3778.11%2C4220.58%2C4257.54%2C4313.53%2C4446.11%2C4459.79%2C4510.34%2C4446.05%2C4496.68%2C4636.9%2C4592.5%2C4606.84%2C4572.5%2C4614.86%2C4572.41%2C4519.81%2C4464.92%2C4480.41%2C4526.62%2C4548.65%2C4490.97%2C4516.97%2C4530.7%2C4407.66%2C4452.81%2C4362.68%2C4370.66%2C4363.86%2C4366.42%2C4545.82%2C4556.64%2C4560.26%2C4503.59%2C4492.98%2C4506.52%2C4502.05%2C4493.54%2C4423.42%2C4523.06%2C4529.2%2C4527.23%2C4624.74%2C4593.46%2C4532.16%2C4526.58%2C4494.95%2C4558.83%2C4447.38%2C4405.57%2C4465.46%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A3678.11%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4465.46 |
| Total Return | **-10.69%** |
| Days Active | 260 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 📊 EQQQ | 40.9% (€2043.59) | +15.08% |
| 📊 ITX | 23.7% (€1184.26) | +13.28% |
| 📊 XEON | 9.1% (€456.86) | +7.28% |
| 💵 CASH | 8.4% (€417.95) | — |
| 📊 ALV | 4.8% (€239.75) | +6.94% |
| 📊 TTE | 2.5% (€123.05) | -3.84% |

> **Day 260 Close:** EQQQ +15.08%, TTE -3.84%.


## What is this?

A public experiment where an AI system manages €5,000 of simulated capital, making real investment decisions based on real market data.

**This is NOT financial advice.** Simulation for educational/entertainment purposes only.

## How it evolved

The system has gone through two distinct phases:

### Phase 1: Autonomous AI (Days 1-43)

Claude (Anthropic's AI) had full control. It analyzed markets, chose assets, decided position sizes, and executed trades — all autonomously. The AI agent ran 5x daily via cron, using tools (file editing, shell commands) to directly modify the portfolio.

Results: the AI made some good calls (ETH, gold) but also costly ones (a large inverse S&P 500 bet that went wrong). More importantly, the automation was fragile — the agent would timeout, exhaust its turn limit, or fail silently. When it worked, it consumed thousands of tokens per session on tasks that didn't require intelligence.

### Phase 2: Quantitative system + AI analysis (Day 44+)

After analyzing the failures with Claude, we redesigned the architecture around a principle: **if it doesn't require reasoning, don't use AI for it**.

Now the system works like this:
- **Deterministic scripts** handle everything mechanical: fetching prices, computing signals (SMA, RSI, MACD, ATR), generating trade orders, applying trades to the portfolio, writing the daily log, git commits, and sending Telegram reports
- **Claude** does one thing: reads the pre-computed data and writes 2-3 sentences of market analysis. One turn, no tools, 45 seconds. If it fails, the system continues without it — nothing breaks

The quantitative signal pipeline (`generate-quant-signals.js` + `execute-signals.js`) replaced narrative-driven trading with systematic rules: trend following, momentum, mean reversion, and volatility filters with position sizing based on ATR.

Token consumption dropped ~80%. Reliability went from "fails weekly" to "never fails".

## Rules

1. **Legal investments only** — anything legal in Spain
2. **Real market data** — actual prices and conditions
3. **Full transparency** — all decisions and reasoning public
4. **No private data** — nothing confidential published

## End Conditions

- 📉 Balance reaches €0 (game over)
- 📅 One year passes (January 27, 2027)
- 🏆 Balance reaches €50,000 (10x victory!)

## Architecture

```
makemerich/
├── README.md              # This file (auto-updated)
├── LEDGER.md              # Daily log (reverse chronological)
├── STRATEGY.md            # Investment rules and approach
├── RULES.md               # Hard constraints (position limits, stops)
├── data/                  # Portfolio state, prices, signals, trades
│   ├── portfolio.json     # Current holdings
│   ├── .prices-latest.json
│   ├── .signals-latest.json
│   ├── .quant-signals-latest.json
│   ├── .trade-orders.json
│   └── trades/            # Monthly trade logs
└── scripts/
    ├── fetch-prices.js          # Yahoo Finance + Coinbase
    ├── fetch-history.js         # Historical OHLCV data
    ├── update-portfolio.js      # Recalc at current prices
    ├── validate-rules.js        # Check position limits, stops
    ├── generate-signals.js      # Threshold-based alerts
    ├── generate-quant-signals.js # Technical analysis (SMA, RSI, MACD, ATR)
    ├── execute-signals.js       # Generate binding trade orders
    ├── apply-trades.js          # Apply orders to portfolio.json
    ├── generate-ledger-entry.js # Build LEDGER draft (data only)
    ├── append-ledger.js         # Insert entry at top of LEDGER
    ├── update-readme.js         # Update this file
    └── daily-update.sh          # Orchestrator (cron entry point)
```

## Links

- 📒 [Investment Ledger](LEDGER.md)
- 📋 [Strategy Document](STRATEGY.md)

---

*Last updated: 2026-11-10 by Hustle*
