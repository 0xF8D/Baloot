-- بلوت — البث المباشر للنشرة
-- شغّله مرة وحدة في Supabase (نفس مشروع خطوتك عادي).
-- التطبيق يدفع الصكّة بـ baloot_push (محميّة بسرّ)، والموقع يقرأها بـ baloot_get (بالكود فقط).

create extension if not exists pgcrypto;

create table if not exists public.baloot_live (
  code        text primary key,
  secret_hash text not null,
  state       jsonb not null,
  updated_at  timestamptz not null default now()
);

alter table public.baloot_live enable row level security;
-- بدون policies: ما فيه وصول مباشر للجدول. كل شي عبر الدوال (security definer) تحت.

-- دفع/تحديث حالة الصكّة. أول دفعة تثبّت السرّ، واللي بعده لازم يطابقه.
create or replace function public.baloot_push(p_code text, p_secret text, p_state jsonb)
returns void language plpgsql security definer set search_path = public, extensions as $$
declare h text;
begin
  p_code := upper(btrim(coalesce(p_code, '')));
  if p_code = '' or length(p_code) > 12 then raise exception 'bad_code'; end if;
  if coalesce(p_secret, '') = '' then raise exception 'no_secret'; end if;

  select secret_hash into h from baloot_live where code = p_code;
  if h is null then
    insert into baloot_live(code, secret_hash, state, updated_at)
    values (p_code, crypt(p_secret, gen_salt('bf')), p_state, now());
  else
    if h <> crypt(p_secret, h) then raise exception 'denied'; end if;
    update baloot_live set state = p_state, updated_at = now() where code = p_code;
  end if;

  -- تنظيف الصكّات القديمة (أكثر من يومين بدون تحديث)
  delete from baloot_live where updated_at < now() - interval '2 days';
end $$;

-- قراءة النشرة بالكود (عام — للموقع)
create or replace function public.baloot_get(p_code text)
returns jsonb language plpgsql security definer set search_path = public, extensions as $$
declare r baloot_live;
begin
  select * into r from baloot_live where code = upper(btrim(coalesce(p_code, '')));
  if not found then return null; end if;
  return jsonb_build_object('state', r.state, 'updated_at', r.updated_at);
end $$;

revoke all on function public.baloot_push(text, text, jsonb) from public;
revoke all on function public.baloot_get(text) from public;
grant execute on function public.baloot_push(text, text, jsonb) to anon, authenticated;
grant execute on function public.baloot_get(text) to anon, authenticated;
