-- ============================================================
-- NovaLingua: FULL Tasks Reset + Content Migration
-- ⚠️  Run this ENTIRE script in the Supabase SQL Editor.
-- It will DELETE existing task/user_task records and re-seed
-- them with correct IDs and interactive JSON content.
-- ============================================================

-- 0. Safety: Drop old user_tasks rows so foreign key doesn't block
DELETE FROM public.user_tasks;

-- 1. Drop old tasks so we can re-insert with clean IDs
DELETE FROM public.tasks;

-- 2. Ensure `content` column exists
ALTER TABLE public.tasks
  ADD COLUMN IF NOT EXISTS content JSONB NOT NULL DEFAULT '{}'::jsonb;

-- 3. Re-seed tasks WITH content in a single INSERT
INSERT INTO public.tasks (id, title, type, description, xp_reward, content) VALUES

-- ──────── READING ────────
('t_read_1',
 'A1 Reading: Das Café',
 'reading',
 'Read a short German café description and answer questions.',
 30,
 '{
   "questions": [
     {"prompt": "Read: \"Das Café ist klein, aber sehr schön. Der Kaffee kostet drei Euro.\"\n\nHow much does the coffee cost?",
      "options": ["Zwei Euro", "Drei Euro", "Vier Euro", "Fünf Euro"],
      "answer": "Drei Euro"},
     {"prompt": "Read: \"Ich trinke Tee und Maria isst Kuchen.\"\n\nWhat does Maria do?",
      "options": ["She drinks tea.", "She drinks coffee.", "She eats cake.", "She bakes a cake."],
      "answer": "She eats cake."}
   ]
 }'::jsonb
),

('t_read_2',
 'Menu Reading',
 'reading',
 'Identify food and beverage items from a German menu.',
 20,
 '{
   "questions": [
     {"prompt": "On a German menu, what are \"Pommes frites\"?",
      "options": ["French Fries", "Fried Apples", "Potato Salad", "Fried Fish"],
      "answer": "French Fries"},
     {"prompt": "Which of these is a beverage?",
      "options": ["Hähnchen", "Apfelsaft", "Kartoffeln", "Käse"],
      "answer": "Apfelsaft"}
   ]
 }'::jsonb
),

('t_read_3',
 'News Skimming',
 'reading',
 'Read a short A2-level German news headline and answer.',
 35,
 '{
   "questions": [
     {"prompt": "Headline: \"Zugstreik in Berlin: Keine S-Bahnen heute.\"\n\nWhat is happening?",
      "options": ["Buses are late.", "Trains are striking.", "New train station opens.", "Free tickets today."],
      "answer": "Trains are striking."}
   ]
 }'::jsonb
),

-- ──────── VOCABULARY ────────
('t_vocab_1',
 'Supermarket Words',
 'vocabulary',
 'Master essential vocabulary for shopping at the supermarket.',
 20,
 '{
   "words": [
     {"de": "der Supermarkt", "en": "the supermarket", "hint": "ZOO-per-markt", "example": "Ich gehe in den Supermarkt."},
     {"de": "das Brot",       "en": "the bread",       "hint": "BROHT",          "example": "Ich kaufe Brot."},
     {"de": "die Milch",      "en": "the milk",        "hint": "MILKH",          "example": "Wo ist die Milch?"},
     {"de": "kaufen",         "en": "to buy",          "hint": "KOW-fen",        "example": "Was möchtest du kaufen?"},
     {"de": "teuer",          "en": "expensive",       "hint": "TOY-er",         "example": "Das ist zu teuer!"}
   ]
 }'::jsonb
),

('t_vocab_2',
 'Colours & Clothing',
 'vocabulary',
 'Learn colour adjectives and common clothing items.',
 25,
 '{
   "words": [
     {"de": "das Hemd",  "en": "the shirt",   "hint": "HEMT",    "example": "Das Hemd ist blau."},
     {"de": "die Hose",  "en": "the pants",   "hint": "HO-zuh",  "example": "Die Hose ist neu."},
     {"de": "rot",       "en": "red",         "hint": "ROHT",    "example": "Er trägt einen roten Pullover."},
     {"de": "schwarz",   "en": "black",       "hint": "SHVARTS", "example": "Die Schuhe sind schwarz."},
     {"de": "die Jacke", "en": "the jacket",  "hint": "YAK-uh",  "example": "Ich brauche eine warme Jacke."}
   ]
 }'::jsonb
),

