'use strict';

import { type SubscriptionData } from '../types/subscription.data.ts';
import { logger } from '../util/logger.ts';
import { DeviceTokenDB } from './db/device.token.db.ts';
import { SubscriptionsDB } from './db/subscriptions.db.ts';
import { getMessaging } from 'firebase-admin/messaging';

const createNotificationSubscription = async (_tokenId: string, _subscriptionData: SubscriptionData) => {


    const deviceTokenDB = new DeviceTokenDB();
    const subscriptionsDB = new SubscriptionsDB();
    const response = {
        Code: -1,
        Message: 'Error',
        Created: false,
    }

    try {
        // get token details matching provided token id;
        const tokenDetailsResponse = await deviceTokenDB.getTokenDetails(_tokenId);

        if (tokenDetailsResponse.Code !== 0) {
            throw 'Failed to fetch token details';
        } else {
            const deviceToken = tokenDetailsResponse.Details.token;
            // subscribe to topic;
            const subResponse = await getMessaging().subscribeToTopic([deviceToken], `${_subscriptionData.callsign}_topic`);

            if (subResponse.failureCount > 0) {
                logger.error('Failed to subscribe to topic:', subResponse.errors);
                throw 'Failed to subscribe to topic';
            }

            // create subscription in db;
            const saved = await subscriptionsDB.createSubscription(_tokenId, _subscriptionData);

            if (saved.Code === 0) {
                response.Code = 0;
                response.Message = 'OK';
                response.Created = true;
            } else {
                response.Message = 'Failed to create notification subscription';
            }
        }
    } catch (e) {
        logger.error(`Failed to create notification subscription: ${e}`);
        response.Message = 'Failed to create notification subscription';
    }

    return response;
};

const fetchAllSubscriptions = async (tokenId: string, simNetwork: string) => {
    const subscriptionsDB = new SubscriptionsDB();
    return await subscriptionsDB.getAllSubscriptions(tokenId, simNetwork);
};

const muteNotificatonSubscription = async (tokenId: string, callsign: string, isActive: boolean, simNetwork: string) => {
    const subscriptionsDB = new SubscriptionsDB();
    return await subscriptionsDB.updateSubscription(tokenId, callsign, isActive, simNetwork);
};

const removeNotificationSubscription = async (tokenId: string, callsign: string, simNetwork: string) => {
    const subscriptionsDB = new SubscriptionsDB();
    const deviceTokenDB = new DeviceTokenDB();

    //  Unsubscribe from topic;
    const tokenDetailsResponse = await deviceTokenDB.getTokenDetails(tokenId);
    if (tokenDetailsResponse.Code !== 0) {
        logger.error(`Failed to fetch token details for tokenId ${tokenId}: ${tokenDetailsResponse.Message}`);
        throw 'Failed to fetch token details';
    } else {
        const deviceToken = tokenDetailsResponse.Details.token;
        const subResponse = await getMessaging().unsubscribeFromTopic([deviceToken], `${callsign}_topic`);

        if (subResponse.failureCount > 0) {
            logger.error('Failed to unsubscribe from topic:', subResponse.errors);
            throw 'Failed to unsubscribe from topic';
        }
    }

    return await subscriptionsDB.removeSubscription(tokenId, callsign, simNetwork);
};


const testPublish = async () => {
    try {
        const message = {
            notification: {
                title: 'EGLL_TWR is now online',
                body: 'London Control has come online.',
            },
            topic: 'EGLL_TWR_topic',
        };

        const response = await getMessaging().send(message);
        logger.info('Successfully sent message:', response);
    } catch (error) {
        logger.error('Error sending message:', error);
    }
};

export {
    createNotificationSubscription,
    fetchAllSubscriptions,
    muteNotificatonSubscription,
    removeNotificationSubscription,
    testPublish
};