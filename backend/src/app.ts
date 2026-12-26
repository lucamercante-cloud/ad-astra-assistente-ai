import express from 'express';
import morgan from 'morgan';
import bodyParser from 'body-parser';
import apiRouter from './api/routes';
import { errorHandlers } from './errors';
import { NotFoundError } from './errors/not-found.error';
import { isAuthenticated } from './utils/auth/authenticated.middleware';

const app = express();

app.use(morgan('tiny'));

// unica rotta senza token: serve all'app per sapere se il server è attivo
app.get('/health', (req, res) => {
    res.json({ status: 'ok' });
});

// il token si controlla qui, così nessuna risorsa può restare scoperta per errore
app.use('/api', isAuthenticated, bodyParser.json(), apiRouter);

app.use((req, res, next) => next(new NotFoundError()));

app.use(errorHandlers);

export default app;