('t_vocab_3',
 'Verbs of Motion',
 'vocabulary',
 'Memorise 5 key motion verbs used in everyday German.',
 15,
 '{
   "words": [
     {"de": "gehen",   "en": "to go / walk",  "hint": "GAY-en",   "example": "Wir gehen in den Park."},
     {"de": "laufen",  "en": "to run",         "hint": "LOW-fen",  "example": "Er läuft sehr schnell."},
     {"de": "fahren",  "en": "to drive",       "hint": "FAH-ren",  "example": "Ich fahre mit dem Auto."},
     {"de": "fliegen", "en": "to fly",         "hint": "FLEE-gen", "example": "Sie fliegen nach Berlin."},
     {"de": "schwimmen","en": "to swim",       "hint": "SHVIM-en", "example": "Wir schwimmen im See."}
   ]
 }'::jsonb
),

-- ──────── GRAMMAR ────────
('t_gram_1',
 'Nominative vs Accusative',
 'grammar',
 'Complete exercises distinguishing the Nominative and Accusative cases.',
 40,
 '{
   "rule": "Nominative vs. Accusative",
   "explanation": "The subject of a sentence is in the Nominative case (der/die/das). The direct object is in the Accusative case (den/die/das). For masculine nouns, \"der\" changes to \"den\" in the Accusative.",
   "examples": [
     {"de": "Der Hund bellt. (Subject → Nominative)", "en": "The dog barks."},
     {"de": "Ich sehe den Hund. (Object → Accusative)", "en": "I see the dog."}
   ],
   "exercises": [
     {"prompt": "Ich habe ___ Stift. (der Stift)",      "options": ["der", "den", "dem", "das"], "answer": "den"},
     {"prompt": "___ Mann trinkt Kaffee. (der Mann)",   "options": ["Der", "Den", "Dem", "Das"], "answer": "Der"},
     {"prompt": "Sie kauft ___ Apfel. (der Apfel)",     "options": ["der", "den", "dem", "das"], "answer": "den"}
   ]
 }'::jsonb
),

('t_gram_2',
 'Dative Prepositions',
 'grammar',
 'Practice prepositions that always require the Dative case.',
 30,
 '{
   "rule": "Dative Prepositions",
   "explanation": "These prepositions ALWAYS take the Dative case: aus, bei, mit, nach, seit, von, zu, gegenüber. Remember: with Dative, \"der\" → \"dem\", \"die\" → \"der\", \"das\" → \"dem\".",
   "examples": [
     {"de": "Ich fahre mit dem Zug.",   "en": "I travel by train."},
     {"de": "Er kommt aus der Türkei.", "en": "He comes from Turkey."}
   ],
   "exercises": [
     {"prompt": "Er kommt ___ der Türkei.",        "options": ["aus", "von", "mit", "bei"],    "answer": "aus"},
     {"prompt": "Ich spreche mit ___ Arzt.",         "options": ["der", "den", "dem", "das"],  "answer": "dem"},
     {"prompt": "Wir fahren ___ Berlin.",            "options": ["nach", "zu", "bei", "seit"], "answer": "nach"}
   ]
 }'::jsonb
),

('t_gram_3',
 'Modal Verbs: können & müssen',
 'grammar',
 'Fill in the blanks using modal verbs können, müssen, dürfen.',
 35,
 '{
   "rule": "Modal Verbs",
   "explanation": "Modal verbs (können, müssen, dürfen, wollen, sollen, mögen) are conjugated and placed in position 2. The main verb goes to the END of the sentence in its infinitive form.\nExample: Ich muss heute arbeiten. (I must work today.)",
   "examples": [
     {"de": "Ich muss heute arbeiten.", "en": "I must work today."},
     {"de": "Kannst du Deutsch sprechen?", "en": "Can you speak German?"}
   ],
   "exercises": [
     {"prompt": "Hier darf man nicht ___.",           "options": ["parken", "parkt", "geparkt", "geparken"], "answer": "parken"},
     {"prompt": "___ du Deutsch sprechen?",           "options": ["Kann", "Kannst", "Können", "Könnt"],      "answer": "Kannst"},
     {"prompt": "Wir ___ morgen früh aufstehen.",    "options": ["müssen", "muss", "musst", "müsst"],       "answer": "müssen"}
   ]
 }'::jsonb
),

