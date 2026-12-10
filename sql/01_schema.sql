begin;
-- drop tables
drop table if exists booking_addons;
drop table if exists bookings;
drop table if exists members;
drop table if exists spaces;

-- drop types
drop type if exists space_kind;
drop type if exists booking_status;

-- create types
create type space_kind as enum ('desk','meeting_room','private_office');
create type booking_status as enum ('awaiting_confirmation','booked','cancelled','completed');

-- create tables 
-- members table
create table if not exists members (
member_id uuid primary key default gen_random_uuid(),
full_name text not null,
email text not null unique,
joined_at timestamptz not null default now(),
preferences jsonb not null default '{}'::jsonb,
is_active boolean not null default true,
created_by text not null,
created_at timestamptz not null default now(),
last_updated_by text not null,
last_updated_at timestamptz not null
);

-- spaces
create table if not exists spaces (
space_id uuid primary key default gen_random_uuid(),
space_name text not null unique,
space_type space_kind not null,
capacity integer not null check(capacity > 0),
hourly_rate numeric(10,2) not null check (hourly_rate >= 0),
amenities jsonb not null default '{}'::jsonb,
is_active boolean not null default true,
created_by text not null,
created_at timestamptz not null default now(),
last_updated_by text not null,
last_updated_at timestamptz not null
);

-- bookings
create table if not exists bookings(
booking_id uuid primary key default gen_random_uuid(),
member_id uuid not null constraint fk_bookings_member references members(member_id),
space_id uuid not null constraint fk_bookings_space references spaces(space_id),
during tstzrange NOT NULL CHECK (NOT isempty(during)),
status booking_status not null default 'awaiting_confirmation',
is_active boolean not null default true,
created_by text not null,
created_at timestamptz not null default now(),
last_updated_by text not null,
last_updated_at timestamptz not null
);

-- booking addons
create table if not exists booking_addons(
addon_id bigint generated always as identity primary key,
booking_id uuid not null constraint fk_bookings_addon references bookings(booking_id) on delete cascade,
addon_name text not null,
quantity integer not null check (quantity > 0),
unit_price numeric(10,2) not null check (unit_price >= 0),
is_active boolean not null default true,
created_by text not null,
created_at timestamptz not null default now(),
last_updated_by text not null,
last_updated_at timestamptz not null
);
commit;

