select
start_datetime,
lead(start_datetime) OVER (ORDER BY start_datetime)

from (

select start_datetime from (
select * from gigs
where start_datetime::date = '2026-07-27') as a
union all
select end_datetime from (
select * from gigs
where start_datetime::date = '2026-07-27') as b

where account='019f950b-ce12-f8ba-c864-4c82b9467dff'  and status!='cancelled' 
)
as base

