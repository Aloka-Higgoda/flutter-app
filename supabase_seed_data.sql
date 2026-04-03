-- ============================================
-- NovaLingua Seed Data
-- Run this in Supabase SQL Editor after creating the tables
-- ============================================

-- Auto-create profile on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, name, placement_completed)
  VALUES (NEW.id, COALESCE(NEW.raw_user_meta_data->>'name', 'Scholar'), false);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ── Courses ──
INSERT INTO public.courses (id, title, level, description, total_modules, duration) VALUES
('a1', 'German A1', 'A1', 'Complete beginner — build your foundation in German.', 8, '3-Month Fast'),
('a2', 'German A2', 'A2', 'Elementary — expand your knowledge and start forming sentences.', 10, '3-Month Fast'),
('b1', 'German B1', 'B1', 'Intermediate — engage in complex conversations.', 12, '6-Month Standard'),
('b2', 'German B2', 'B2', 'Upper-Intermediate — master nuanced expression.', 14, '6-Month Standard')
ON CONFLICT (id) DO NOTHING;

-- ── Course Modules ──
INSERT INTO public.course_modules (id, course_id, title, description, lesson_count, sort_order, is_locked) VALUES
('a1_m1', 'a1', 'Greetings & Introductions', 'Learn to introduce yourself and greet others in German.', 5, 0, false),
('a1_m2', 'a1', 'Numbers & Dates', 'Master counting and expressing dates.', 5, 1, false),
('a1_m3', 'a1', 'Daily Routines', 'Describe your daily life and habits.', 6, 2, false),
('a2_m1', 'a2', 'Shopping & Ordering', 'Navigate shops, restaurants, and daily transactions.', 5, 0, false),
('a2_m2', 'a2', 'Travel & Directions', 'Ask for and give directions, plan travel.', 6, 1, false),
('a2_m3', 'a2', 'Health & Body', 'Describe symptoms and visit the doctor.', 4, 2, false),
('a2_m4', 'a2', 'Work & Professions', 'Talk about jobs and the workplace.', 5, 3, false),
('a2_m5', 'a2', 'Dative Case Mastery', 'Deep-dive into the dative case with guided exercises.', 6, 4, true),
('b1_m1', 'b1', 'Media & News', 'Understand and discuss news articles and media.', 6, 0, true),
('b1_m2', 'b1', 'Formal Writing', 'Write formal emails, letters, and applications.', 5, 1, true),
('b2_m1', 'b2', 'Academic German', 'Complex texts and academic discourse.', 7, 0, true),
('b2_m2', 'b2', 'Advanced Literature', 'Analyze and discuss German literature and reported speech.', 5, 1, true),
('b2_m3', 'b2', 'Professional Life', 'Navigate business environments, meetings, and negotiations.', 6, 2, true)
ON CONFLICT (id) DO NOTHING;

-- ── Quiz Questions ──
INSERT INTO public.quiz_questions (id, type, prompt, translation, tip, options, correct_answer, xp_reward) VALUES
('q1', 'speaking', 'Guten Morgen, wie geht es Ihnen?', 'Good morning, how are you?', 'Focus on the ''eh'' sound in ''geht''. Keep it short and clear.', NULL, NULL, 15),
('q2', 'speaking', 'Wo ist der nächste Bahnhof?', 'Where is the nearest train station?', 'The ''ch'' in ''nächste'' is a soft palatal sound, like whispering ''h''.', NULL, NULL, 15),
('q3', 'speaking', 'Ich hätte gerne einen Kaffee, bitte.', 'I would like a coffee, please.', 'Practice the umlaut ''ä'' in ''hätte'' — it sounds like ''eh'' in ''bed''.', NULL, NULL, 20),
('q4', 'speaking', 'Ich möchte ein frisches Brot kaufen.', 'I would like to buy a fresh loaf of bread.', 'The ''ch'' sound in ''möchte'' is soft, like a cat hissing.', NULL, NULL, 20),
('q5', 'reading', 'Die Berliner Mauer war ein Symbol der Teilung.', 'The Berlin Wall was a symbol of division.', NULL, '["division", "unity", "freedom", "peace"]', 'division', 10),
('q6', 'reading', 'Das Brandenburger Tor ist das berühmteste Wahrzeichen Berlins.', 'The Brandenburg Gate is the most famous landmark of Berlin.', NULL, '["monument", "landmark", "building", "bridge"]', 'landmark', 10),
('q7', 'writing', 'Write a formal greeting for an email to a professor.', 'Sehr geehrter Herr/Frau Professor...', NULL, NULL, NULL, 25),
('q8', 'listening', 'Listen and identify: Was möchten Sie bestellen?', 'What would you like to order?', NULL, '["I want to order", "What would you like to order?", "The menu please", "Check please"]', 'What would you like to order?', 15),
('q9', 'speaking', 'Entschuldigung, können Sie mir helfen?', 'Excuse me, can you help me?', 'Emphasize the ''sch'' sound in ''Entschuldigung''. It''s like English ''sh''.', NULL, NULL, 20),
('q10', 'speaking', 'Ich lerne Deutsch seit drei Monaten.', 'I have been learning German for three months.', 'Notice ''seit'' uses the present tense in German, unlike English past tense.', NULL, NULL, 15)
ON CONFLICT (id) DO NOTHING;

-- ── Tasks ──
INSERT INTO public.tasks (id, title, type, description, due_date, xp_reward) VALUES
('task_1', 'B1 Writing: Formal Emails', 'writing', 'Compose a formal email requesting information about a language course.', '2026-03-26', 50),
('task_2', 'A2 Vocabulary: Shopping', 'vocabulary', 'Master 30 essential shopping vocabulary words.', '2026-03-25', 30),
('task_3', 'Grammar Quiz: Dative Case', 'grammar', 'Complete 15 questions on dative case usage.', '2026-03-27', 40),
('task_4', 'Speaking: Restaurant Dialogue', 'speaking', 'Practice ordering food at a German restaurant.', '2026-03-28', 35),
('task_5', 'A1 Reading Comprehension', 'reading', 'Read and answer questions about a short German text.', '2026-03-22', 25),
('task_6', 'Listening: Podcast Episode 3', 'listening', 'Listen to the podcast and summarize in German.', '2026-03-20', 30),
('task_7', 'A2 Grammar: Akkusativ', 'grammar', 'Complete exercises on accusative case articles.', '2026-03-18', 35)
ON CONFLICT (id) DO NOTHING;

-- ── Activities ──
INSERT INTO public.activities (id, type, title, title_de, description, total_tasks, xp_reward) VALUES
('act_1', 'reading', 'Reading', 'Lesen', 'Der Berliner Mauer', 5, 50),
('act_2', 'speaking', 'Speaking', 'Sprechen', 'Pronunciation: ''Umlauts''', 4, 60),
('act_3', 'writing', 'Writing', 'Schreiben', 'Formal Email Practice', 3, 40),
('act_4', 'listening', 'Listening', 'Hören', 'Podcast: Berlin Today', 6, 45)
ON CONFLICT (id) DO NOTHING;
