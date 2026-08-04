const asyncHandler = require('../utils/asyncHandler');
const marketDataService = require('../services/marketDataService');
const analyticsService = require('../services/analyticsService');

/**
 * GET /api/pcr/:ticker
 * Optional query: ?expiry=YYYY-MM-DD
 */
const getPCR = asyncHandler(async (req, res) => {
  const expiry = req.query.expiry || null;
  const snapshot = await marketDataService.getMarketSnapshot(req.ticker, expiry);
  const result = analyticsService.calculatePCR(snapshot);

  res.status(200).json({
    success: true,
    data: {
      ticker: snapshot.ticker,
      selectedExpiry: snapshot.selectedExpiry,
      currentPrice: snapshot.quote.currentPrice,
      ...result,
    },
  });
});

module.exports = {
  getPCR,
};
