'use strict';

import { ulid } from "zod/v4";
import DeviceTokenModel from "./device.token.model.ts";
import { logger } from "../../util/logger.ts";

export class DeviceTokenDB {

    model: typeof DeviceTokenModel;

    constructor() {
        this.model = DeviceTokenModel;
    }

    async getTokenDetails(tokenId: string) {
        const response: { Code: number; Message: string; Details: any } = {
            Code: -1,
            Message: 'Error',
            Details: null,
        };

        try {
            const tokenDetails = await this.model.findOne({ tokenId: tokenId }, null, { lean: true });
            
            if (tokenDetails) {
                response.Code = 0;
                response.Message = 'OK';
                response.Details = tokenDetails;
            } else {
                response.Message = 'No token details found for the provided token id';
            }
        } catch (e) {
            logger.error(`Failed to fetch token details for tokenId ${tokenId}: ${e}`);
            response.Message = 'Could not fetch token details';
        }

        return response;
    }
}