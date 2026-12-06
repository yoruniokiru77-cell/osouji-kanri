-- 収支に影響するテーブルをSupabase Realtimeの監視対象にします。
-- 取得側アプリはこれらの変更通知を受けたら
-- finance_monthly_summary を再取得してください。

do $$
declare
  target_table text;
begin
  foreach target_table in array array[
    'reservations',
    'work_reports',
    'expenses',
    'expense_reservations',
    'reservation_workers',
    'workers'
  ]
  loop
    if not exists (
      select 1
      from pg_publication_tables
      where pubname = 'supabase_realtime'
        and schemaname = 'public'
        and tablename = target_table
    ) then
      execute format(
        'alter publication supabase_realtime add table public.%I',
        target_table
      );
    end if;
  end loop;
end
$$;
