const service = 'https://dcp-nominations-desk.thisistutornick.chatgpt.site';

export default async function directory(req, res) {
  res.setHeader('Cache-Control', 'private, no-store');
  if (req.method !== 'POST' || req.headers.origin !== 'https://' + req.headers.host ||
      req.headers['content-type'] !== 'application/json') return res.status(403).json({});
  const body = JSON.stringify(req.body);
  if (!body || body.length > 2048) return res.status(400).json({});
  const device = (req.headers.cookie || '').match(/(?:^|; *)(__Host-dcp=[a-f0-9]{64})(?:;|$)/)?.[1];
  try {
    const response = await fetch(service + '/directory', {
      method: 'POST', redirect: 'error', signal: AbortSignal.timeout(15000),
      headers: { 'Content-Type': 'application/json', Origin: service, ...(device ? {Cookie: device} : {}) },
      body
    });
    const result = await response.json();
    const cookie = response.headers.getSetCookie().find(value => value.startsWith('__Host-dcp='));
    if (cookie) res.setHeader('Set-Cookie', cookie);
    res.status(response.status).json(result);
  } catch {
    res.status(502).json({});
  }
}
