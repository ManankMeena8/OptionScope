const asyncHandler = require('../utils/asyncHandler');

/**
 * GET /api/test
 */
const getTest = asyncHandler(async (req, res) => {
  res.status(200).json({
    status: 'Backend Running',
  });
});

module.exports = {
  getTest,
};
