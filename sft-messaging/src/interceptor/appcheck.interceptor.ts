'use strict';

import { getAppCheck } from 'firebase-admin/app-check';
import { type Request, type Response, type NextFunction } from 'express';

// For local development only, like the API's APP_CHECK_OFF.
const appCheckOff: boolean = process.env.APP_CHECK_OFF === 'true';

const appCheckInterceptor = async (req: Request, res: Response, next: NextFunction) => {
    if (appCheckOff) {
        return next();
    }

    const appCheckToken: string | undefined = req.header('Authorization');

    try {
        if (!appCheckToken || !appCheckToken.startsWith('Bearer ')) {
            return res.status(401).json({ error: 'Access denied' });
        }

        const appCheckClaims = await getAppCheck().verifyToken(appCheckToken.replace('Bearer ', ''));

        return next();
    } catch (e) {
        return res.status(401).json({ error: 'Access denied' });
    } finally {
        // log close;
    }
};

export default appCheckInterceptor;