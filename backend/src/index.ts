import 'reflect-metadata';
import { createServer } from 'http';
import app from './app';
import mongoose from 'mongoose';
import { attachTranscriptionGateway } from './api/transcription/transcription.gateway';

const port = Number(process.env.PORT) || 3000;
const mongoUri = process.env.MONGODB_URI;

if (!mongoUri) {
    console.error('MONGODB_URI is not set');
    process.exit(1);
}

if (!process.env.APP_TOKEN) {
    console.warn('APP_TOKEN is not set: every request to /api will be rejected');
}

mongoose.set('debug', process.env.NODE_ENV === 'development');
// senza database le richieste devono fallire subito, non restare in attesa
mongoose.set('bufferCommands', false);
mongoose.connect(mongoUri, { serverSelectionTimeoutMS: 5000 })
    .then(_ => {
        const server = createServer(app);
        attachTranscriptionGateway(server);
        server.listen(port, () => {
            console.log(`Server listening on port ${port}`);
        });
    })
    .catch(err => {
        console.error(err);
        process.exit(1);
    })
