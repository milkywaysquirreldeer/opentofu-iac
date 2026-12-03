const express = require('express');
const indexRouter = require('./routes/indexRouter');
const app = express();
const PORT = process.env.PORT || 3000;

app.use('/', indexRouter);

app.get('{*splat}', (req, res) => {
  res.status(404).send('404 Not Found');
});

app.all('{*splat}', (req, res) => {
  res.status(403).send('403 Forbidden');
});

app.listen(PORT, () => {
  console.log(`Listening on port ${PORT}...`);
});
