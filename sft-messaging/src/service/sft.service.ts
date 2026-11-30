'use strict';

import admin from 'firebase-admin';
import * as firebaseService from './firebase.service.ts';
import { logger } from "../util/logger.ts";

// The API inside the cluster, and the Firebase web app whose App Check tokens it accepts.
// Both can be overridden to run against a local API or another Firebase project.
const SFT_API_URL: string = process.env.SFT_API_URL || 'http://sim-flights-tracker:8080';
const FIREBASE_APP_ID: string = process.env.FIREBASE_APP_ID || '1:93359660341:web:4b4dab4aaf9c1f230fc07c';


const getControllerCallsigns = async (simNetwork: string): Promise<{ Code: number, Message: string, Controllers: string[] }> => {
    let response = {
        Code: -1,
        Message: 'Error',
        Controllers: [] as string[],
    };

    try {
        let apiUrl = `${SFT_API_URL}/api/v2/${simNetwork}/live-data`;

        const appCheckToken = await firebaseService.generateAppCheckToken(FIREBASE_APP_ID);

        const apiResponse = await fetch(apiUrl, {
            method: 'POST',
            headers: {
                'Authorization': `Bearer ${appCheckToken}`,
            }
        });

        const apiData = await apiResponse.json();

        if (apiData && apiData.controllers) {
            const onlineControllers = apiData.controllers.filter((controller: any) => controller.facility != 'OBSERVER' && controller.frequency !== '199.998');
            const callsigns = onlineControllers.map((controller: any) => {
                if (controller.callsign.includes('_CTR')) {
                    return controller.callsign;
                } else {
                    const parts = controller.callsign.split('_');

                    if (parts.length < 2) {
                        logger.warn(`Unexpected callsign format for ${controller.callsign}. Skipping.`);
                        return null;
                    }

                    return `${parts[0]}_${parts[parts.length - 1]}`;
                }
            });

            response.Code = 0;
            response.Message = 'OK';
            response.Controllers = callsigns.filter((callsign: string) => callsign !== null) as string[];
        } else {
            response.Message = 'Failed to fetch controllers data';
        }


    } catch (e) {
        logger.error('Error fetching controllers data:', e);
    }

    return response;
};

export { getControllerCallsigns };