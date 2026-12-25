const express = require('express');
const app = express();

const PORT = process.env.PORT || 3000;
const APP_ENV = process.env.APP_ENV || 'dev';
const APP_VERSION = process.env.APP_VERSION || 'v1.0.0';

app.get('/health', (req, res) => {
  res.json({
    status: 'UP',
    service: 'cap06-gitops-app',
    env: APP_ENV,
    version: APP_VERSION
  });
});

app.get('/', (req, res) => {
  res.json({
    brand: 'SrinuTechGuru',
    project: 'Cap06: GitHub -> Jenkins CI -> ArgoCD CD',
    environment: APP_ENV,
    version: APP_VERSION
  });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Cap06 running on :${PORT} (${APP_ENV}, ${APP_VERSION})`);
});
