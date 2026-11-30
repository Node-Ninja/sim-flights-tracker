'use strict';

import { logger } from "../util/logger.ts";

const getOnlineVatsimControllerCallsigns = async () => {
    let response = {
        Code: -1,
        Message: 'Error',
        Controllers: [] as string[],
    };

    try {
        //  fetch online controllers from vatsim api;
        const vatsimResponse = await fetch('https://data.vatsim.net/v3/vatsim-data.json');
        const vatsimData = await vatsimResponse.json();

        if (vatsimData && vatsimData.controllers) {
            const onlineControllers = vatsimData.controllers.filter((controller: any) => controller.facility !== 'OBS' && controller.facility !== 'ATIS' && controller.frequency !== '199.998');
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
        response.Message = `Error fetching controllers data: ${e}`;
    }

    return response;
};

export { getOnlineVatsimControllerCallsigns };