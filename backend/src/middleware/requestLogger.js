const config = require('../config');

/**
 * Simple request logging middleware.
 */
const requestLogger = (req, res, next) => {
  const start = Date.now();

  res.on('finish', () => {
    const durationMs = Date.now() - start;
    const timestamp = new Date().toISOString();
    const line = `[${timestamp}] ${req.method} ${req.originalUrl} ${res.statusCode} ${durationMs}ms`;

    if (config.nodeEnv !== 'test') {
      // eslint-disable-next-line no-console
      console.log(line);
    }
  });

  next();
};

module.exports = requestLogger;
