const SOURCE = 'https://raw.githubusercontent.com/abaylaabalam/ios-course-Abay-Akram/project-defence/project_defence/web/catalog.json';

const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, HEAD, OPTIONS',
  'Access-Control-Max-Age': '600',
};

function json(data, status, extra = {}) {
  return Response.json(data, { status, headers: { ...cors, ...extra } });
}

export default {
  async fetch(request) {
    const { pathname } = new URL(request.url);
    if (pathname !== '/products' && pathname !== '/products/') {
      return json({ error: 'Not found. Use GET /products.' }, 404);
    }
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: cors });
    }
    if (request.method !== 'GET' && request.method !== 'HEAD') {
      return json({ error: 'Method not allowed.' }, 405, { Allow: 'GET, HEAD, OPTIONS' });
    }

    let response;
    try {
      const source = await fetch(SOURCE, {
        signal: AbortSignal.timeout(5000),
        headers: { Accept: 'application/json' },
      });
      if (!source.ok) throw new Error('Catalog fetch failed.');
      const catalog = await source.json();
      if (!Array.isArray(catalog.products)) throw new Error('Invalid catalog.');
      response = json({ products: catalog.products }, 200, { 'Cache-Control': 'public, max-age=60' });
    } catch {
      response = json({ error: 'Catalog temporarily unavailable.' }, 503, { 'Cache-Control': 'no-store' });
    }

    return request.method === 'HEAD'
      ? new Response(null, { status: response.status, headers: response.headers })
      : response;
  },
};
