const asyncHandler = require('../utils/asyncHandler');
const marketDataService = require('../services/marketDataService');

/**
 * GET /api/options/:ticker
 * Optional query: ?expiry=YYYY-MM-DD
 */
const getOptions = asyncHandler(async (req, res) => {
  const expiry = req.query.expiry || null;
  const data = await marketDataService.getMarketSnapshot(req.ticker, expiry);

  res.status(200).json({
    success: true,
    data: {
      ticker: data.ticker,
      currentPrice: data.quote.currentPrice,
      change: data.quote.change,
      changePercent: data.quote.changePercent,
      currency: data.quote.currency,
      shortName: data.quote.shortName,
      marketState: data.quote.marketState,
      expiryDates: data.expiryDates,
      selectedExpiry: data.selectedExpiry,
      strikes: data.strikes,
      calls: data.calls,
      puts: data.puts,
      chain: data.chain,
    },
  });
});

module.exports = {
  getOptions,
};
