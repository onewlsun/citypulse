import { createClient } from 'npm:@supabase/supabase-js@2';

async function hmacSha256(secret: string, value: string) {
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const bytes = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(value));
  return Array.from(new Uint8Array(bytes))
    .map((byte) => byte.toString(16).padStart(2, '0'))
    .join('');
}

Deno.serve(async (request) => {
  const body = await request.json();
  const { payload, signature } = body;
  const secret = Deno.env.get('QR_SIGNING_SECRET');
  if (!payload || !signature || !secret) {
    return Response.json({ valid: false }, { status: 400 });
  }

  const expected = await hmacSha256(secret, payload);
  if (expected !== signature) {
    return Response.json({ valid: false }, { status: 401 });
  }

  const admin = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  );
  const { data, error } = await admin
    .from('tickets')
    .select('id,status,event_id,seat_id')
    .eq('qr_payload', payload)
    .eq('qr_signature', signature)
    .maybeSingle();

  if (error || !data || data.status !== 'active') {
    return Response.json({ valid: false }, { status: 404 });
  }
  return Response.json({ valid: true, ticketId: data.id });
});
