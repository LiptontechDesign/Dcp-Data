// Use the existing public intake service. Never expose database credentials to clients.
const service = 'https://dcp-nominations-desk.thisistutornick.chatgpt.site';

export default async function register(req, res) {
  res.setHeader('Cache-Control', 'no-store');
  const reject = code => res.status(code).json({ saved: false });
  if (req.method !== 'POST') return reject(405);
  if (req.headers.origin !== 'https://' + req.headers.host) return reject(403);
  if (req.headers['content-type'] !== 'application/json') return reject(415);
  const body = JSON.stringify(req.body);
  if (!body || body.length > 2048) return reject(400);
  try {
    const response = await fetch(service + '/register', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Origin: service },
      body,
      redirect: 'error',
      signal: AbortSignal.timeout(15000)
    });
    if (response.status === 201 && (await response.json()).saved === true) {
      return res.status(201).json({ saved: true });
    }
    return reject(response.status === 400 ? 400 : 502);
  } catch {
    return reject(502);
  }
}