-- ──────── WRITING ────────
('t_write_1',
 'Formal Email Intro',
 'writing',
 'Choose the correct formal greetings and sign-offs for a German email.',
 25,
 '{
   "questions": [
     {"prompt": "Which greeting is the most formal for an email to a company?",
      "options": ["Hallo Leute,", "Sehr geehrte Damen und Herren,", "Lieber Herr,", "Guten Morgen!"],
      "answer": "Sehr geehrte Damen und Herren,"},
     {"prompt": "How do you politely close a formal German email?",
      "options": ["Tschüss", "Bis bald", "Mit freundlichen Grüßen", "Dein Freund"],
      "answer": "Mit freundlichen Grüßen"},
     {"prompt": "Which phrase means \"Regarding your enquiry\" in a formal email?",
      "options": ["Hallo!", "Betreff: Ihre Anfrage", "Danke schön", "Auf Wiedersehen"],
      "answer": "Betreff: Ihre Anfrage"}
   ]
 }'::jsonb
),

('t_write_2',
 'Short Biography',
 'writing',
 'Choose correct German sentence structures to describe hobbies.',
 30,
 '{
   "questions": [
     {"prompt": "What is the correct way to say \"I like to play basketball\"?",
      "options": ["Ich spiele gern Basketball.", "Ich gern spiele Basketball.", "Spiele ich gern Basketball.", "Basketball ich spiele gern."],
      "answer": "Ich spiele gern Basketball."},
     {"prompt": "Translate: \"My hobbies are reading and swimming.\"",
      "options": ["Meine Hobbys ist lesen und schwimmen.", "Meine Hobbys sind Lesen und Schwimmen.", "Ich hobby lesen und schwimmen.", "Hobbys meine sind lesen und schwimmen."],
      "answer": "Meine Hobbys sind Lesen und Schwimmen."},
     {"prompt": "Which sentence correctly says \"She plays tennis every day\"?",
      "options": ["Sie spielt jeden Tag Tennis.", "Sie jeden Tag Tennis spielt.", "Jeden Tag sie Tennis spielt.", "Tennis jeden Tag spielt sie."],
      "answer": "Sie spielt jeden Tag Tennis."}
   ]
 }'::jsonb
),

('t_write_3a',
 'Picture: Dog & Table',
 'writing',
 'Look at the picture and choose the correct German preposition sentence.',
 35,
 '{
   "questions": [
     {
       "image_url": "https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/t_write_3a.jpg",
       "prompt": "Look at the picture. Where is the dog?",
       "options": ["Der Hund ist auf dem Tisch.", "Der Hund ist unter dem Tisch.", "Der Hund ist neben dem Tisch.", "Der Hund ist vor dem Tisch."],
       "answer": "Der Hund ist unter dem Tisch."
     },
     {
       "image_url": "https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/t_write_3a.jpg",
       "prompt": "Which preposition correctly places someone UNDER something?",
       "options": ["auf", "über", "unter", "neben"],
       "answer": "unter"
     }
   ]
 }'::jsonb
),

('t_write_3b',
 'Picture: Book & Lamp',
 'writing',
 'Look at the picture and describe the position of the book.',
 35,
 '{
   "questions": [
     {
       "image_url": "https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/t_write_3b.png",
       "prompt": "Look at the picture. Where is the book?",
       "options": ["Das Buch ist auf der Lampe.", "Das Buch ist unter der Lampe.", "Das Buch ist neben der Lampe.", "Das Buch ist hinter der Lampe."],
       "answer": "Das Buch ist neben der Lampe."
     },
     {
       "image_url": "https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/t_write_3b.png",
       "prompt": "\"Neben\" means which English preposition?",
       "options": ["Behind", "On top of", "Next to", "Under"],
       "answer": "Next to"
     }
   ]
 }'::jsonb
),

('t_write_3c',
 'Picture: Cat & Chairs',
 'writing',
 'Look at the picture and describe where the cat is sitting.',
 35,
 '{
   "questions": [
     {
       "image_url": "https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/t_write_3c.png",
       "prompt": "Look at the picture. Where is the cat?",
       "options": ["Die Katze ist vor den Stühlen.", "Die Katze ist auf den Stühlen.", "Die Katze ist zwischen den Stühlen.", "Die Katze ist unter den Stühlen."],
       "answer": "Die Katze ist zwischen den Stühlen."
     },
     {
       "image_url": "https://ybeshnmczxgmeubhlxoa.supabase.co/storage/v1/object/public/task-images/t_write_3c.png",
       "prompt": "\"Zwischen\" with the Dative case means...?",
       "options": ["In front of", "Between", "Behind", "Next to"],
       "answer": "Between"
     }
   ]
 }'::jsonb
)

ON CONFLICT (id) DO UPDATE
  SET title       = EXCLUDED.title,
      type        = EXCLUDED.type,
      description = EXCLUDED.description,
      xp_reward   = EXCLUDED.xp_reward,
      content     = EXCLUDED.content;
