'use strict';
import moment from "moment";
import mongoose from "mongoose";

const subscriptionSchema = new mongoose.Schema({
    _id: { type: mongoose.Schema.Types.String, required: true },
    tokenId: { type: mongoose.Schema.Types.String, required: true },
    callSign: { type: mongoose.Schema.Types.String, required: true },
    callSignText: { type: mongoose.Schema.Types.String, required: true },
    isActive: { type: mongoose.Schema.Types.Boolean, required: true },
    topic: { type: mongoose.Schema.Types.String, required: true },
    simNetwork: { type: mongoose.Schema.Types.String, required: true },
    createdAt: { type: Date, default: moment().toDate() },
    updatedAt: { type: Date, default: moment().toDate() },
});

const SubscriptionModel = mongoose.model('notification_subscriptions', subscriptionSchema);

export default SubscriptionModel;