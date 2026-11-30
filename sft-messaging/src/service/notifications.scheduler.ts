'use strict';

import { getMessaging } from 'firebase-admin/messaging';
import { logger } from '../util/logger.ts';
import { SubscriptionsDB } from './db/subscriptions.db.ts';
import * as sftService from './sft.service.ts';

const PREVIOUS_CONTROLLERS_LIST: any = {
    vatsim: [],
    ivao: [],
};
const subscriptionsDb = new SubscriptionsDB();

const processNotifications = async (simNetwork: string) => {
    try {
        logger.info(`[${simNetwork}] Processing notifications...`);
        
        let onlineControllersResponse = await sftService.getControllerCallsigns(simNetwork);

        if (onlineControllersResponse.Code !== 0) {
            logger.error(`[${simNetwork}] Failed to fetch online controllers: ${onlineControllersResponse.Message}`);
            return;
        }

        if (PREVIOUS_CONTROLLERS_LIST[simNetwork].length === 0) {
            PREVIOUS_CONTROLLERS_LIST[simNetwork].push(...onlineControllersResponse.Controllers);

            logger.info(`[${simNetwork}] Initial controllers list populated. ${JSON.stringify(PREVIOUS_CONTROLLERS_LIST[simNetwork])}`);
            return;
        }

        const subscriptions = await subscriptionsDb.getAllSubscriptionsWithNetwork(simNetwork);

        if (subscriptions.Code !== 0) {
            logger.error(`[${simNetwork}] Failed to fetch subscriptions: ${subscriptions.Message}`);
            return;
        }

        const currentControllers = onlineControllersResponse.Controllers;
        const previousControllers = PREVIOUS_CONTROLLERS_LIST[simNetwork];

        const registeredCallsigns = subscriptions.Subscriptions.map((sub: any) => sub.callsign);

        const uniqueRegisteredCallsigns = Array.from(new Set(registeredCallsigns));

        logger.info(`[${simNetwork}] Unique subscribed callsigns: ${uniqueRegisteredCallsigns.join(', ')}`);

        for (const callsign of uniqueRegisteredCallsigns) {
            const isNewlyOnline = currentControllers.includes(callsign) && !previousControllers.includes(callsign);

            if (isNewlyOnline) {
                logger.info(`[${simNetwork}] Controller ${callsign} is now online. Sending notifications...`);

                let topic = '';

                if (callsign.includes('_CTR')) {
                    topic = `${callsign}_topic`;
                } else {
                    const parts = callsign.split('_');

                    if (parts.length < 2) {
                        logger.warn(`[${simNetwork}] Unexpected callsign format for ${callsign}. Skipping notification.`);
                        continue;
                    }

                    const baseCallsign = `${parts[0]}_${parts[parts.length - 1]}`;
                    topic = `${baseCallsign}_topic`;
                }

                try {
                    await getMessaging().send({
                        topic: topic,
                        notification: {
                            title: `[${simNetwork.toUpperCase()}] ${callsign} is now online`,
                            body: `Controller ${callsign} is now online on ${simNetwork.toUpperCase()}.`,
                        },
                    });

                    logger.info(`[${simNetwork}] Notification sent for controller ${callsign} on topic ${topic}`);
                } catch (e) {
                    logger.error(`[${simNetwork}] Failed to send notification for controller ${callsign}: ${e}`);
                }
            }
        }

        PREVIOUS_CONTROLLERS_LIST[simNetwork] = currentControllers;

        logger.debug(`[${simNetwork}] Notifications processing completed.`);
    } catch (e) {
        logger.error(`[${simNetwork}] Error processing notifications: ${e}`);
    }
};

export { processNotifications };
