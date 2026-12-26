import express from 'express';
import morgan from 'morgan';
import cors from 'cors';
import bodyParser from 'body-parser';
import apiRouter from './api/routes';
import { errorHandlers } from './errors';
import { NotFoundError } from './errors/not-found.error';
import { isAuthenticated } from './utils/auth/authenticated.middleware';

const app = express();

app.use(morgan('tiny'));

// serve solo per provare l'app in Chrome sul computer: l'app iPhone non usa CORS
if (process.env.NODE_ENV === 'development') {
    app.use(cors({ origin: /^http:\/\/localhost(:\d+)?$/ }));
}

// unica rotta senza token: serve all'app per sapere se il server è attivo
app.get('/health', (req, res) => {
    res.json({ status: 'ok' });
});

// il token si controlla qui, così nessuna risorsa può restare scoperta per errore
app.use('/api', isAuthenticated, bodyParser.json(), apiRouter);

app.use((req, res, next) => next(new NotFoundError()));

app.use(errorHandlers);

export default app;
