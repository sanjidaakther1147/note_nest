-- StudyStack – Student Notes Manager Backend Schema

-- 1. Create the notes table
create table public.notes (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    subject text not null,
    title text not null,
    content text,
    is_favorite boolean not null default false,
    created_at timestamp with time zone not null default now(),
    updated_at timestamp with time zone not null default now()
);

-- 2. Enable Row Level Security (RLS)
alter table public.notes enable row level security;

-- 3. Create RLS Policies

-- Select: Users can only see their own notes
create policy "Users can view their own notes"
on public.notes for select
using ( auth.uid() = user_id );

-- Insert: Users can only insert notes for themselves
create policy "Users can create their own notes"
on public.notes for insert
with check ( auth.uid() = user_id );

-- Update: Users can only update their own notes
create policy "Users can update their own notes"
on public.notes for update
using ( auth.uid() = user_id );

-- Delete: Users can only delete their own notes
create policy "Users can delete their own notes"
on public.notes for delete
using ( auth.uid() = user_id );

-- 4. Create an 'updated_at' trigger function
create or replace function public.handle_updated_at()
returns trigger as $$
begin
    new.updated_at = now();
    return new;
end;
$$ language plpgsql;

-- 5. Attach the trigger to the notes table
create trigger on_notes_updated
    before update on public.notes
    for each row
    execute function public.handle_updated_at();

-- Note: Ensure "Email Verification" is enabled in Supabase Auth settings to 
-- require users to confirm their email before logging in.
