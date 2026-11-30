import winston from 'winston';

// 1. Define custom colors for local development
const colors = {
  error: 'red',
  warn: 'yellow',
  info: 'blue',
  http: 'magenta',
  debug: 'white',
};
winston.addColors(colors);

// 2. Format: Pretty & Colorized (For your local terminal)
const devFormat = winston.format.combine(
  winston.format.timestamp({ format: 'HH:mm:ss' }),
  winston.format.colorize({ all: true }),
  winston.format.printf((info) => `[${info.timestamp}] ${info.level}: ${info.message}`)
);

// 3. Format: Structured JSON (For Docker/Production)
const prodFormat = winston.format.combine(
  winston.format.timestamp(),
  winston.format.json() // Containers love JSON!
);

export const logger = winston.createLogger({
  // Only log 'debug' if we are not in production
  level: process.env.NODE_ENV === 'production' ? 'error' : 'debug',
  transports: [
    new winston.transports.Console({
      // Switch format based on environment
      format: process.env.NODE_ENV === 'production' ? prodFormat : devFormat,
    }),
  ],
});