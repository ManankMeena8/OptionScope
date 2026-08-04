const AppError = require('../utils/AppError');

const TICKER_PATTERN = /^[A-Za-z0-9.^&=-]{1,15}$/;

/**
 * Validates and normalizes `:ticker` route params.
 */
const validateTicker = (req, res, next) => {
  const raw = req.params.ticker;

  if (!raw || typeof raw !== 'string' || !raw.trim()) {
    return next(new AppError('Ticker is required', 400, 'VALIDATION_ERROR'));
  }

  const ticker = raw.trim().toUpperCase();

  if (!TICKER_PATTERN.test(ticker)) {
    return next(
      new AppError(
        'Invalid ticker format. Use letters, numbers, and common symbols only (e.g. AAPL, SPY, BRK-B)',
        400,
        'VALIDATION_ERROR'
      )
    );
  }

  req.ticker = ticker;
  return next();
};

module.exports = validateTicker;
