import { mkdir, writeFile } from 'node:fs/promises';
import worker from '../worker/index.js';

const response = await worker.fetch(new Request('https://localhost/'), {});
if (!response.ok) throw new Error('Registration page build failed');
const page = await response.text();
if (!page.includes('Mukami MCA Seat Data for Nomination')) throw new Error('Incomplete registration form');
await mkdir('public', { recursive: true });
await writeFile('public/index.html', page);
