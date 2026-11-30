'use strict';

import express, { type Express, Router } from 'express';
import generalController from './controller/general.c.ts';
import appCheckInterceptor from './interceptor/appcheck.interceptor.ts';
import * as messagingController from './controller/messaging.c.ts';
import * as messagingService from './service/messaging.service.ts';

const app: Express = express();
const router = Router();

app.use(express.json());

app.get('/health', generalController.healthCheck);

router.use(appCheckInterceptor);

router.post('/subscribe', messagingController.createNotificationSubscription);
router.post('/subscriptions/all', messagingController.fetchAllSubscriptions);
router.post('/subscriptions/mute', messagingController.muteNotificatonSubscription);
router.post('/subscriptions/remove', messagingController.removeNotificationSubscription);
router.get('/test-publish', messagingService.testPublish);

app.use('/api/v1', router);

app.use((_: any, _res: any) => {
    _res.send('You shall not pass!');
});

export default app;