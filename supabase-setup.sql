-- ============================================================
-- 청정인삼 원료 입출고 관리 - Supabase 초기 설정 SQL
-- Supabase 대시보드 > SQL Editor 에 전체 붙여넣고 실행
-- ============================================================

-- 1. 설정 테이블 (원물종류, 태그, 창고, 앱설정)
create table if not exists ginseng_config (
  id int primary key default 1,
  types text[] default array['직삼','곡삼','미삼','세삼','피삼'],
  tags text[] default array['제조용','판매'],
  warehouses jsonb default '[{"id":"1","name":"1창고"},{"id":"2","name":"2창고"},{"id":"3","name":"3창고"}]',
  sets jsonb default '{"dec":false,"warnDays":30}'
);
insert into ginseng_config(id) values(1) on conflict(id) do nothing;

-- 2. 재고 LOT 테이블
create table if not exists ginseng_lots (
  id text primary key,
  type text, date text, wh text,
  total_wt float8, net_wt float8,
  chai float8, rem float8, rem_kg float8,
  ppu float8, total_amt float8,
  from_transfer bool default false,
  orig_lot_id text,
  created_at timestamptz default now()
);

-- 3. 입출고 이력 테이블
create table if not exists ginseng_history (
  id text primary key,
  act text, type text, date text, wh text,
  from_wh text, to_wh text,
  qty float8, kg float8, chai float8,
  total_wt float8, ppu float8, total_amt float8,
  tag text, memo text, lot_id text,
  details jsonb,
  created_at timestamptz default now()
);

-- 4. Row Level Security (anon key로 전 직원 접근 허용)
alter table ginseng_config enable row level security;
alter table ginseng_lots enable row level security;
alter table ginseng_history enable row level security;

drop policy if exists "allow all" on ginseng_config;
drop policy if exists "allow all" on ginseng_lots;
drop policy if exists "allow all" on ginseng_history;

create policy "allow all" on ginseng_config for all to anon using (true) with check (true);
create policy "allow all" on ginseng_lots for all to anon using (true) with check (true);
create policy "allow all" on ginseng_history for all to anon using (true) with check (true);

-- 5. 실시간 동기화 활성화
alter publication supabase_realtime add table ginseng_lots;
alter publication supabase_realtime add table ginseng_history;
alter publication supabase_realtime add table ginseng_config;

-- 6. 재고 유형(수삼/원료) 컬럼 추가 (기존 DB 업그레이드용)
-- ※ 이미 운영 중인 경우 아래 2줄만 선택해서 실행하세요
ALTER TABLE ginseng_lots ADD COLUMN IF NOT EXISTS cat text DEFAULT 'fresh';
ALTER TABLE ginseng_history ADD COLUMN IF NOT EXISTS cat text DEFAULT 'fresh';

-- 7. 박스 수 컬럼 추가
ALTER TABLE ginseng_lots ADD COLUMN IF NOT EXISTS boxes float8 DEFAULT 0;

-- 8. 원료 종류 별도 관리 컬럼 추가
ALTER TABLE ginseng_config ADD COLUMN IF NOT EXISTS raw_types text[] DEFAULT '{}';
