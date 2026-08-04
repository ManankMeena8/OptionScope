const AppError = require('../utils/AppError');
const config = require('../config');

/**
 * Centralized Express error handler.
 */
// eslint-disable-next-line no-unused-vars
const errorHandler = (err, req, res, next) => {
  let statusCode = err.statusCode || 500;
  let code = err.code || 'INTERNAL_ERROR';
  let message = err.message || 'Internal server error';

  // Remap upstream/Yahoo errors only when the error is not already operational.
  if (!err.isOperational) {
    if (err.name === 'FailedYahooValidationError' || err.result?.quoteType === 'NONE') {
      statusCode = 404;
      code = 'INVALID_TICKER';
      message = 'Invalid ticker or ticker not found';
    } else if (
      err.message &&
      /no data|invalid symbol|quote.*unavailable|failed yahoo/i.test(err.message)
    ) {
      statusCode = 404;
      code = 'INVALID_TICKER';
      message = err.message;
    } else if (err.code === 'ECONNABORTED' || err.code === 'ETIMEDOUT' || err.name === 'TimeoutError') {
      statusCode = 504;
      code = 'UPSTREAM_TIMEOUT';
      message = 'Market data request timed out. Please try again';
    } else if (err.code === 'ENOTFOUND' || err.code === 'ECONNREFUSED' || err.code === 'EAI_AGAIN') {
      statusCode = 503;
      code = 'MARKET_DATA_UNAVAILABLE';
      message = 'Yahoo Finance is currently unavailable';
    }
  }

  if (statusCode >= 500 && config.nodeEnv !== 'production') {
    // eslint-disable-next-line no-console
    console.error(err);
  } else if (statusCode >= 500) {
    // eslint-disable-next-line no-console
    console.error(`[${code}] ${message}`);
  }

  res.status(statusCode).json({
    success: false,
    error: {
      code,
      message,
      ...(config.nodeEnv === 'development' && !err.isOperational
        ? { stack: err.stack }
        : {}),
    },
  });
};

/**
 * 404 handler for unmatched routes.
 */
const notFoundHandler = (req, res, next) => {
  next(new AppError(`Route not found: ${req.method} ${req.originalUrl}`, 404, 'NOT_FOUND'));
};

module.exports = {
  errorHandler,
  notFoundHandler,
};
