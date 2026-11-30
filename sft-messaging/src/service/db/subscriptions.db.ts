import { type SubscriptionData } from "../../types/subscription.data.ts";
import SubscriptionModel from "./subscriptions.model.ts";
import { ulid } from "ulid";

export class SubscriptionsDB {
    model:typeof SubscriptionModel;

    constructor() {
        this.model = SubscriptionModel;
    }

    async createSubscription(tokenId: string, subscriptionData: SubscriptionData) {
        const response = {
            Code: -1,
            Message: 'Error',
            Created: false,
        }

        try {
            const created = await this.model.create({
                _id: ulid().toString(),
                tokenId: tokenId,
                callSign: subscriptionData.callsign,
                callSignText: subscriptionData.callsignText,
                isActive: subscriptionData.isActive,
                topic: `${subscriptionData.callsign}_topic`,
                simNetwork: subscriptionData.simNetwork,
            });

            if (created) {
                response.Code = 0;
                response.Message = 'OK';
                response.Created = true;
            } else {
                response.Message = 'Failed to create subscription';
            }
        } catch (e) {
            response.Message = 'Failed to create subscription';
        }

        return response;
    }

    async getAllSubscriptions(tokenId: string, simNetwork: string) {
        const response = {
            Code: -1,
            Message: 'Error',
            Subscriptions: [] as any[],
        };

        try {
            const subscriptions = await this.model.find({ tokenId: tokenId, simNetwork: simNetwork }, null, { lean: true });

            if (subscriptions) {

                const formattedSubscriptions = subscriptions.map((sub) => ({
                    callsign: sub.callSign,
                    isActive: sub.isActive,
                    topic: sub.topic,
                    callSignText: sub.callSignText,
                    simNetwork: sub.simNetwork,
                }));

                response.Code = 0;
                response.Message = 'OK';
                response.Subscriptions = formattedSubscriptions;
            } else {
                response.Message = 'No subscriptions found';
            }
        } catch (e) {
            response.Message = 'Failed to fetch subscriptions';
        }

        return response;
    }

    async updateSubscription(tokenId: string, callsign: string, isActive: boolean, simNetwork: string) {
        const response = {
            Code: -1,
            Message: 'Error',
            Updated: false,
        };

        try {
            const updated = await this.model.updateOne({ tokenId: tokenId, callSign: callsign, simNetwork: simNetwork }, { isActive: isActive });

            response.Code = 0;
            response.Message = 'OK';
            response.Updated = true;
        } catch (e) {
            response.Message = 'Failed to update subscription';
        }

        return response;
    }

    async removeSubscription(tokenId: string, callsign: string, simNetwork: string) {
        const response = {
            Code: -1,
            Message: 'Error',
            Removed: false,
        };

        try {
            const deleted = await this.model.deleteOne({ tokenId: tokenId, callSign: callsign, simNetwork: simNetwork });

            if (deleted.deletedCount && deleted.deletedCount > 0) {
                response.Code = 0;
                response.Message = 'OK';
                response.Removed = true;
            } else {
                response.Message = 'No matching subscription found to remove';
            }
        } catch (e) {
            response.Message = 'Failed to remove subscription';
        }

        return response;
    }   

    async getAllSubscriptionsWithNetwork(simNetwork: string) {
        const response = {
            Code: -1,
            Message: 'Error',
            Subscriptions: [] as any[],
        };

        try {
            const subscriptions = await this.model.find({ simNetwork: simNetwork }, null, { lean: true });

            if (subscriptions) {

                const formattedSubscriptions = subscriptions.map((sub) => ({
                    callsign: sub.callSign,
                    isActive: sub.isActive,
                    topic: sub.topic,
                    callSignText: sub.callSignText,
                    simNetwork: sub.simNetwork,
                }));

                response.Code = 0;
                response.Message = 'OK';
                response.Subscriptions = formattedSubscriptions;
            } else {
                response.Message = 'No subscriptions found';
            }
        } catch (e) {
            response.Message = 'Failed to fetch subscriptions';
        }

        return response;
    }   
}