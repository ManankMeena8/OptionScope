const asyncHandler = require('../utils/asyncHandler');
const marketDataService = require('../services/marketDataService');
const analyticsService = require('../services/analyticsService');

/**
 * GET /api/scanner/:ticker
 * Optional query: ?expiry=YYYY-MM-DD
 */
const getScanner = asyncHandler(async (req, res) => {
  const expiry = req.query.expiry || null;
  const snapshot = await marketDataService.getMarketSnapshot(req.ticker, expiry);
  const result = analyticsService.runScanner(snapshot);

  res.status(200).json({
    success: true,
    data: result,
  });
});

module.exports = {
  getScanner,
};
