'use strict';

import moment from 'moment';
import {type Request, type Response } from 'express';
import type { HealthResponse } from '../types/health.res.ts';

const healthCheck  = async (req: Request, res: Response<HealthResponse>) => {
    const response: HealthResponse = {
        status: 'OK',
        uptime: process.uptime(),
        timestamp: moment().toISOString()
    };
    
    res.json(response);
};

export default {
  healthCheck
};