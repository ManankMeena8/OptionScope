const express = require('express');
const validateTicker = require('../middleware/validateTicker');
const { getPCR } = require('../controllers/pcrController');

const router = express.Router();

router.get('/pcr/:ticker', validateTicker, getPCR);

module.exports = router;
