-- Recommended Supabase/PostgreSQL schema for Fridge to Table.
-- Review in a staging project before applying to production.

create extension if not exists pgcrypto;

create type ingredient_source as enum ('manual', 'scan', 'recipe');
create type recipe_difficulty as enum ('Easy', 'Medium', 'Hard');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  avatar_url text,
  household_size integer not null default 1 check (household_size > 0),
  dietary_preferences text[] not null default '{}',
  notifications_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.pantry_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  ingredient_name text not null check (length(ingredient_name) between 1 and 120),
  normalized_name text not null check (length(normalized_name) between 1 and 120),
  category text not null default 'Other',
  quantity numeric(12,3) not null check (quantity >= 0),
  unit text not null,
  expires_at date,
  source ingredient_source not null default 'manual',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index pantry_items_user_idx on public.pantry_items(user_id);
create index pantry_items_match_idx on public.pantry_items(user_id, normalized_name);

create table public.recipes (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid references auth.users(id) on delete cascade,
  title text not null,
  summary text not null default '',
  image_url text,
  cook_time_minutes integer not null check (cook_time_minutes > 0),
  calories integer check (calories >= 0),
  difficulty recipe_difficulty not null default 'Easy',
  estimated_cost text,
  servings integer not null default 1 check (servings > 0),
  tutorial_url text,
  generated_by_ai boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.recipe_ingredients (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  ingredient_name text not null,
  normalized_name text not null,
  quantity numeric(12,3) not null check (quantity > 0),
  unit text not null,
  optional boolean not null default false,
  sort_order integer not null default 0
);
create index recipe_ingredients_recipe_idx on public.recipe_ingredients(recipe_id, sort_order);

create table public.recipe_steps (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  step_order integer not null check (step_order > 0),
  title text not null,
  body text not null,
  unique(recipe_id, step_order)
);

create table public.saved_recipes (
  user_id uuid not null references auth.users(id) on delete cascade,
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  is_favorite boolean not null default false,
  saved_at timestamptz not null default now(),
  primary key(user_id, recipe_id)
);

create table public.shopping_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  ingredient_name text not null,
  normalized_name text not null,
  category text not null default 'Other',
  quantity numeric(12,3) not null default 1 check (quantity > 0),
  unit text not null default 'piece',
  is_completed boolean not null default false,
  source_recipe_id uuid references public.recipes(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index shopping_items_user_idx on public.shopping_items(user_id, is_completed);

create table public.cooked_meals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  recipe_id uuid not null references public.recipes(id) on delete cascade,
  servings integer not null check (servings > 0),
  cooked_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.pantry_items enable row level security;
alter table public.recipes enable row level security;
alter table public.recipe_ingredients enable row level security;
alter table public.recipe_steps enable row level security;
alter table public.saved_recipes enable row level security;
alter table public.shopping_items enable row level security;
alter table public.cooked_meals enable row level security;

create policy "own profile" on public.profiles for all
  using (auth.uid() = id) with check (auth.uid() = id);
create policy "own pantry" on public.pantry_items for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "read own or shared recipes" on public.recipes for select
  using (owner_id is null or auth.uid() = owner_id);
create policy "write own recipes" on public.recipes for all
  using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
create policy "read visible recipe ingredients" on public.recipe_ingredients for select
  using (exists (
    select 1 from public.recipes r
    where r.id = recipe_id and (r.owner_id is null or r.owner_id = auth.uid())
  ));
create policy "read visible recipe steps" on public.recipe_steps for select
  using (exists (
    select 1 from public.recipes r
    where r.id = recipe_id and (r.owner_id is null or r.owner_id = auth.uid())
  ));
create policy "own saved recipes" on public.saved_recipes for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own shopping" on public.shopping_items for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own cooked meals" on public.cooked_meals for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Implement recipe ingredient/step writes and transactional pantry deduction
-- in security-definer server functions after validating recipe ownership.
