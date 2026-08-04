const express = require('express');
const validateTicker = require('../middleware/validateTicker');
const { getOptions } = require('../controllers/optionsController');

const router = express.Router();

router.get('/options/:ticker', validateTicker, getOptions);

module.exports = router;
