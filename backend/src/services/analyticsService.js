const config = require('../config');
const AppError = require('../utils/AppError');

/**
 * AnalyticsService – pure analytics over normalized option-chain data.
 * Kept separate from controllers and market-data fetching.
 */
class AnalyticsService {
  /**
   * Put-Call Ratio = Total Put OI / Total Call OI
   * @param {{ calls: Array, puts: Array }} chain
   */
  calculatePCR(chain) {
    const { calls, puts } = this.#requireContracts(chain);

    const totalCallOI = this.#sum(calls, 'openInterest');
    const totalPutOI = this.#sum(puts, 'openInterest');

    if (totalCallOI === 0) {
      throw new AppError(
        'Cannot calculate PCR: total call open interest is zero',
        422,
        'ANALYTICS_ERROR'
      );
    }

    const pcr = totalPutOI / totalCallOI;

    return {
      pcr: this.#round(pcr, 4),
      totalCallOI,
      totalPutOI,
      interpretation: this.#interpretPCR(pcr),
    };
  }

  /**
   * Support = strike with highest Put OI
   * Resistance = strike with highest Call OI
   * @param {{ calls: Array, puts: Array, quote?: object }} chain
   */
  detectSupportResistance(chain) {
    const { calls, puts } = this.#requireContracts(chain);

    const highestPut = this.#maxBy(puts, 'openInterest');
    const highestCall = this.#maxBy(calls, 'openInterest');

    if (!highestPut || !highestCall) {
      throw new AppError(
        'Unable to detect support/resistance from empty option chain',
        422,
        'ANALYTICS_ERROR'
      );
    }

    return {
      support: {
        strike: highestPut.strike,
        openInterest: highestPut.openInterest,
        volume: highestPut.volume,
        lastPrice: highestPut.lastPrice,
      },
      resistance: {
        strike: highestCall.strike,
        openInterest: highestCall.openInterest,
        volume: highestCall.volume,
        lastPrice: highestCall.lastPrice,
      },
      currentPrice: chain.quote?.currentPrice ?? null,
    };
  }

  /**
   * Highest Call OI and Highest Put OI contracts.
   * @param {{ calls: Array, puts: Array }} chain
   */
  getHighestOI(chain) {
    const { calls, puts } = this.#requireContracts(chain);

    const highestCallOI = this.#maxBy(calls, 'openInterest');
    const highestPutOI = this.#maxBy(puts, 'openInterest');

    return {
      highestCallOI: highestCallOI
        ? this.#contractSummary(highestCallOI, 'CALL')
        : null,
      highestPutOI: highestPutOI
        ? this.#contractSummary(highestPutOI, 'PUT')
        : null,
    };
  }

  /**
   * Highest volume contract across calls and puts.
   * @param {{ calls: Array, puts: Array }} chain
   */
  getHighestVolume(chain) {
    const { calls, puts } = this.#requireContracts(chain);
    const all = [...calls, ...puts];
    const top = this.#maxBy(all, 'volume');

    return {
      highestVolume: top ? this.#contractSummary(top, top.type) : null,
    };
  }

  /**
   * Volume spike: current volume > average volume × threshold.
   * @param {{ calls: Array, puts: Array }} chain
   * @param {number} [threshold]
   */
  detectVolumeSpikes(chain, threshold = config.analytics.volumeSpikeThreshold) {
    const { calls, puts } = this.#requireContracts(chain);
    const all = [...calls, ...puts];
    const averageVolume = this.#average(all, 'volume');

    const spikes = all
      .filter((c) => c.volume > averageVolume * threshold && c.volume > 0)
      .sort((a, b) => b.volume - a.volume)
      .map((c) => ({
        ...this.#contractSummary(c, c.type),
        averageVolume: this.#round(averageVolume, 2),
        spikeRatio: averageVolume > 0 ? this.#round(c.volume / averageVolume, 2) : null,
      }));

    return {
      threshold,
      averageVolume: this.#round(averageVolume, 2),
      count: spikes.length,
      spikes: spikes.slice(0, 20),
    };
  }

  /**
   * OI build-up: OI significantly above average with meaningful volume.
   * Yahoo does not provide day-over-day OI change; this uses an elevated
   * OI + volume heuristic suitable for a single snapshot.
   * @param {{ calls: Array, puts: Array }} chain
   * @param {number} [threshold]
   */
  detectOIBuildup(chain, threshold = config.analytics.oiBuildupThreshold) {
    const { calls, puts } = this.#requireContracts(chain);
    const all = [...calls, ...puts];
    const averageOI = this.#average(all, 'openInterest');
    const minVolume = config.analytics.oiBuildupMinVolume;

    const buildups = all
      .filter(
        (c) =>
          c.openInterest > averageOI * threshold &&
          c.volume >= minVolume
      )
      .sort((a, b) => b.openInterest - a.openInterest)
      .map((c) => ({
        ...this.#contractSummary(c, c.type),
        averageOI: this.#round(averageOI, 2),
        buildupRatio:
          averageOI > 0 ? this.#round(c.openInterest / averageOI, 2) : null,
      }));

    return {
      threshold,
      averageOI: this.#round(averageOI, 2),
      minVolume,
      count: buildups.length,
      buildups: buildups.slice(0, 20),
    };
  }

