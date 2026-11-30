'use strict';

import { type Request, type Response } from 'express';
import * as messaging from '../service/messaging.service.ts';
import { logger } from '../util/logger.ts';

const createNotificationSubscription = async (_req: Request, _res: Response) => {

  let response = {
    Code: -1,
    Message: 'Error',
  };

  const tokenId: string = _req.body.tokenId;
  const callsign = _req.body.subscriptionData?.callsign;
  const isActive = _req.body.subscriptionData?.isActive;
  const callSignText = _req.body.subscriptionData?.callSignText;
  const simNetwork = _req.body.subscriptionData?.simNetwork;

  if (!tokenId || !callsign || typeof isActive !== 'boolean' || !simNetwork) {
    const response = {
      Code: -1,
      Message: 'Invalid request body. Required fields: tokenId (string), subscriptionData (object with callsign (string), isActive (boolean), callSignText (string, optional), and simNetwork (string)).',
    };

    return _res.status(400).json(response);
  }

  const subscriptionData = {
    callsign: callsign,
    isActive: isActive,
    callsignText: callSignText || callsign, // Use callsign as default if callSignText is not provided
    simNetwork: simNetwork,
  };

  try {
    const subResponse = await messaging.createNotificationSubscription(_req.body.tokenId, subscriptionData);

    if (subResponse.Code === 0) {
      response = {
        Code: 0,
        Message: 'Notification subscription created successfully',
      }

      _res.status(201).json(response);
    } else {
      logger.error(JSON.stringify(subResponse));
      throw 'Failed to create notification subscription';
    }
  } catch (e) {
    response = {
      Code: -1,
      Message: 'An error occurred while creating the notification subscription',
    };

    return _res.status(500).json(response);
  }
};

const muteNotificatonSubscription = async (_req: Request, _res: Response) => {
  let response = {
    Code: -1,
    Message: 'Error',
  };

  const tokenId: string = _req.body.tokenId;
  const callsign = _req.body.subscriptionData?.callsign;
  const isActive = _req.body.subscriptionData?.isActive;
  const simNetwork = _req.body.subscriptionData?.simNetwork;

  if (!tokenId || !callsign || typeof isActive !== 'boolean' || !simNetwork) {
    const response = {
      Code: -1,
      Message: 'Invalid request body. Required fields: tokenId (string), subscriptionData (object with callsign (string), isActive (boolean), and simNetwork (string)).',
    };

    return _res.status(400).json(response);
  }

  try {
    const subResponse = await messaging.muteNotificatonSubscription(_req.body.tokenId, _req.body.subscriptionData?.callsign, _req.body.subscriptionData?.isActive, _req.body.subscriptionData?.simNetwork);

    if (subResponse.Code === 0) {
      response = {
        Code: 0,
        Message: 'Notification subscription updated successfully',
      }

      _res.status(200).json(response);
    } else {
      logger.error(JSON.stringify(subResponse));
      throw 'Failed to update notification subscription';
    }
  } catch (e) {
    response = {
      Code: -1,
      Message: 'An error occurred while updating the notification subscription',
    };

    return _res.status(500).json(response);
  }
};

const removeNotificationSubscription = async (_req: Request, _res: Response) => {
  let response = {
    Code: -1,
    Message: 'Error',
  };

  const tokenId: string = _req.body.tokenId;
  const callsign = _req.body.subscriptionData?.callsign;
  const simNetwork = _req.body.subscriptionData?.simNetwork;

  if (!tokenId || !callsign || !simNetwork) {
    const response = {
      Code: -1,
      Message: 'Invalid request body. Required fields: tokenId (string), subscriptionData (object with callsign (string) and simNetwork (string)).',
    };

    return _res.status(400).json(response);
  }

  try {
    const subResponse = await messaging.removeNotificationSubscription(tokenId, callsign, simNetwork);

    if (subResponse.Code === 0) {
      response = {
        Code: 0,
        Message: 'Notification subscription removed successfully',
      }

      _res.status(200).json(response);
    } else {
      logger.error(JSON.stringify(subResponse));
      throw 'Failed to remove notification subscription';
    }
  } catch (e) {
    response = {
      Code: -1,
      Message: 'An error occurred while removing the notification subscription',
    };

    return _res.status(500).json(response);
  }
};

const fetchAllSubscriptions = async (_req: Request, _res: Response) => {
  let response = {
    Code: -1,
    Message: 'Error',
    Subscriptions: [] as any[],
  };

  const tokenId: string = _req.body.tokenId;
  const simNetwork: string = _req.body.subscriptionData?.simNetwork;

  if (!tokenId) {
    const response = {
      Code: -1,
      Message: 'Invalid request body. Required field: tokenId (string).',
      Subscriptions: [],
    };

    return _res.status(400).json(response);
  }

  try {
    const subResponse = await messaging.fetchAllSubscriptions(tokenId, simNetwork);

    if (subResponse.Code === 0) {
      response = {
        Code: 0,
        Message: 'OK',
        Subscriptions: subResponse.Subscriptions,
      }

      _res.status(200).json(response);
    } else {
      logger.error(JSON.stringify(subResponse));
      throw 'Failed to fetch subscriptions';
    }
  } catch (e) {
    response = {
      Code: -1,
      Message: 'An error occurred while fetching subscriptions',
      Subscriptions: [],
    };

    return _res.status(500).json(response);
  }
}

export {
  createNotificationSubscription,
  muteNotificatonSubscription,
  removeNotificationSubscription,
  fetchAllSubscriptions,
};