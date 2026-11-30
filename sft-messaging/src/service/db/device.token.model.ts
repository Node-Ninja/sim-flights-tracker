'use strict';

import mongoose from "mongoose";

const deviceTokenSchema = new mongoose.Schema({
    _id: { type: mongoose.Schema.Types.String, required: true },
    tokenId: { type: String, required: true },
    token: { type: String, required: true },
    platform: { type: String, required: true },
    device: { type: String, required: true },
    createdAt: { type: Date, default: Date.now },
    updatedAt: { type: Date, default: Date.now }
});

const DeviceTokenModel = mongoose.model('firebase_device_tokens', deviceTokenSchema);

export default DeviceTokenModel;
export { deviceTokenSchema as DeviceTokenSchema };