'use strict';

import { logger } from "../util/logger.ts";

const getOnlineIvaoControllerCallsigns = async () => {
    let response = {
        Code: -1,
        Message: 'Error',
        Controllers: [] as string[],
    };

    try {
        //  fetch online controllers from ivao api;
        const ivaoResponse = await fetch('https://api.ivao.aero/v2/tracker/whazzup');
        const ivaoData = await ivaoResponse.json();

        if (ivaoData && ivaoData.clients.atcs) {
            const onlineControllers = ivaoData.clients.atcs;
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
            response.Controllers = callsigns.filter((callsign: string | null) => callsign !== null) as string[];
        } else {
            response.Message = 'Failed to fetch controllers data';
        }
    } catch (e) {
        response.Message = `Error fetching controllers data: ${e}`;
    }

    return response;
};

export { getOnlineIvaoControllerCallsigns };