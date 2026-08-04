const YahooFinance = require('yahoo-finance2').default;
const AppError = require('../utils/AppError');
const config = require('../config');
const { normalizeOptionsPayload, toExpiryDate } = require('../utils/normalize');

const yahooFinance = new YahooFinance({
  suppressNotices: ['yahooSurvey'],
});

/**
 * Race a promise against a timeout.
 * @template T
 * @param {Promise<T>} promise
 * @param {number} ms
 * @param {string} label
 * @returns {Promise<T>}
 */
const withTimeout = (promise, ms, label) => {
  let timer;
  const timeout = new Promise((_, reject) => {
    timer = setTimeout(() => {
      const err = new AppError(
        `${label} timed out after ${ms}ms`,
        504,
        'UPSTREAM_TIMEOUT'
      );
      err.name = 'TimeoutError';
      reject(err);
    }, ms);
  });

  return Promise.race([promise, timeout]).finally(() => clearTimeout(timer));
};

/**
 * MarketDataService – fetches and normalizes Yahoo Finance options data.
 * Controllers never receive raw Yahoo responses.
 */
class MarketDataService {
  /**
   * Fetch current stock quote price.
   * @param {string} ticker
   */
  async getCurrentPrice(ticker) {
    try {
      const quote = await withTimeout(
        yahooFinance.quote(ticker),
        config.requestTimeoutMs,
        'Quote request'
      );

      if (!quote || quote.regularMarketPrice === undefined) {
        throw new AppError(
          `Unable to fetch price for ticker: ${ticker}`,
          404,
          'INVALID_TICKER'
        );
      }

      return {
        symbol: quote.symbol,
        currentPrice: Number(quote.regularMarketPrice) || 0,
        change: Number(quote.regularMarketChange) || 0,
        changePercent: Number(quote.regularMarketChangePercent) || 0,
        currency: quote.currency || 'USD',
        marketState: quote.marketState || null,
      };
    } catch (err) {
      this.#rethrow(err, ticker);
    }
  }

  /**
   * Fetch available option expiry dates.
   * @param {string} ticker
   * @returns {Promise<string[]>}
   */
  async getExpiryDates(ticker) {
    const data = await this.#fetchOptions(ticker);
    return (data.expirationDates || []).map(toExpiryDate).filter(Boolean);
  }

  /**
   * Fetch normalized option chain for a ticker (nearest or specified expiry).
   * @param {string} ticker
   * @param {string} [expiry] YYYY-MM-DD
   */
  async getOptionChain(ticker, expiry = null) {
    const raw = await this.#fetchOptions(ticker, expiry);

    if (!raw.options || raw.options.length === 0) {
      throw new AppError(
        `Empty option chain for ticker: ${ticker}`,
        404,
        'EMPTY_OPTION_CHAIN'
      );
    }

    return normalizeOptionsPayload(raw, expiry);
  }

  /**
   * Combined payload used by most analytics endpoints.
   * Minimizes upstream calls by fetching options once (includes quote).
   * @param {string} ticker
   * @param {string} [expiry]
   */
  async getMarketSnapshot(ticker, expiry = null) {
    return this.getOptionChain(ticker, expiry);
  }

  /**
   * @param {string} ticker
   * @param {string|null} expiry
   * @private
   */
  async #fetchOptions(ticker, expiry = null) {
    try {
      const queryOptions = {};
      if (expiry) {
        queryOptions.date = expiry;
      }

      const raw = await withTimeout(
        yahooFinance.options(ticker, queryOptions),
        config.requestTimeoutMs,
        'Options request'
      );

      if (!raw || !raw.quote) {
        throw new AppError(
          `Invalid ticker or options data unavailable: ${ticker}`,
          404,
          'INVALID_TICKER'
        );
      }

      if (raw.quote.quoteType === 'NONE' || raw.quote.regularMarketPrice == null) {
        throw new AppError(
          `Invalid ticker or ticker not found: ${ticker}`,
          404,
          'INVALID_TICKER'
        );
      }

      return raw;
    } catch (err) {
      this.#rethrow(err, ticker);
    }
  }

  /**
   * @param {Error} err
   * @param {string} ticker
   * @private
   */
  #rethrow(err, ticker) {
    if (err instanceof AppError) {
      throw err;
    }

    if (
      err.message &&
      /not found|no options|invalid|failed yahoo/i.test(err.message)
    ) {
      throw new AppError(
        `Invalid ticker or options data unavailable: ${ticker}`,
        404,
        'INVALID_TICKER'
      );
    }

    throw err;
  }
}

module.exports = new MarketDataService();
