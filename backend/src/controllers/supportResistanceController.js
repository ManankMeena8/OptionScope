const asyncHandler = require('../utils/asyncHandler');
const marketDataService = require('../services/marketDataService');
const analyticsService = require('../services/analyticsService');

/**
 * GET /api/support-resistance/:ticker
 * Optional query: ?expiry=YYYY-MM-DD
 */
const getSupportResistance = asyncHandler(async (req, res) => {
  const expiry = req.query.expiry || null;
  const snapshot = await marketDataService.getMarketSnapshot(req.ticker, expiry);
  const result = analyticsService.detectSupportResistance(snapshot);

  res.status(200).json({
    success: true,
    data: {
      ticker: snapshot.ticker,
      selectedExpiry: snapshot.selectedExpiry,
      ...result,
    },
  });
});

module.exports = {
  getSupportResistance,
};
