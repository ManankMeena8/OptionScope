# OptionScope Backend

Node.js / Express REST API that fetches live option-chain data from Yahoo Finance and serves normalized analytics for the OptionScope Flutter app.

## Stack

- Node.js
- Express.js
- yahoo-finance2
- dotenv
- cors
- axios

## Structure

```
backend/
├── src/
│   ├── controllers/
│   ├── routes/
│   ├── services/
│   ├── middleware/
│   ├── utils/
│   ├── config/
│   └── app.js
├── server.js
├── .env.example
├── package.json
└── README.md
```

## Setup

```bash
cd backend
cp .env.example .env
npm install
```

## Run

```bash
# production
npm start

# development (auto-reload)
npm run dev
```

Server defaults to `http://localhost:3000`.

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/test` | Health check for backend |
| GET | `/api/options/:ticker` | Current price, expiries, option chain |
| GET | `/api/pcr/:ticker` | Put-Call Ratio + interpretation |
| GET | `/api/support-resistance/:ticker` | Support & resistance from OI |
| GET | `/api/scanner/:ticker` | Highest OI/volume, spikes, summary |

### Optional query

All ticker endpoints accept `?expiry=YYYY-MM-DD` to select a specific expiration. Without it, the nearest available expiry is used.

### Examples

```bash
curl http://localhost:3000/api/test
curl http://localhost:3000/api/options/AAPL
curl http://localhost:3000/api/pcr/AAPL
curl http://localhost:3000/api/support-resistance/SPY
curl http://localhost:3000/api/scanner/TSLA
curl "http://localhost:3000/api/options/AAPL?expiry=2026-08-15"
```

## Analytics

- **PCR** = Total Put OI / Total Call OI
- **Support** = Strike with highest Put OI
- **Resistance** = Strike with highest Call OI
- **Volume Spike** = Volume > average volume × threshold
- **OI Build-up** = OI > average OI × threshold with meaningful volume
- **Scanner Summary** = Strong Bullish / Strong Bearish / Neutral

## Environment Variables

See `.env.example` for all configurable values.

## Notes

- Flutter must never call Yahoo Finance directly; this backend is the sole market-data gateway.
- Responses are normalized JSON — raw Yahoo payloads are never exposed.
- Invalid tickers, empty chains, timeouts, and upstream failures return clear HTTP error responses.