  /**
   * Full scanner payload for GET /api/scanner/:ticker
   * @param {object} chain Normalized market snapshot
   */
  runScanner(chain) {
    const highestOI = this.getHighestOI(chain);
    const { highestVolume } = this.getHighestVolume(chain);
    const volumeSpike = this.detectVolumeSpikes(chain);
    const oiBuildup = this.detectOIBuildup(chain);
    const supportResistance = this.detectSupportResistance(chain);
    const pcr = this.calculatePCR(chain);

    const summary = this.#buildScannerSummary({
      pcr,
      supportResistance,
      volumeSpike,
      oiBuildup,
      currentPrice: chain.quote?.currentPrice,
    });

    return {
      ticker: chain.ticker,
      selectedExpiry: chain.selectedExpiry,
      currentPrice: chain.quote?.currentPrice ?? null,
      highestOI,
      highestVolume,
      volumeSpike,
      oiBuildup,
      support: supportResistance.support,
      resistance: supportResistance.resistance,
      pcr: pcr.pcr,
      scannerSummary: summary,
    };
  }

  /**
   * @private
   */
  #buildScannerSummary({ pcr, supportResistance, volumeSpike, oiBuildup, currentPrice }) {
    const signals = [];
    let bullishScore = 0;
    let bearishScore = 0;

    // PCR interpretation
    if (pcr.pcr > 1.2) {
      bullishScore += 2;
      signals.push('Elevated PCR suggests put-heavy positioning (contrarian bullish)');
    } else if (pcr.pcr < 0.7) {
      bearishScore += 2;
      signals.push('Low PCR suggests call-heavy positioning (contrarian bearish)');
    } else {
      signals.push('PCR is in a neutral range');
    }

    // Price vs support/resistance
    if (currentPrice != null && supportResistance.support && supportResistance.resistance) {
      const { strike: support } = supportResistance.support;
      const { strike: resistance } = supportResistance.resistance;

      if (currentPrice <= support * 1.01) {
        bullishScore += 1;
        signals.push('Price is near strong put-OI support');
      }
      if (currentPrice >= resistance * 0.99) {
        bearishScore += 1;
        signals.push('Price is near strong call-OI resistance');
      }
      if (currentPrice > support && currentPrice < resistance) {
        signals.push('Price is trading between support and resistance');
      }
    }

    // Activity signals
    if (volumeSpike.count > 0) {
      const callSpikes = volumeSpike.spikes.filter((s) => s.type === 'CALL').length;
      const putSpikes = volumeSpike.spikes.filter((s) => s.type === 'PUT').length;
      if (callSpikes > putSpikes) {
        bullishScore += 1;
        signals.push('Call volume spikes detected');
      } else if (putSpikes > callSpikes) {
        bearishScore += 1;
        signals.push('Put volume spikes detected');
      } else {
        signals.push('Mixed volume spikes across calls and puts');
      }
    }

    if (oiBuildup.count > 0) {
      const callBuild = oiBuildup.buildups.filter((b) => b.type === 'CALL').length;
      const putBuild = oiBuildup.buildups.filter((b) => b.type === 'PUT').length;
      if (putBuild > callBuild) {
        bullishScore += 1;
        signals.push('Put OI build-up detected (supportive)');
      } else if (callBuild > putBuild) {
        bearishScore += 1;
        signals.push('Call OI build-up detected (resistance)');
      } else {
        signals.push('Balanced OI build-up across calls and puts');
      }
    }

    let signal = 'Neutral';
    if (bullishScore - bearishScore >= 2) {
      signal = 'Strong Bullish Signal';
    } else if (bearishScore - bullishScore >= 2) {
      signal = 'Strong Bearish Signal';
    }

    return {
      signal,
      bullishScore,
      bearishScore,
      signals,
    };
  }

  /**
   * @private
   */
  #interpretPCR(pcr) {
    if (pcr > 1.2) {
      return {
        bias: 'Bullish',
        description:
          'PCR above 1.2 indicates elevated put open interest relative to calls, often interpreted as a contrarian bullish signal.',
      };
    }
    if (pcr < 0.7) {
      return {
        bias: 'Bearish',
        description:
          'PCR below 0.7 indicates elevated call open interest relative to puts, often interpreted as a contrarian bearish signal.',
      };
    }
    return {
      bias: 'Neutral',
      description: 'PCR is within a balanced range between 0.7 and 1.2.',
    };
  }

  /**
   * @private
   */
  #requireContracts(chain) {
    if (!chain || (!Array.isArray(chain.calls) && !Array.isArray(chain.puts))) {
      throw new AppError('Option chain data is required for analytics', 422, 'ANALYTICS_ERROR');
    }

    const calls = chain.calls || [];
    const puts = chain.puts || [];

    if (calls.length === 0 && puts.length === 0) {
      throw new AppError('Empty option chain', 404, 'EMPTY_OPTION_CHAIN');
    }

    return { calls, puts };
  }

  /**
   * @private
   */
  #sum(items, key) {
    return items.reduce((acc, item) => acc + (Number(item[key]) || 0), 0);
  }

  /**
   * @private
   */
  #average(items, key) {
    if (!items.length) return 0;
    return this.#sum(items, key) / items.length;
  }

  /**
   * @private
   */
  #maxBy(items, key) {
    if (!items.length) return null;
    return items.reduce((best, item) =>
      (Number(item[key]) || 0) > (Number(best[key]) || 0) ? item : best
    );
  }

  /**
   * @private
   */
  #contractSummary(contract, type) {
    return {
      type: type || contract.type,
      contractSymbol: contract.contractSymbol,
      strike: contract.strike,
      openInterest: contract.openInterest,
      volume: contract.volume,
      lastPrice: contract.lastPrice,
      impliedVolatility: contract.impliedVolatility,
      inTheMoney: contract.inTheMoney,
    };
  }

  /**
   * @private
   */
  #round(value, decimals = 2) {
    const factor = 10 ** decimals;
    return Math.round(value * factor) / factor;
  }
}

module.exports = new AnalyticsService();
