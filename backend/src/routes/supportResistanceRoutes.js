const express = require('express');
const validateTicker = require('../middleware/validateTicker');
const {
  getSupportResistance,
} = require('../controllers/supportResistanceController');

const router = express.Router();

router.get('/support-resistance/:ticker', validateTicker, getSupportResistance);

module.exports = router;
