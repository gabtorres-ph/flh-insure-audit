SELECT
gigs.account,
vin,
status,
gigs.type,
start_datetime,
end_datetime,
all_datetimes_request_at,
all_datetimes_accept_at,
all_datetimes_pickup_at,
all_datetimes_dropoff_at,
all_datetimes_cancel_at,
all_datetimes_shift_start,
all_datetimes_shift_end

FROM public.gigs

join public.accounts on
accounts.id=gigs.account

join public.vehicles on
vehicles.account=gigs.account