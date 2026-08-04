const express = require('express');
const validateTicker = require('../middleware/validateTicker');
const { getScanner } = require('../controllers/scannerController');

const router = express.Router();

router.get('/scanner/:ticker', validateTicker, getScanner);

module.exports = router;
