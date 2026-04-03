-- ============================================
-- NovaLingua: Tasks & Streaks Migration
-- Run this in Supabase SQL Editor
-- ============================================

-- 1. Create the `tasks` table containing pool of tasks
CREATE TABLE IF NOT EXISTS public.tasks (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  type TEXT NOT NULL,      -- 'grammar', 'reading', 'vocabulary', 'writing'
  description TEXT NOT NULL,
  xp_reward INT DEFAULT 20
);

-- Note: Since we want these available broadly, read access is usually public (or authenticated)
ALTER TABLE public.tasks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Read tasks" ON public.tasks FOR SELECT
  USING (auth.role() = 'authenticated');

-- 2. Create the `user_tasks` table to track completed tasks
CREATE TABLE IF NOT EXISTS public.user_tasks (
  user_id UUID REFERENCES auth.users(id),
  task_id TEXT REFERENCES public.tasks(id),
  is_completed BOOLEAN DEFAULT false,
  completed_at TIMESTAMPTZ,
  PRIMARY KEY (user_id, task_id)
);

ALTER TABLE public.user_tasks ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Manage own tasks progress" ON public.user_tasks FOR ALL
  USING (auth.uid() = user_id);

-- 3. Add Streak Tracking to profiles
-- Assuming public.profiles exists (which it should from previous iterations)
ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS streak_days INT DEFAULT 0;

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS last_task_date DATE; -- Use a DATE to easily track if task was done 'today'


-- ============================================
-- Seed Data: Pool of Text-Based Tasks
-- ============================================
INSERT INTO public.tasks (id, title, type, description, xp_reward) VALUES 
('t_read_1', 'A1 Reading Comprehension', 'reading', 'Read and translate "Das Cafe".', 30),
('t_read_2', 'Menu Reading', 'reading', 'Identify 5 food items from a typical German menu.', 20),
('t_read_3', 'News Skimming', 'reading', 'Skim a short A2-level news article.', 35),
('t_vocab_1', 'Essential Shopping', 'vocabulary', 'Master 10 words related to the supermarket.', 20),
('t_vocab_2', 'Colors & Clothing', 'vocabulary', 'Learn 15 clothing and color combinations.', 25),
('t_vocab_3', 'Verbs of Motion', 'vocabulary', 'Memorize 5 motion verbs (gehen, laufen, etc.).', 15),
('t_gram_1', 'Nominative vs Accusative', 'grammar', 'Complete exactly 10 exercises distinguishing the two cases.', 40),
('t_gram_2', 'Dative Prepositions', 'grammar', 'Practice aus, bei, mit, nach, seit, von, zu.', 30),
('t_gram_3', 'Modal Verbs usage', 'grammar', 'Fill in the blanks with können, müssen, dürfen.', 35),
('t_write_1', 'Formal Email Intro', 'writing', 'Write 2 formal greetings and sign-offs.', 25),
('t_write_2', 'Short Biography', 'writing', 'Write 3 sentences about your hobbies.', 30),
('t_write_3', 'Describing a Picture', 'writing', 'Describe a living room scene using prepositions.', 40)
ON CONFLICT (id) DO NOTHING;
