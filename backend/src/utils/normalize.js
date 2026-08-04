/**
 * Normalize a value that may be missing, null, or NaN.
 * @param {unknown} value
 * @param {number} [fallback=0]
 * @returns {number}
 */
const toNumber = (value, fallback = 0) => {
  if (value === null || value === undefined || value === '') {
    return fallback;
  }
  const n = Number(value);
  return Number.isFinite(n) ? n : fallback;
};

/**
 * Format a Date or timestamp as ISO date string (YYYY-MM-DD).
 * @param {Date|string|number} value
 * @returns {string|null}
 */
const toExpiryDate = (value) => {
  if (!value) return null;
  const date = value instanceof Date ? value : new Date(value);
  if (Number.isNaN(date.getTime())) return null;
  return date.toISOString().slice(0, 10);
};

/**
 * Normalize a single call/put contract from Yahoo Finance.
 * @param {object} contract
 * @param {'CALL'|'PUT'} type
 */
const normalizeContract = (contract, type) => ({
  type,
  contractSymbol: contract.contractSymbol || null,
  strike: toNumber(contract.strike),
  lastPrice: toNumber(contract.lastPrice),
  change: toNumber(contract.change),
  percentChange: toNumber(contract.percentChange),
  volume: toNumber(contract.volume),
  openInterest: toNumber(contract.openInterest),
  // Yahoo options payload does not expose day-over-day OI change
  changeOI: null,
  bid: toNumber(contract.bid),
  ask: toNumber(contract.ask),
  impliedVolatility: toNumber(contract.impliedVolatility),
  inTheMoney: Boolean(contract.inTheMoney),
  expiration: toExpiryDate(contract.expiration || contract.expirationDate),
});

/**
 * Normalize underlying quote fields used by the API.
 * @param {object} quote
 */
const normalizeQuote = (quote = {}) => {
  const currentPrice = toNumber(
    quote.regularMarketPrice ?? quote.postMarketPrice ?? quote.preMarketPrice
  );
  const previousClose = toNumber(quote.regularMarketPreviousClose);
  const change = toNumber(quote.regularMarketChange);
  const changePercent = toNumber(quote.regularMarketChangePercent);

  return {
    symbol: quote.symbol || null,
    shortName: quote.shortName || quote.longName || null,
    currency: quote.currency || 'USD',
    currentPrice,
    previousClose,
    change,
    changePercent,
    marketState: quote.marketState || null,
  };
};

/**
 * Normalize a full options payload for API responses.
 * @param {object} raw
 * @param {string} [selectedExpiry]
 */
const normalizeOptionsPayload = (raw, selectedExpiry = null) => {
  const expiryDates = (raw.expirationDates || [])
    .map(toExpiryDate)
    .filter(Boolean);

  const optionBlock = raw.options && raw.options[0] ? raw.options[0] : null;
  const calls = optionBlock
    ? (optionBlock.calls || []).map((c) => normalizeContract(c, 'CALL'))
    : [];
  const puts = optionBlock
    ? (optionBlock.puts || []).map((p) => normalizeContract(p, 'PUT'))
    : [];

  const expiry =
    selectedExpiry ||
    toExpiryDate(optionBlock?.expirationDate) ||
    expiryDates[0] ||
    null;

  const chain = [...calls, ...puts]
    .sort((a, b) => a.strike - b.strike)
    .reduce((acc, contract) => {
      let row = acc.find((r) => r.strike === contract.strike);
      if (!row) {
        row = { strike: contract.strike, call: null, put: null };
        acc.push(row);
      }
      if (contract.type === 'CALL') row.call = contract;
      if (contract.type === 'PUT') row.put = contract;
      return acc;
    }, []);

  return {
    ticker: (raw.underlyingSymbol || raw.quote?.symbol || '').toUpperCase(),
    quote: normalizeQuote(raw.quote),
    expiryDates,
    selectedExpiry: expiry,
    strikes: (raw.strikes || []).map((s) => toNumber(s)),
    calls,
    puts,
    chain,
  };
};

module.exports = {
  toNumber,
  toExpiryDate,
  normalizeContract,
  normalizeQuote,
  normalizeOptionsPayload,
};
