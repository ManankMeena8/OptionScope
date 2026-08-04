const express = require('express');
const testRoutes = require('./testRoutes');
const optionsRoutes = require('./optionsRoutes');
const pcrRoutes = require('./pcrRoutes');
const supportResistanceRoutes = require('./supportResistanceRoutes');
const scannerRoutes = require('./scannerRoutes');

const router = express.Router();

router.use(testRoutes);
router.use(optionsRoutes);
router.use(pcrRoutes);
router.use(supportResistanceRoutes);
router.use(scannerRoutes);

module.exports = router;
