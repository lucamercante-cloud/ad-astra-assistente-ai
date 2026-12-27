import { ExternalServiceHandler } from "./external-service.error";
import { genericErrorHandler } from "./generic";
import { InvalidImageHandler } from "./invalid-image.error";
import { NotFoundHandler } from "./not-found.error";
import { UnauthorizedHandler } from "./unauthorized.error";
import { UsageLimitHandler } from "./usage-limit.error";
import { UsageUnavailableHandler } from "./usage-unavailable.error";
import { validationHandler } from "./validation.error";

export const errorHandlers = [
    validationHandler,
    InvalidImageHandler,
    UnauthorizedHandler,
    NotFoundHandler,
    UsageLimitHandler,
    UsageUnavailableHandler,
    ExternalServiceHandler,
    genericErrorHandler
];
