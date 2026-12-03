const express = require('express');
const indexRouter = express.Router({ caseSensitive: true, strict: true });

indexRouter.get('/', (req, res) => {
  res.send('Hello, world!');
});

module.exports = indexRouter;
