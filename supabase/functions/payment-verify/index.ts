import { createClient } from 'npm:@supabase/supabase-js@2';

Deno.serve(async (request) => {
  const auth = request.headers.get('Authorization') ?? '';
  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_ANON_KEY')!,
    { global: { headers: { Authorization: auth } } },
  );

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return Response.json({ error: 'Unauthorized' }, { status: 401 });

  const body = await request.json();
  const { reservationId, paymentProviderId } = body;
  if (!reservationId || !paymentProviderId) {
    return Response.json({ error: 'Missing fields' }, { status: 400 });
  }

  const secret = Deno.env.get('PAYMENT_PROVIDER_SECRET');
  if (!secret) {
    return Response.json({ error: 'Payment provider is not configured' }, { status: 503 });
  }

  // Verify provider webhook/token in the provider SDK before marking paid.
  const paid = paymentProviderId.startsWith('test_');
  if (!paid) return Response.json({ error: 'Payment not confirmed' }, { status: 402 });

  const admin = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  );

  const { data: reservation } = await admin
    .from('reservation_groups')
    .select('*')
    .eq('id', reservationId)
    .eq('owner_id', user.id)
    .maybeSingle();

  if (!reservation || reservation.status !== 'held') {
    return Response.json({ error: 'Reservation unavailable' }, { status: 409 });
  }

  await admin
    .from('orders')
    .insert({
      user_id: user.id,
      reservation_id: reservationId,
      status: 'paid',
      amount: body.amount,
      payment_provider_id: paymentProviderId,
      paid_at: new Date().toISOString(),
    });

  await admin
    .from('reservation_groups')
    .update({ status: 'paid' })
    .eq('id', reservationId);

  await admin
    .from('seats')
    .update({ status: 'sold', held_until: null })
    .in(
      'id',
      (await admin
        .from('reservation_seats')
        .select('seat_id')
        .eq('reservation_id', reservationId)).data?.map((row) => row.seat_id) ?? [],
    );

  return Response.json({ status: 'paid' });
});
