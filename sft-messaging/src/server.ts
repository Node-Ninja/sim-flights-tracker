'use strict';

import admin, { type ServiceAccount } from 'firebase-admin';
import mongoose from 'mongoose';
import { readFileSync } from 'node:fs';
import cron from 'node-cron';
import app from './app.ts';
import { logger } from './util/logger.ts';
import { processNotifications } from './service/notifications.scheduler.ts';

let mongoConnection: mongoose.Mongoose;
const PORT: number = 3000;
const MONGO_URI: string = process.env.MONGO_URI || 'mongodb://localhost:27017/simflightstracker';
const mongoOptions: mongoose.ConnectOptions = {
  retryWrites: true,
  dbName: process.env.MONGO_DATABASE || 'sfttest',
  auth: { 
    username: process.env.MONGO_USER,
    password: process.env.MONGO_PASSWORD
  },
};

try {
  mongoConnection = await mongoose.connect(MONGO_URI, mongoOptions);

  logger.info(`Mongo connection established to ${MONGO_URI}`);

} catch (error) {
  logger.error('Failed to connect to MongoDB:', error);
  process.exit(1);

} finally {
  // log close;
}


// initialize firebase app
const defaultServiceAccountPath = new URL('../data/fba.json', import.meta.url);
const serviceAccountSource = process.env.FBA_JSON_PATH || defaultServiceAccountPath;
const serviceAccount = JSON.parse(readFileSync(serviceAccountSource, 'utf-8')) as ServiceAccount;

const adminApp = admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

//  set notifs scheduler;
cron.schedule('*/1 * * * *', async () => {
  await processNotifications('vatsim');
  await processNotifications('ivao');
});

logger.info(`Firebase Admin SDK initialized successfully. ${adminApp.name}`);

app.listen(PORT, () => {
  logger.info(`Server is running on port ${PORT}`);
});

mongoConnection.connection.on('error', (err) => {
  logger.error('MongoDB connection error:', err);
});

mongoConnection.connection.on('connected', () => {
  logger.info('MongoDB connection established successfully.');
});

mongoConnection.connection.on('disconnected', () => {
  logger.warn('MongoDB connection lost. Attempting to reconnect...');
});
