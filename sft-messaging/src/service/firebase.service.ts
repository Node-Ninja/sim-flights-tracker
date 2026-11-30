'use strict';

import admin from 'firebase-admin';

const CURRENT_TOKEN: string = '';

const generateAppCheckToken = async (appId: string): Promise<string> => {
    try {

        if (CURRENT_TOKEN) {
            const decodedToken = await admin.appCheck().verifyToken(CURRENT_TOKEN);
            const currentTime = Math.floor(Date.now() / 1000);
            const tokenExpiryTime = decodedToken.token.exp;

            if (tokenExpiryTime - currentTime > 120) {
                return CURRENT_TOKEN;
            }
        }

        const appCheckToken = await admin.appCheck().createToken(appId);
        return appCheckToken.token;
    } catch (error) {
        console.error('Error generating App Check token:', error);
        return '';
    }
};

export { generateAppCheckToken };