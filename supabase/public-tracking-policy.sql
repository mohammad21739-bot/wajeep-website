-- Run this in Supabase SQL Editor before publishing the public tracking page.
-- The website calls only this RPC and does not need direct table access.
-- It returns only:
-- status, store name, product name, journey status, created/completed time,
-- product price, delivery fee, total amount,
-- and driver name/phone only after the order is accepted.

drop policy if exists "Public can read orders by tracking uuid" on public.orders;
drop policy if exists "Public can read seller name for tracking" on public.sellers;
drop policy if exists "Public can read assigned driver for tracking" on public.drivers;

revoke select on public.orders from anon;
revoke select on public.sellers from anon;
revoke select on public.drivers from anon;
revoke select (
  tracking_uuid,
  status,
  product_name,
  created_at,
  completed_at,
  seller_id,
  driver_id
) on public.orders from anon;
revoke select (
  seller_id,
  store_name
) on public.sellers from anon;
revoke select (
  driver_id,
  full_name,
  phone_number
) on public.drivers from anon;

grant usage on schema public to anon;

drop function if exists public.public_get_tracking_order(text);

create or replace function public.public_get_tracking_order(p_tracking_uuid text)
returns table (
  tracking_uuid text,
  order_status text,
  store_name text,
  product_name text,
  product_price numeric,
  delivery_fee numeric,
  total_amount numeric,
  journey_status text,
  created_at timestamptz,
  completed_at timestamptz,
  driver_name text,
  driver_phone text
)
language sql
security definer
set search_path = public
as $$
  select
    o.tracking_uuid::text,
    case
      when trim(coalesce(o.status, '')) in ('pending', 'بانتظار عرض') then 'قيد الانتظار'
      when trim(coalesce(o.status, '')) in ('active', 'قيد التوصيل') then 'في الطريق إليك'
      when trim(coalesce(o.status, '')) in ('completed', 'مكتمل') then 'تم التسليم'
      when trim(coalesce(o.status, '')) in ('returned', 'مرتجع') then 'تعذر التسليم وتم إرجاع الطلب'
      else coalesce(nullif(trim(o.status), ''), 'قيد المعالجة')
    end as order_status,
    coalesce(s.store_name, 'متجر وجيب') as store_name,
    coalesce(o.product_name, 'منتج غير محدد') as product_name,
    coalesce(o.product_price, 0) as product_price,
    coalesce(o.delivery_fee, 0) as delivery_fee,
    coalesce(o.product_price, 0) + coalesce(o.delivery_fee, 0) as total_amount,
    case
      when trim(coalesce(o.status, '')) in ('pending', 'بانتظار عرض') then 'بانتظار قبول مندوب للطلب'
      when trim(coalesce(o.status, '')) in ('active', 'قيد التوصيل') then 'المندوب ينفذ رحلة التوصيل'
      when trim(coalesce(o.status, '')) in ('completed', 'مكتمل') then 'اكتملت رحلة التوصيل'
      when trim(coalesce(o.status, '')) in ('returned', 'مرتجع') then 'تم إرجاع الطلب إلى المتجر'
      else 'قيد المعالجة'
    end as journey_status,
    o.created_at,
    o.completed_at,
    case
      when trim(coalesce(o.status, '')) in ('active', 'completed', 'returned', 'قيد التوصيل', 'مكتمل', 'مرتجع')
      then d.full_name
      else null
    end as driver_name,
    case
      when trim(coalesce(o.status, '')) in ('active', 'completed', 'returned', 'قيد التوصيل', 'مكتمل', 'مرتجع')
      then d.phone_number
      else null
    end as driver_phone
  from public.orders o
  left join public.sellers s on s.seller_id = o.seller_id
  left join public.drivers d on d.driver_id = o.driver_id
  where o.tracking_uuid::text = p_tracking_uuid
  limit 1;
$$;

revoke all on function public.public_get_tracking_order(text) from public;
grant execute on function public.public_get_tracking_order(text) to anon;
