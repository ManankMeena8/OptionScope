require('dotenv').config();

const parseNumber = (value, fallback) => {
  const parsed = Number(value);
  return Number.isFinite(parsed) ? parsed : fallback;
};

const config = {
  port: parseNumber(process.env.PORT, 3000),
  nodeEnv: process.env.NODE_ENV || 'development',
  corsOrigin: process.env.CORS_ORIGIN || '*',
  requestTimeoutMs: parseNumber(process.env.REQUEST_TIMEOUT_MS, 15000),
  analytics: {
    volumeSpikeThreshold: parseNumber(process.env.VOLUME_SPIKE_THRESHOLD, 2.5),
    oiBuildupThreshold: parseNumber(process.env.OI_BUILDUP_THRESHOLD, 2.0),
    oiBuildupMinVolume: parseNumber(process.env.OI_BUILDUP_MIN_VOLUME, 100),
  },
};

module.exports = config;
