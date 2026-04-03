-- ============================================
-- NovaLingua UPDATED Seed Data
-- Run this AFTER the original seed_data.sql
-- Adds: Assessment questions, Lessons, Lesson content
-- ============================================

-- ── Assessment Questions (10 graded questions, A1→B2) ──
INSERT INTO public.quiz_questions (id, type, prompt, translation, tip, options, correct_answer, xp_reward) VALUES
('assess_1',  'reading', 'What does "Guten Tag" mean?', NULL, NULL, '["Good morning", "Good day", "Good night", "Goodbye"]', 'Good day', 5),
('assess_2',  'reading', 'How do you say "Thank you" in German?', NULL, NULL, '["Bitte", "Danke", "Hallo", "Tschüss"]', 'Danke', 5),
('assess_3',  'reading', 'What is "drei" in English?', NULL, NULL, '["Two", "Three", "Four", "Five"]', 'Three', 5),
('assess_4',  'reading', 'Complete: "Ich ___ einen Kaffee."', 'I would like a coffee.', NULL, '["bin", "habe", "möchte", "gehe"]', 'möchte', 5),
('assess_5',  'reading', 'What does "Wo ist der Bahnhof?" mean?', NULL, NULL, '["What is the train station?", "Where is the train station?", "When does the train leave?", "How far is the station?"]', 'Where is the train station?', 5),
('assess_6',  'reading', 'Choose the correct article: "___ Buch ist interessant."', 'The book is interesting.', NULL, '["Der", "Die", "Das", "Den"]', 'Das', 5),
('assess_7',  'reading', 'The preposition "mit" always takes which case?', NULL, 'Think about who/what you are WITH.', '["Nominative", "Accusative", "Dative", "Genitive"]', 'Dative', 5),
('assess_8',  'reading', 'Complete: "Wenn ich reich ___, würde ich reisen."', 'If I were rich, I would travel.', NULL, '["bin", "war", "wäre", "werde"]', 'wäre', 5),
('assess_9',  'reading', 'What is the past participle of "empfehlen"?', 'to recommend', NULL, '["empfehlt", "empfahl", "empfohlen", "empfehlung"]', 'empfohlen', 5),
('assess_10', 'reading', 'Complete: "Er behauptet, dass er nichts davon ___."', 'He claims that he knows nothing about it.', 'Konjunktiv I is used for indirect speech.', '["weiß", "wisse", "wusste", "wissen"]', 'wisse', 5)
ON CONFLICT (id) DO NOTHING;

-- ── Lessons Table ──
CREATE TABLE IF NOT EXISTS public.lessons (
  id TEXT PRIMARY KEY,
  module_id TEXT REFERENCES public.course_modules(id),
  title TEXT NOT NULL,
  type TEXT NOT NULL,
  content JSONB NOT NULL,
  xp_reward INT DEFAULT 10,
  sort_order INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS public.user_lessons (
  user_id UUID REFERENCES auth.users(id),
  lesson_id TEXT REFERENCES public.lessons(id),
  is_completed BOOLEAN DEFAULT false,
  completed_at TIMESTAMPTZ,
  PRIMARY KEY (user_id, lesson_id)
);

ALTER TABLE public.lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_lessons ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Read lessons" ON public.lessons FOR SELECT
  USING (auth.role() = 'authenticated');
CREATE POLICY "Manage own lesson progress" ON public.user_lessons FOR ALL
  USING (auth.uid() = user_id);

-- ════════════════════════════════════════
-- A1 COURSE LESSONS
-- ════════════════════════════════════════

-- Module: Greetings & Introductions
INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a1_m1_l1', 'a1_m1', 'Essential Greetings', 'vocabulary', '{
  "words": [
    {"de": "Hallo", "en": "Hello", "hint": "HAH-loh", "example": "Hallo, wie geht es dir?"},
    {"de": "Guten Morgen", "en": "Good morning", "hint": "GOO-ten MOR-gen", "example": "Guten Morgen, Herr Müller!"},
    {"de": "Guten Tag", "en": "Good day", "hint": "GOO-ten TAHK", "example": "Guten Tag, wie kann ich Ihnen helfen?"},
    {"de": "Guten Abend", "en": "Good evening", "hint": "GOO-ten AH-bent", "example": "Guten Abend, willkommen!"},
    {"de": "Auf Wiedersehen", "en": "Goodbye", "hint": "owf VEE-der-zay-en", "example": "Auf Wiedersehen, bis morgen!"},
    {"de": "Tschüss", "en": "Bye (informal)", "hint": "CHEWS", "example": "Tschüss, bis später!"},
    {"de": "Bitte", "en": "Please / You''re welcome", "hint": "BIT-uh", "example": "Kaffee, bitte."},
    {"de": "Danke", "en": "Thank you", "hint": "DAHN-kuh", "example": "Vielen Dank für Ihre Hilfe!"}
  ]
}', 15, 0),
('a1_m1_l2', 'a1_m1', 'Introducing Yourself', 'vocabulary', '{
  "words": [
    {"de": "Ich heiße...", "en": "My name is...", "hint": "ikh HY-suh", "example": "Ich heiße Anna."},
    {"de": "Wie heißen Sie?", "en": "What is your name? (formal)", "hint": "vee HY-sen zee", "example": "Guten Tag, wie heißen Sie?"},
    {"de": "Woher kommen Sie?", "en": "Where are you from?", "hint": "vo-HAIR KOM-men zee", "example": "Woher kommen Sie? Aus Deutschland?"},
    {"de": "Ich komme aus...", "en": "I come from...", "hint": "ikh KOM-muh ows", "example": "Ich komme aus Sri Lanka."},
    {"de": "Freut mich!", "en": "Nice to meet you!", "hint": "froyt mikh", "example": "Hallo, freut mich!"},
    {"de": "Ich spreche Deutsch.", "en": "I speak German.", "hint": "ikh SHPREH-khuh doytsh", "example": "Ich spreche ein bisschen Deutsch."},
    {"de": "Ich bin Student/Studentin.", "en": "I am a student.", "hint": "ikh bin shtoo-DENT", "example": "Ich bin Studentin an der Universität."},
    {"de": "Ich wohne in...", "en": "I live in...", "hint": "ikh VOH-nuh in", "example": "Ich wohne in Berlin."}
  ]
}', 15, 1),
('a1_m1_l3', 'a1_m1', 'Verb "sein" (to be)', 'grammar', '{
  "rule": "The Verb ''sein'' (to be) — Present Tense",
  "explanation": "''sein'' is one of the most important German verbs. Like English ''to be,'' it is irregular and must be memorized.\n\nich bin — I am\ndu bist — you are (informal)\ner/sie/es ist — he/she/it is\nwir sind — we are\nihr seid — you are (plural)\nSie/sie sind — you are (formal) / they are",
  "examples": [
    {"de": "Ich bin müde.", "en": "I am tired."},
    {"de": "Du bist nett.", "en": "You are nice."},
    {"de": "Er ist Lehrer.", "en": "He is a teacher."},
    {"de": "Wir sind Freunde.", "en": "We are friends."}
  ],
  "exercises": [
    {"prompt": "Ich ___ Student.", "options": ["bin", "bist", "ist", "sind"], "answer": "bin"},
    {"prompt": "Du ___ sehr freundlich.", "options": ["bin", "bist", "ist", "sind"], "answer": "bist"},
    {"prompt": "Sie ___ Ärztin.", "options": ["bin", "bist", "ist", "sind"], "answer": "ist"},
    {"prompt": "Wir ___ aus Deutschland.", "options": ["bin", "bist", "ist", "sind"], "answer": "sind"}
  ]
}', 20, 2),
('a1_m1_l4', 'a1_m1', 'Greetings Practice Quiz', 'practice', '{
  "questions": [
    {"prompt": "What does ''Guten Morgen'' mean?", "options": ["Good night", "Good morning", "Good evening", "Goodbye"], "answer": "Good morning"},
    {"prompt": "How do you say ''Please'' in German?", "options": ["Danke", "Bitte", "Hallo", "Tschüss"], "answer": "Bitte"},
    {"prompt": "Complete: ''Ich ___ Anna.''", "options": ["bin", "heiße", "komme", "spreche"], "answer": "heiße"},
    {"prompt": "Which is the formal goodbye?", "options": ["Tschüss", "Ciao", "Auf Wiedersehen", "Bis dann"], "answer": "Auf Wiedersehen"},
    {"prompt": "''Er ___ Lehrer.'' — Choose the correct form.", "options": ["bin", "bist", "ist", "sind"], "answer": "ist"}
  ]
}', 25, 3),
('a1_m1_l5', 'a1_m1', 'Module Review', 'review', '{
  "summary": "You have learned essential German greetings, how to introduce yourself, and the verb ''sein'' (to be). You can now greet people, state your name and origin, and use basic present tense forms.",
  "key_phrases": ["Hallo / Guten Tag", "Ich heiße...", "Ich komme aus...", "ich bin / du bist / er ist"]
}', 10, 4)
ON CONFLICT (id) DO NOTHING;

-- Module: Numbers & Dates
INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a1_m2_l1', 'a1_m2', 'Numbers 1-20', 'vocabulary', '{
  "words": [
    {"de": "eins", "en": "one", "hint": "AYNS", "example": "Ich habe eins."},
    {"de": "zwei", "en": "two", "hint": "TSVAY", "example": "Zwei Kaffee, bitte."},
    {"de": "drei", "en": "three", "hint": "DRY", "example": "Drei Kinder spielen."},
    {"de": "vier", "en": "four", "hint": "FEER", "example": "Es ist vier Uhr."},
    {"de": "fünf", "en": "five", "hint": "FEWNF", "example": "Fünf Euro, bitte."},
    {"de": "zehn", "en": "ten", "hint": "TSAYN", "example": "Zehn Minuten noch."},
    {"de": "zwanzig", "en": "twenty", "hint": "TSVAN-tsikh", "example": "Er ist zwanzig Jahre alt."},
    {"de": "hundert", "en": "hundred", "hint": "HOON-dert", "example": "Es kostet hundert Euro."}
  ]
}', 15, 0),
('a1_m2_l2', 'a1_m2', 'Days & Months', 'vocabulary', '{
  "words": [
    {"de": "Montag", "en": "Monday", "hint": "MOHN-tahk", "example": "Am Montag gehe ich arbeiten."},
    {"de": "Dienstag", "en": "Tuesday", "hint": "DEENS-tahk", "example": "Dienstag ist Yoga-Tag."},
    {"de": "Mittwoch", "en": "Wednesday", "hint": "MIT-vokh", "example": "Mittwoch ist die Wochenmitte."},
    {"de": "Freitag", "en": "Friday", "hint": "FRY-tahk", "example": "Am Freitag feiern wir!"},
    {"de": "Januar", "en": "January", "hint": "YAH-noo-ar", "example": "Im Januar ist es kalt."},
    {"de": "Juli", "en": "July", "hint": "YOO-lee", "example": "Im Juli fahren wir in den Urlaub."},
    {"de": "heute", "en": "today", "hint": "HOY-tuh", "example": "Heute ist ein schöner Tag."},
    {"de": "morgen", "en": "tomorrow", "hint": "MOR-gen", "example": "Morgen habe ich frei."}
  ]
}', 15, 1),
('a1_m2_l3', 'a1_m2', 'Telling Time', 'grammar', '{
  "rule": "Telling Time in German (Uhrzeit)",
  "explanation": "German uses a 24-hour clock formally. To ask the time:\n''Wie spät ist es?'' or ''Wie viel Uhr ist es?''\n\nAnswers:\nEs ist drei Uhr. — It is 3 o''clock.\nEs ist halb vier. — It is half past 3 (literally ''half four'').\nEs ist Viertel nach zwei. — It is quarter past 2.\nEs ist Viertel vor fünf. — It is quarter to 5.",
  "examples": [
    {"de": "Es ist acht Uhr.", "en": "It is 8 o''clock."},
    {"de": "Es ist halb zehn.", "en": "It is 9:30 (half ten)."},
    {"de": "Der Zug kommt um 14:30 Uhr.", "en": "The train arrives at 2:30 PM."}
  ],
  "exercises": [
    {"prompt": "How do you say 3:00 in German?", "options": ["Es ist halb drei", "Es ist drei Uhr", "Es ist Viertel drei", "Es ist nach drei"], "answer": "Es ist drei Uhr"},
    {"prompt": "''Es ist halb sechs'' means...", "options": ["6:30", "5:30", "6:00", "5:00"], "answer": "5:30"},
    {"prompt": "How do you ask ''What time is it?''", "options": ["Was ist das?", "Wie spät ist es?", "Wo ist es?", "Wann ist es?"], "answer": "Wie spät ist es?"}
  ]
}', 20, 2),
('a1_m2_l4', 'a1_m2', 'Numbers & Time Quiz', 'practice', '{
  "questions": [
    {"prompt": "What is ''sieben'' in English?", "options": ["Six", "Seven", "Eight", "Nine"], "answer": "Seven"},
    {"prompt": "Which day comes after Mittwoch?", "options": ["Dienstag", "Freitag", "Donnerstag", "Montag"], "answer": "Donnerstag"},
    {"prompt": "''Es ist halb drei'' means...", "options": ["3:30", "2:30", "3:00", "2:00"], "answer": "2:30"},
    {"prompt": "How do you say 15 in German?", "options": ["fünfzig", "fünfzehn", "fünf", "dreizehn"], "answer": "fünfzehn"}
  ]
}', 25, 3)
ON CONFLICT (id) DO NOTHING;

-- ── A1 Module 2: Numbers & Dates — Module Review ──
INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a1_m2_l5', 'a1_m2', 'Module Review', 'review', '{
  "summary": "You have mastered numbers 1-20 and beyond, the days of the week, months, and how to tell time in German. You can now express dates, times, and numerical quantities confidently.",
  "key_phrases": ["eins, zwei, drei...", "Montag, Dienstag...", "Wie spät ist es?", "Es ist halb drei."]
}', 10, 4)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- A1 MODULE 3: Daily Routines (6 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a1_m3_l1', 'a1_m3', 'Daily Activities', 'vocabulary', '{
  "words": [
    {"de": "aufstehen", "en": "to get up", "hint": "OWF-shtay-en", "example": "Ich stehe um 7 Uhr auf."},
    {"de": "frühstücken", "en": "to have breakfast", "hint": "FREW-shtew-ken", "example": "Ich frühstücke um 8 Uhr."},
    {"de": "duschen", "en": "to shower", "hint": "DOO-shen", "example": "Ich dusche jeden Morgen."},
    {"de": "arbeiten", "en": "to work", "hint": "AR-by-ten", "example": "Ich arbeite von 9 bis 17 Uhr."},
    {"de": "kochen", "en": "to cook", "hint": "KOH-khen", "example": "Am Abend koche ich Pasta."},
    {"de": "schlafen", "en": "to sleep", "hint": "SHLAH-fen", "example": "Ich schlafe um 23 Uhr."},
    {"de": "essen", "en": "to eat", "hint": "ESS-en", "example": "Wir essen um 12 Uhr Mittag."},
    {"de": "trinken", "en": "to drink", "hint": "TRIN-ken", "example": "Ich trinke morgens Kaffee."}
  ]
}', 15, 0),
('a1_m3_l2', 'a1_m3', 'Morning & Evening Routine', 'vocabulary', '{
  "words": [
    {"de": "sich anziehen", "en": "to get dressed", "hint": "zikh AHN-tsee-en", "example": "Ich ziehe mich schnell an."},
    {"de": "Zähne putzen", "en": "to brush teeth", "hint": "TSAY-nuh PUHT-sen", "example": "Ich putze mir die Zähne."},
    {"de": "das Frühstück", "en": "breakfast", "hint": "FREW-shtewk", "example": "Das Frühstück ist fertig!"},
    {"de": "das Mittagessen", "en": "lunch", "hint": "MIT-ahk-ess-en", "example": "Zum Mittagessen esse ich Suppe."},
    {"de": "das Abendessen", "en": "dinner", "hint": "AH-bent-ess-en", "example": "Das Abendessen ist um 19 Uhr."},
    {"de": "ins Bett gehen", "en": "to go to bed", "hint": "ins BET gay-en", "example": "Ich gehe um 22 Uhr ins Bett."},
    {"de": "fernsehen", "en": "to watch TV", "hint": "FERN-zay-en", "example": "Abends sehe ich fern."},
    {"de": "spazieren gehen", "en": "to go for a walk", "hint": "shpa-TSEER-en GAY-en", "example": "Am Sonntag gehen wir spazieren."}
  ]
}', 15, 1),
('a1_m3_l3', 'a1_m3', 'Reflexive Verbs', 'grammar', '{
  "rule": "Reflexive Verbs (Reflexive Verben)",
  "explanation": "Reflexive verbs use a reflexive pronoun (sich) because the action reflects back on the subject.\\n\\nich wasche mich — I wash myself\\ndu wäschst dich — you wash yourself\\ner/sie wäscht sich — he/she washes himself/herself\\nwir waschen uns — we wash ourselves\\nihr wascht euch — you wash yourselves\\nSie/sie waschen sich — they wash themselves\\n\\nCommon reflexive verbs:\\nsich duschen — to shower\\nsich anziehen — to get dressed\\nsich hinsetzen — to sit down\\nsich freuen — to be happy",
  "examples": [
    {"de": "Ich dusche mich morgens.", "en": "I shower in the morning."},
    {"de": "Er zieht sich an.", "en": "He gets dressed."},
    {"de": "Wir setzen uns hin.", "en": "We sit down."},
    {"de": "Sie freut sich.", "en": "She is happy."}
  ],
  "exercises": [
    {"prompt": "Ich wasche ___.", "options": ["mich", "dich", "sich", "uns"], "answer": "mich"},
    {"prompt": "Du ziehst ___ an.", "options": ["mich", "dich", "sich", "euch"], "answer": "dich"},
    {"prompt": "Er setzt ___ hin.", "options": ["mich", "dich", "sich", "uns"], "answer": "sich"},
    {"prompt": "Wir freuen ___.", "options": ["mich", "sich", "euch", "uns"], "answer": "uns"}
  ]
}', 20, 2),
('a1_m3_l4', 'a1_m3', 'Separable Verbs', 'grammar', '{
  "rule": "Separable Verbs (Trennbare Verben)",
  "explanation": "Many German verbs have separable prefixes. In present tense, the prefix detaches and goes to the END of the sentence.\\n\\naufstehen → Ich stehe um 7 Uhr auf.\\nankommen → Der Zug kommt um 9 Uhr an.\\nfernsehen → Ich sehe abends fern.\\neinkaufen → Sie kauft im Supermarkt ein.\\n\\nCommon separable prefixes: ab-, an-, auf-, aus-, ein-, mit-, vor-, zu-\\n\\nTip: In a dictionary, separable verbs are marked with a line: auf|stehen",
  "examples": [
    {"de": "Ich stehe jeden Tag um 6 Uhr auf.", "en": "I get up every day at 6 o''clock."},
    {"de": "Wann kommst du an?", "en": "When do you arrive?"},
    {"de": "Er kauft im Supermarkt ein.", "en": "He shops at the supermarket."},
    {"de": "Wir fangen um 9 Uhr an.", "en": "We start at 9 o''clock."}
  ],
  "exercises": [
    {"prompt": "Ich ___ um 7 Uhr ___. (aufstehen)", "options": ["stehe ... auf", "aufstehe", "stehe ... an", "gehe ... auf"], "answer": "stehe ... auf"},
    {"prompt": "Der Zug ___ um 10 Uhr ___. (ankommen)", "options": ["ankommt", "kommt ... an", "kommt ... auf", "kommt ... aus"], "answer": "kommt ... an"},
    {"prompt": "Sie ___ im Markt ___. (einkaufen)", "options": ["kauft ... ein", "einkauft", "kauft ... an", "kauft ... aus"], "answer": "kauft ... ein"},
    {"prompt": "Wir ___ abends ___. (fernsehen)", "options": ["fernsehen", "sehen ... an", "sehen ... fern", "sehen ... aus"], "answer": "sehen ... fern"}
  ]
}', 20, 3),
('a1_m3_l5', 'a1_m3', 'Daily Routine Quiz', 'practice', '{
  "questions": [
    {"prompt": "What does ''aufstehen'' mean?", "options": ["to cook", "to sleep", "to get up", "to eat"], "answer": "to get up"},
    {"prompt": "Complete: ''Ich ___ morgens.'' (to shower)", "options": ["koche", "schlafe", "dusche", "arbeite"], "answer": "dusche"},
    {"prompt": "Which is a reflexive pronoun for ''ich''?", "options": ["dich", "sich", "mich", "uns"], "answer": "mich"},
    {"prompt": "In ''Ich stehe um 7 Uhr auf'' — what type of verb is ''aufstehen''?", "options": ["Regular verb", "Modal verb", "Separable verb", "Reflexive verb"], "answer": "Separable verb"},
    {"prompt": "What does ''das Abendessen'' mean?", "options": ["Breakfast", "Lunch", "Dinner", "Snack"], "answer": "Dinner"},
    {"prompt": "Complete: ''Er ___ sich ___. (anziehen)''", "options": ["zieht ... an", "anzieht", "zieht ... aus", "zieht ... ein"], "answer": "zieht ... an"}
  ]
}', 25, 4),
('a1_m3_l6', 'a1_m3', 'Module Review', 'review', '{
  "summary": "You have learned vocabulary for daily activities, morning and evening routines, reflexive verbs (sich waschen, sich anziehen), and separable verbs (aufstehen, einkaufen, fernsehen). You can now describe your entire day in German!",
  "key_phrases": ["Ich stehe um 7 Uhr auf.", "Ich dusche mich.", "Er zieht sich an.", "Wir sehen abends fern."]
}', 10, 5)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- A2 COURSE LESSONS (first 2 modules)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a2_m1_l1', 'a2_m1', 'Shopping Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "kaufen", "en": "to buy", "hint": "KOW-fen", "example": "Ich möchte Brot kaufen."},
    {"de": "der Preis", "en": "the price", "hint": "PRYS", "example": "Was ist der Preis?"},
    {"de": "die Kasse", "en": "the checkout", "hint": "KAH-suh", "example": "Bitte zahlen Sie an der Kasse."},
    {"de": "das Angebot", "en": "the offer/deal", "hint": "AHN-geh-boht", "example": "Das Angebot ist günstig."},
    {"de": "die Größe", "en": "the size", "hint": "GRUR-suh", "example": "Welche Größe haben Sie?"},
    {"de": "teuer", "en": "expensive", "hint": "TOY-er", "example": "Das ist zu teuer!"},
    {"de": "günstig", "en": "cheap/affordable", "hint": "GEWNS-tikh", "example": "Der Supermarkt ist günstig."},
    {"de": "bezahlen", "en": "to pay", "hint": "beh-TSAH-len", "example": "Kann ich mit Karte bezahlen?"}
  ]
}', 15, 0),
('a2_m1_l2', 'a2_m1', 'Modal Verbs', 'grammar', '{
  "rule": "Modal Verbs — können, müssen, möchten, dürfen, sollen, wollen",
  "explanation": "Modal verbs modify the main verb. The main verb goes to the END of the sentence in infinitive form.\n\nich kann — I can\nich muss — I must\nich möchte — I would like\nich darf — I may/am allowed to\nich soll — I should\nich will — I want to\n\nStructure: Subject + Modal Verb + ... + Main Verb (infinitive)",
  "examples": [
    {"de": "Ich kann Deutsch sprechen.", "en": "I can speak German."},
    {"de": "Du musst jetzt gehen.", "en": "You must go now."},
    {"de": "Wir möchten bestellen.", "en": "We would like to order."},
    {"de": "Darf ich hier sitzen?", "en": "May I sit here?"}
  ],
  "exercises": [
    {"prompt": "Ich ___ einen Tee bestellen.", "options": ["möchte", "möchten", "möchtest", "möcht"], "answer": "möchte"},
    {"prompt": "___ ich hier rauchen?", "options": ["Kann", "Darf", "Muss", "Soll"], "answer": "Darf"},
    {"prompt": "Du ___ mehr lernen.", "options": ["sollst", "sollt", "soll", "sollen"], "answer": "sollst"},
    {"prompt": "Wir ___ ins Kino gehen.", "options": ["will", "wollt", "wollen", "willst"], "answer": "wollen"}
  ]
}', 20, 1),
('a2_m1_l3', 'a2_m1', 'At the Restaurant', 'vocabulary', '{
  "words": [
    {"de": "die Speisekarte", "en": "the menu", "hint": "SHPY-zuh-kar-tuh", "example": "Die Speisekarte, bitte."},
    {"de": "bestellen", "en": "to order", "hint": "beh-SHTEL-en", "example": "Ich möchte bestellen."},
    {"de": "die Rechnung", "en": "the bill", "hint": "REKH-noong", "example": "Die Rechnung, bitte!"},
    {"de": "das Trinkgeld", "en": "the tip", "hint": "TRINK-gelt", "example": "Das Trinkgeld ist 10%."},
    {"de": "das Gericht", "en": "the dish/meal", "hint": "geh-RIKHT", "example": "Das Gericht schmeckt gut."},
    {"de": "die Vorspeise", "en": "the appetizer", "hint": "FOR-shpy-zuh", "example": "Als Vorspeise nehme ich Suppe."},
    {"de": "das Hauptgericht", "en": "the main course", "hint": "HOWPT-geh-rikht", "example": "Mein Hauptgericht ist Schnitzel."},
    {"de": "der Nachtisch", "en": "the dessert", "hint": "NAKH-tish", "example": "Zum Nachtisch hätte ich gern Eis."}
  ]
}', 15, 2),
('a2_m1_l4', 'a2_m1', 'Shopping & Ordering Quiz', 'practice', '{
  "questions": [
    {"prompt": "How do you say ''the menu'' in German?", "options": ["die Rechnung", "die Speisekarte", "das Gericht", "die Kasse"], "answer": "die Speisekarte"},
    {"prompt": "''Ich möchte bestellen'' means...", "options": ["I must order", "I can order", "I would like to order", "I want to order"], "answer": "I would like to order"},
    {"prompt": "Complete: ''___ ich hier sitzen?''", "options": ["Kann", "Darf", "Will", "Muss"], "answer": "Darf"},
    {"prompt": "What does ''günstig'' mean?", "options": ["Expensive", "Affordable", "Big", "Small"], "answer": "Affordable"},
    {"prompt": "In a modal verb sentence, where does the main verb go?", "options": ["Beginning", "Middle", "End", "Second position"], "answer": "End"}
  ]
}', 25, 3),
('a2_m1_l5', 'a2_m1', 'Module Review', 'review', '{
  "summary": "You have learned shopping vocabulary, restaurant ordering phrases, and modal verbs (können, müssen, möchten, dürfen, sollen, wollen). You can now navigate shops and restaurants in German!",
  "key_phrases": ["Ich möchte bestellen.", "Die Rechnung, bitte!", "Kann ich mit Karte bezahlen?", "Darf ich hier sitzen?"]
}', 10, 4)
ON CONFLICT (id) DO NOTHING;

-- A2 Module 2: Travel & Directions
INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a2_m2_l1', 'a2_m2', 'Direction Words', 'vocabulary', '{
  "words": [
    {"de": "links", "en": "left", "hint": "LINKS", "example": "Gehen Sie links."},
    {"de": "rechts", "en": "right", "hint": "REKHTS", "example": "Die Bank ist rechts."},
    {"de": "geradeaus", "en": "straight ahead", "hint": "geh-RAH-deh-ows", "example": "Gehen Sie geradeaus."},
    {"de": "die Kreuzung", "en": "the intersection", "hint": "KROY-tsoong", "example": "An der Kreuzung links abbiegen."},
    {"de": "die Haltestelle", "en": "the bus stop", "hint": "HAL-teh-shtel-uh", "example": "Die Haltestelle ist dort."},
    {"de": "der Flughafen", "en": "the airport", "hint": "FLOOK-hah-fen", "example": "Wie komme ich zum Flughafen?"},
    {"de": "die Fahrkarte", "en": "the ticket", "hint": "FAR-kar-tuh", "example": "Eine Fahrkarte nach Berlin, bitte."},
    {"de": "umsteigen", "en": "to transfer/change", "hint": "OOM-shty-gen", "example": "Sie müssen in München umsteigen."}
  ]
}', 15, 0),
('a2_m2_l2', 'a2_m2', 'Prepositions with Dative/Accusative', 'grammar', '{
  "rule": "Two-Way Prepositions (Wechselpräpositionen)",
  "explanation": "Some prepositions can take DATIVE (location/where?) or ACCUSATIVE (direction/where to?):\n\nin, an, auf, über, unter, vor, hinter, neben, zwischen\n\nDATIVE (Wo? — Where?): Ich bin in DEM Haus.\nACCUSATIVE (Wohin? — Where to?): Ich gehe in DAS Haus.\n\nAlways Dative: aus, bei, mit, nach, seit, von, zu\nAlways Accusative: durch, für, gegen, ohne, um",
  "examples": [
    {"de": "Ich bin in der Schule.", "en": "I am in the school. (location → Dative)"},
    {"de": "Ich gehe in die Schule.", "en": "I go to the school. (direction → Accusative)"},
    {"de": "Das Bild hängt an der Wand.", "en": "The picture hangs on the wall. (Dative)"},
    {"de": "Ich hänge das Bild an die Wand.", "en": "I hang the picture on the wall. (Accusative)"}
  ],
  "exercises": [
    {"prompt": "Ich bin in ___ Küche. (location)", "options": ["der", "die", "das", "den"], "answer": "der"},
    {"prompt": "Er geht in ___ Park. (direction)", "options": ["dem", "den", "der", "das"], "answer": "den"},
    {"prompt": "Die Katze sitzt auf ___ Tisch.", "options": ["dem", "den", "der", "das"], "answer": "dem"},
    {"prompt": "Ich fahre ___ Berlin.", "options": ["in", "nach", "zu", "an"], "answer": "nach"}
  ]
}', 20, 1),
('a2_m2_l3', 'a2_m2', 'Travel Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "der Koffer", "en": "the suitcase", "hint": "KOF-fer", "example": "Ich packe meinen Koffer."},
    {"de": "das Hotel", "en": "the hotel", "hint": "ho-TEL", "example": "Das Hotel ist in der Stadtmitte."},
    {"de": "die Unterkunft", "en": "the accommodation", "hint": "OON-ter-koonft", "example": "Ich suche eine günstige Unterkunft."},
    {"de": "der Reisepass", "en": "the passport", "hint": "RY-zuh-pass", "example": "Haben Sie Ihren Reisepass dabei?"},
    {"de": "buchen", "en": "to book", "hint": "BOO-khen", "example": "Ich möchte ein Zimmer buchen."},
    {"de": "die Abfahrt", "en": "the departure", "hint": "AHP-fart", "example": "Die Abfahrt ist um 10 Uhr."},
    {"de": "die Ankunft", "en": "the arrival", "hint": "AHN-koonft", "example": "Die Ankunft in Berlin ist um 14 Uhr."},
    {"de": "die Verspätung", "en": "the delay", "hint": "fer-SHPAY-toong", "example": "Der Zug hat 20 Minuten Verspätung."}
  ]
}', 15, 2),
('a2_m2_l4', 'a2_m2', 'Asking for Directions', 'grammar', '{
  "rule": "Asking and Giving Directions (Wegbeschreibung)",
  "explanation": "Key phrases for navigation:\n\nAsking:\n- Entschuldigung, wo ist...? — Excuse me, where is...?\n- Wie komme ich zum/zur...? — How do I get to...?\n- Ist es weit von hier? — Is it far from here?\n\nGiving directions:\n- Gehen Sie geradeaus. — Go straight.\n- Biegen Sie links/rechts ab. — Turn left/right.\n- Nehmen Sie die erste/zweite Straße. — Take the first/second street.\n- Es ist gegenüber von... — It is across from...\n\nNote: ''zum'' = zu + dem (dative masculine/neuter), ''zur'' = zu + der (dative feminine)",
  "examples": [
    {"de": "Wie komme ich zum Bahnhof?", "en": "How do I get to the train station?"},
    {"de": "Gehen Sie geradeaus und dann links.", "en": "Go straight and then left."},
    {"de": "Es ist gegenüber von der Post.", "en": "It is across from the post office."},
    {"de": "Nehmen Sie die zweite Straße rechts.", "en": "Take the second street on the right."}
  ],
  "exercises": [
    {"prompt": "Wie komme ich ___ Bahnhof?", "options": ["zum", "zur", "zu", "bei"], "answer": "zum"},
    {"prompt": "___ Sie die erste Straße links.", "options": ["Gehen", "Nehmen", "Fahren", "Kommen"], "answer": "Nehmen"},
    {"prompt": "Es ist ___ von der Kirche.", "options": ["gegenüber", "zwischen", "neben", "hinter"], "answer": "gegenüber"},
    {"prompt": "Wie komme ich ___ Bibliothek?", "options": ["zum", "zur", "zu der", "an"], "answer": "zur"}
  ]
}', 20, 3),
('a2_m2_l5', 'a2_m2', 'Travel & Directions Quiz', 'practice', '{
  "questions": [
    {"prompt": "What does ''die Fahrkarte'' mean?", "options": ["the car", "the ticket", "the stop", "the map"], "answer": "the ticket"},
    {"prompt": "How do you say ''Turn left''?", "options": ["Gehen Sie rechts", "Biegen Sie links ab", "Geradeaus fahren", "Nehmen Sie rechts"], "answer": "Biegen Sie links ab"},
    {"prompt": "''Ich bin in der Schule'' uses which case?", "options": ["Nominative", "Accusative", "Dative", "Genitive"], "answer": "Dative"},
    {"prompt": "Complete: ''Wie komme ich ___ Flughafen?''", "options": ["zum", "zur", "am", "im"], "answer": "zum"},
    {"prompt": "What does ''umsteigen'' mean?", "options": ["to arrive", "to depart", "to transfer", "to wait"], "answer": "to transfer"},
    {"prompt": "''Er geht in ___ Park.'' (direction)", "options": ["dem", "den", "der", "das"], "answer": "den"}
  ]
}', 25, 4),
('a2_m2_l6', 'a2_m2', 'Module Review', 'review', '{
  "summary": "You have learned direction words, travel vocabulary, two-way prepositions (Wechselpräpositionen), and how to ask for and give directions. You can now navigate cities, book travel, and describe locations using dative and accusative cases.",
  "key_phrases": ["Wie komme ich zum Bahnhof?", "Gehen Sie geradeaus.", "Biegen Sie links ab.", "Eine Fahrkarte nach Berlin, bitte."]
}', 10, 5)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- A2 MODULE 3: Health & Body (4 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a2_m3_l1', 'a2_m3', 'Body Parts & Health', 'vocabulary', '{
  "words": [
    {"de": "der Kopf", "en": "the head", "hint": "KOPF", "example": "Mein Kopf tut weh."},
    {"de": "der Bauch", "en": "the stomach", "hint": "BOWKH", "example": "Ich habe Bauchschmerzen."},
    {"de": "der Rücken", "en": "the back", "hint": "REWK-en", "example": "Mein Rücken schmerzt."},
    {"de": "das Fieber", "en": "the fever", "hint": "FEE-ber", "example": "Ich habe Fieber."},
    {"de": "die Erkältung", "en": "the cold", "hint": "er-KEL-toong", "example": "Ich habe eine Erkältung."},
    {"de": "der Husten", "en": "the cough", "hint": "HOO-sten", "example": "Er hat starken Husten."},
    {"de": "die Tablette", "en": "the tablet/pill", "hint": "tah-BLET-uh", "example": "Nehmen Sie diese Tablette."},
    {"de": "die Apotheke", "en": "the pharmacy", "hint": "ah-po-TAY-kuh", "example": "Die Apotheke ist um die Ecke."}
  ]
}', 15, 0),
('a2_m3_l2', 'a2_m3', 'At the Doctor', 'grammar', '{
  "rule": "At the Doctor — Describing Symptoms (Beim Arzt)",
  "explanation": "Key phrases at the doctor:\n\nDescribing pain:\n- Ich habe Schmerzen. — I have pain.\n- Mir tut der/die/das ___ weh. — My ___ hurts.\n- Mir ist schlecht/schwindelig. — I feel nauseous/dizzy.\n\nThe ''weh tun'' construction uses DATIVE for the person:\n- Mir tut der Kopf weh. — My head hurts. (lit: To me the head hurts)\n- Ihm tut der Arm weh. — His arm hurts.\n\nUseful phrases:\n- Seit wann haben Sie die Schmerzen? — Since when have you had the pain?\n- Ich brauche ein Rezept. — I need a prescription.\n- Ich bin allergisch gegen... — I am allergic to...",
  "examples": [
    {"de": "Mir tut der Kopf weh.", "en": "My head hurts."},
    {"de": "Ich habe seit drei Tagen Husten.", "en": "I have had a cough for three days."},
    {"de": "Ich bin allergisch gegen Penicillin.", "en": "I am allergic to penicillin."},
    {"de": "Können Sie mir etwas verschreiben?", "en": "Can you prescribe me something?"}
  ],
  "exercises": [
    {"prompt": "___ tut der Kopf weh.", "options": ["Mir", "Mich", "Ich", "Mein"], "answer": "Mir"},
    {"prompt": "Ich habe ___ drei Tagen Fieber.", "options": ["seit", "vor", "nach", "um"], "answer": "seit"},
    {"prompt": "Können Sie mir etwas ___?", "options": ["verschreiben", "beschreiben", "schreiben", "vorschreiben"], "answer": "verschreiben"},
    {"prompt": "Ich bin allergisch ___ Nüsse.", "options": ["gegen", "für", "auf", "mit"], "answer": "gegen"}
  ]
}', 20, 1),
('a2_m3_l3', 'a2_m3', 'Health & Body Quiz', 'practice', '{
  "questions": [
    {"prompt": "What does ''der Husten'' mean?", "options": ["the headache", "the cough", "the fever", "the cold"], "answer": "the cough"},
    {"prompt": "How do you say ''My stomach hurts''?", "options": ["Mein Bauch ist krank", "Mir tut der Bauch weh", "Ich habe Bauch", "Der Bauch schmerzt mich"], "answer": "Mir tut der Bauch weh"},
    {"prompt": "''Mir tut der Kopf weh'' — what case is ''mir''?", "options": ["Nominative", "Accusative", "Dative", "Genitive"], "answer": "Dative"},
    {"prompt": "Where do you buy medicine in Germany?", "options": ["Supermarkt", "Apotheke", "Drogerie", "Kaufhaus"], "answer": "Apotheke"},
    {"prompt": "Complete: ''Ich bin allergisch ___ Milch.''", "options": ["für", "gegen", "auf", "mit"], "answer": "gegen"}
  ]
}', 25, 2),
('a2_m3_l4', 'a2_m3', 'Module Review', 'review', '{
  "summary": "You have learned body parts, health vocabulary, how to describe symptoms using ''weh tun'' with dative, and useful phrases for visiting the doctor. You can now communicate your health needs in German!",
  "key_phrases": ["Mir tut der Kopf weh.", "Ich habe Fieber.", "Ich bin allergisch gegen...", "Ich brauche ein Rezept."]
}', 10, 3)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- A2 MODULE 4: Work & Professions (5 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a2_m4_l1', 'a2_m4', 'Professions', 'vocabulary', '{
  "words": [
    {"de": "der Arzt / die Ärztin", "en": "the doctor (m/f)", "hint": "ARTST / ERTS-tin", "example": "Er ist Arzt von Beruf."},
    {"de": "der Lehrer / die Lehrerin", "en": "the teacher (m/f)", "hint": "LAY-rer / LAY-reh-rin", "example": "Sie arbeitet als Lehrerin."},
    {"de": "der Ingenieur / die Ingenieurin", "en": "the engineer (m/f)", "hint": "in-zheh-NYUR", "example": "Er ist Ingenieur bei BMW."},
    {"de": "der Kellner / die Kellnerin", "en": "the waiter/waitress", "hint": "KEL-ner", "example": "Der Kellner bringt das Essen."},
    {"de": "der Programmierer", "en": "the programmer", "hint": "pro-gra-MEER-er", "example": "Sie ist Programmiererin."},
    {"de": "der Chef / die Chefin", "en": "the boss (m/f)", "hint": "SHEF", "example": "Mein Chef ist sehr nett."},
    {"de": "der Kollege / die Kollegin", "en": "the colleague (m/f)", "hint": "ko-LAY-guh", "example": "Mein Kollege hilft mir."},
    {"de": "das Gehalt", "en": "the salary", "hint": "geh-HALT", "example": "Das Gehalt ist gut."}
  ]
}', 15, 0),
('a2_m4_l2', 'a2_m4', 'Workplace Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "das Büro", "en": "the office", "hint": "bew-ROH", "example": "Ich arbeite im Büro."},
    {"de": "die Besprechung", "en": "the meeting", "hint": "beh-SHPREH-khoong", "example": "Die Besprechung ist um 10 Uhr."},
    {"de": "der Urlaub", "en": "the vacation", "hint": "OOR-lowp", "example": "Ich habe zwei Wochen Urlaub."},
    {"de": "die Bewerbung", "en": "the job application", "hint": "beh-VEHR-boong", "example": "Ich schreibe eine Bewerbung."},
    {"de": "das Vorstellungsgespräch", "en": "the job interview", "hint": "FOR-shtel-oongs-geh-shprekh", "example": "Morgen habe ich ein Vorstellungsgespräch."},
    {"de": "kündigen", "en": "to resign/quit", "hint": "KEWN-dee-gen", "example": "Er hat seine Stelle gekündigt."},
    {"de": "die Teilzeit", "en": "part-time", "hint": "TILE-tsyte", "example": "Sie arbeitet Teilzeit."},
    {"de": "die Vollzeit", "en": "full-time", "hint": "FOL-tsyte", "example": "Er sucht eine Vollzeitstelle."}
  ]
}', 15, 1),
('a2_m4_l3', 'a2_m4', 'Talking About Your Job', 'grammar', '{
  "rule": "Talking About Work — ''als'' and ''bei'' + Dative",
  "explanation": "Key structures for discussing work:\n\n1. Profession with ''als'' (as):\n- Ich arbeite als Lehrer. — I work as a teacher.\n- Sie ist als Ärztin tätig. — She works as a doctor.\n\n2. Company with ''bei'' + Dative:\n- Ich arbeite bei Siemens. — I work at Siemens.\n- Er arbeitet bei einer Bank. — He works at a bank.\n\n3. ''von Beruf'' (by profession):\n- Was sind Sie von Beruf? — What is your profession?\n- Ich bin Ingenieur von Beruf. — I am an engineer by profession.\n\n4. Note: In German, professions are used WITHOUT an article:\n- Ich bin Lehrer. (NOT: Ich bin ein Lehrer.)",
  "examples": [
    {"de": "Ich arbeite als Programmiererin bei Google.", "en": "I work as a programmer at Google."},
    {"de": "Was sind Sie von Beruf?", "en": "What is your profession?"},
    {"de": "Er ist Ingenieur.", "en": "He is an engineer. (no article!)"},
    {"de": "Sie arbeitet bei einer großen Firma.", "en": "She works at a large company."}
  ],
  "exercises": [
    {"prompt": "Ich arbeite ___ Lehrerin.", "options": ["als", "wie", "bei", "für"], "answer": "als"},
    {"prompt": "Er arbeitet ___ BMW.", "options": ["bei", "als", "für", "in"], "answer": "bei"},
    {"prompt": "Was sind Sie ___ Beruf?", "options": ["von", "aus", "bei", "mit"], "answer": "von"},
    {"prompt": "Ich bin ___. (engineer, no article)", "options": ["ein Ingenieur", "Ingenieur", "der Ingenieur", "als Ingenieur"], "answer": "Ingenieur"}
  ]
}', 20, 2),
('a2_m4_l4', 'a2_m4', 'Work & Professions Quiz', 'practice', '{
  "questions": [
    {"prompt": "What does ''die Besprechung'' mean?", "options": ["the interview", "the meeting", "the application", "the salary"], "answer": "the meeting"},
    {"prompt": "How do you say ''I work as a teacher''?", "options": ["Ich arbeite bei Lehrer", "Ich bin als Lehrer", "Ich arbeite als Lehrer", "Ich habe Lehrer"], "answer": "Ich arbeite als Lehrer"},
    {"prompt": "''bei'' + company means...", "options": ["from", "at/for", "with", "to"], "answer": "at/for"},
    {"prompt": "In German, ''I am a doctor'' is...", "options": ["Ich bin ein Arzt", "Ich bin der Arzt", "Ich bin Arzt", "Ich habe Arzt"], "answer": "Ich bin Arzt"},
    {"prompt": "What is ''das Vorstellungsgespräch''?", "options": ["the presentation", "the job interview", "the conversation", "the introduction"], "answer": "the job interview"}
  ]
}', 25, 3),
('a2_m4_l5', 'a2_m4', 'Module Review', 'review', '{
  "summary": "You have learned professions (Arzt, Lehrer, Ingenieur), workplace vocabulary (Büro, Besprechung, Bewerbung), and how to discuss your job using ''als'', ''bei'', and ''von Beruf''. You can now talk about careers and workplaces confidently!",
  "key_phrases": ["Ich arbeite als... bei...", "Was sind Sie von Beruf?", "Ich bin Ingenieur.", "Das Vorstellungsgespräch ist morgen."]
}', 10, 4)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- A2 MODULE 5: Dative Case Mastery (6 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('a2_m5_l1', 'a2_m5', 'Dative Articles & Pronouns', 'vocabulary', '{
  "words": [
    {"de": "dem (masculine/neuter dative)", "en": "to/for the (m/n)", "hint": "DAYM", "example": "Ich gebe dem Mann das Buch."},
    {"de": "der (feminine dative)", "en": "to/for the (f)", "hint": "DEHR", "example": "Ich helfe der Frau."},
    {"de": "den (plural dative)", "en": "to/for the (pl)", "hint": "DAYN", "example": "Ich schreibe den Kindern."},
    {"de": "mir", "en": "to/for me", "hint": "MEER", "example": "Kannst du mir helfen?"},
    {"de": "dir", "en": "to/for you (informal)", "hint": "DEER", "example": "Ich gebe dir das Geld."},
    {"de": "ihm / ihr", "en": "to/for him / to/for her", "hint": "EEM / EER", "example": "Ich sage ihm die Wahrheit."},
    {"de": "uns", "en": "to/for us", "hint": "OONS", "example": "Können Sie uns helfen?"},
    {"de": "ihnen / Ihnen", "en": "to/for them / to/for you (formal)", "hint": "EE-nen", "example": "Ich schreibe Ihnen eine E-Mail."}
  ]
}', 15, 0),
('a2_m5_l2', 'a2_m5', 'Dative Verbs', 'vocabulary', '{
  "words": [
    {"de": "helfen", "en": "to help (+ dative)", "hint": "HEL-fen", "example": "Ich helfe dir gern."},
    {"de": "gefallen", "en": "to please/like (+ dative)", "hint": "geh-FAL-en", "example": "Das Kleid gefällt mir."},
    {"de": "gehören", "en": "to belong to (+ dative)", "hint": "geh-HUR-en", "example": "Das Buch gehört mir."},
    {"de": "danken", "en": "to thank (+ dative)", "hint": "DAHN-ken", "example": "Ich danke dir für die Hilfe."},
    {"de": "gratulieren", "en": "to congratulate (+ dative)", "hint": "gra-too-LEER-en", "example": "Ich gratuliere dir zum Geburtstag!"},
    {"de": "antworten", "en": "to answer (+ dative)", "hint": "AHNT-vor-ten", "example": "Er antwortet dem Lehrer."},
    {"de": "folgen", "en": "to follow (+ dative)", "hint": "FOL-gen", "example": "Folgen Sie mir, bitte."},
    {"de": "glauben", "en": "to believe (+ dative)", "hint": "GLOW-ben", "example": "Ich glaube dir."}
  ]
}', 15, 1),
('a2_m5_l3', 'a2_m5', 'Dative Case Rules', 'grammar', '{
  "rule": "The Dative Case (Der Dativ) — Complete Guide",
  "explanation": "The dative case marks the INDIRECT OBJECT — the person/thing receiving something.\n\nArticle changes:\nder → dem (masculine)\ndas → dem (neuter)\ndie → der (feminine)\ndie (pl) → den + n (plural adds -n to noun)\n\nUsed with:\n1. Indirect objects: Ich gebe DEM Kind einen Ball.\n2. Dative verbs: helfen, gefallen, gehören, danken\n3. Dative prepositions: aus, bei, mit, nach, seit, von, zu\n4. Two-way prepositions (location): Ich bin IN DEM Haus.\n\nPronoun changes:\nich → mir, du → dir, er → ihm, sie → ihr, wir → uns, ihr → euch, sie/Sie → ihnen/Ihnen",
  "examples": [
    {"de": "Ich gebe dem Kind ein Geschenk.", "en": "I give the child a present."},
    {"de": "Das Kleid gefällt der Frau.", "en": "The woman likes the dress."},
    {"de": "Er kommt aus dem Haus.", "en": "He comes out of the house."},
    {"de": "Ich fahre mit dem Bus.", "en": "I travel by bus."}
  ],
  "exercises": [
    {"prompt": "Ich gebe ___ Mann das Buch.", "options": ["dem", "den", "der", "das"], "answer": "dem"},
    {"prompt": "Das Auto gehört ___ Frau.", "options": ["die", "der", "dem", "den"], "answer": "der"},
    {"prompt": "Ich fahre mit ___ Zug.", "options": ["dem", "den", "der", "das"], "answer": "dem"},
    {"prompt": "Ich helfe ___ Kindern. (plural)", "options": ["die", "der", "dem", "den"], "answer": "den"}
  ]
}', 20, 2),
('a2_m5_l4', 'a2_m5', 'Dative with Prepositions', 'grammar', '{
  "rule": "Dative Prepositions — aus, bei, mit, nach, seit, von, zu",
  "explanation": "These prepositions ALWAYS take the dative case:\n\naus — from, out of: Ich komme aus DER Schweiz.\nbei — at, near, with: Ich wohne bei MEINEN Eltern.\nmit — with: Ich fahre mit DEM Bus.\nnach — after, to: Nach DEM Essen gehen wir.\nseit — since, for: Seit EINEM Jahr lerne ich Deutsch.\nvon — from, of: Das Geschenk ist von MEINEM Bruder.\nzu — to: Ich gehe zu DEM Arzt. → zum Arzt\n\nContractions:\nbei + dem = beim\nzu + dem = zum\nzu + der = zur\nvon + dem = vom",
  "examples": [
    {"de": "Ich fahre mit dem Auto.", "en": "I drive by car."},
    {"de": "Er lernt Deutsch seit einem Monat.", "en": "He has been learning German for a month."},
    {"de": "Ich gehe zum Supermarkt.", "en": "I go to the supermarket. (zu + dem)"},
    {"de": "Das Geschenk ist vom Opa.", "en": "The present is from grandpa. (von + dem)"}
  ],
  "exercises": [
    {"prompt": "Ich komme ___ der Türkei.", "options": ["aus", "von", "mit", "bei"], "answer": "aus"},
    {"prompt": "Ich lerne Deutsch ___ zwei Jahren.", "options": ["seit", "vor", "nach", "bis"], "answer": "seit"},
    {"prompt": "Er geht ___ Arzt. (zu + dem)", "options": ["zum", "zur", "beim", "vom"], "answer": "zum"},
    {"prompt": "Das Café ist ___ Bahnhof. (bei + dem)", "options": ["beim", "zum", "vom", "am"], "answer": "beim"}
  ]
}', 20, 3),
('a2_m5_l5', 'a2_m5', 'Dative Case Mastery Quiz', 'practice', '{
  "questions": [
    {"prompt": "Complete: ''Ich gebe ___ Frau Blumen.''", "options": ["die", "der", "dem", "den"], "answer": "der"},
    {"prompt": "Which verb takes the dative case?", "options": ["sehen", "kaufen", "helfen", "lesen"], "answer": "helfen"},
    {"prompt": "''mit dem Bus'' — why ''dem''?", "options": ["Accusative after mit", "Dative after mit", "Nominative after mit", "Genitive after mit"], "answer": "Dative after mit"},
    {"prompt": "What is ''zu + dem'' contracted?", "options": ["vom", "zum", "beim", "am"], "answer": "zum"},
    {"prompt": "''Das Buch gehört ___'' (to me)", "options": ["mich", "mir", "mein", "ich"], "answer": "mir"},
    {"prompt": "Ich komme ___ dem Supermarkt.", "options": ["aus", "mit", "bei", "zu"], "answer": "aus"}
  ]
}', 25, 4),
('a2_m5_l6', 'a2_m5', 'Module Review', 'review', '{
  "summary": "You have mastered the dative case! You know dative articles (dem, der, den), dative pronouns (mir, dir, ihm, ihr), dative verbs (helfen, gefallen, gehören), and dative prepositions (aus, bei, mit, nach, seit, von, zu) with their contractions. This is one of the most important German grammar topics — great work!",
  "key_phrases": ["Ich gebe dem Kind ein Geschenk.", "Das gefällt mir.", "Ich fahre mit dem Bus.", "Er kommt aus der Schweiz."]
}', 10, 5)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- B1 MODULE 1: Media & News (6 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('b1_m1_l1', 'b1_m1', 'Media Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "die Zeitung", "en": "the newspaper", "hint": "TSY-toong", "example": "Ich lese jeden Morgen die Zeitung."},
    {"de": "die Nachricht", "en": "the message/news", "hint": "NAKH-rikht", "example": "Hast du die Nachrichten gesehen?"},
    {"de": "der Artikel", "en": "the article", "hint": "ar-TEE-kel", "example": "Der Artikel ist sehr interessant."},
    {"de": "das Fernsehen", "en": "the television", "hint": "FERN-zay-en", "example": "Im Fernsehen läuft eine Dokumentation."},
    {"de": "das Internet", "en": "the internet", "hint": "IN-ter-net", "example": "Ich suche Informationen im Internet."},
    {"de": "der Journalist", "en": "the journalist", "hint": "zhoor-na-LIST", "example": "Der Journalist schreibt einen Bericht."},
    {"de": "berichten", "en": "to report", "hint": "be-RIKH-ten", "example": "Die Zeitung berichtet über das Event."},
    {"de": "veröffentlichen", "en": "to publish", "hint": "fer-UH-fent-li-khen", "example": "Das Buch wird morgen veröffentlicht."}
  ]
}', 15, 0),
('b1_m1_l2', 'b1_m1', 'Subordinating Conjunctions', 'grammar', '{
  "rule": "Subordinating Conjunctions (weil, dass, ob, wenn)",
  "explanation": "Subordinating conjunctions send the conjugated verb to the END of the clause.\n\nweil = because\ndass = that\nob = whether / if (indirect question)\nwenn = if / when (conditional or recurring)\n\nExamples:\n- Ich bleibe zu Hause (Main clause)\n- weil ich krank bin. (Subordinate clause: verb at the end)\n\nNote the comma before the conjunction!",
  "examples": [
    {"de": "Ich lerne Deutsch, weil ich in Berlin arbeite.", "en": "I learn German because I work in Berlin."},
    {"de": "Ich glaube, dass es morgen regnet.", "en": "I think that it will rain tomorrow."},
    {"de": "Er fragt, ob du Zeit hast.", "en": "He asks if you have time."},
    {"de": "Wenn das Wetter schön ist, gehen wir spazieren.", "en": "If the weather is nice, we go for a walk."}
  ],
  "exercises": [
    {"prompt": "Ich trinke Wasser, ___ ich Durst habe.", "options": ["weil", "dass", "ob", "und"], "answer": "weil"},
    {"prompt": "Ich weiß nicht, ___ er heute kommt.", "options": ["ob", "dass", "weil", "aber"], "answer": "ob"},
    {"prompt": "Sie sagt, ___ das Buch gut ist.", "options": ["dass", "ob", "weil", "wenn"], "answer": "dass"},
    {"prompt": "___ ich müde bin, gehe ich ins Bett.", "options": ["Wenn", "Dass", "Ob", "Weil"], "answer": "Wenn"}
  ]
}', 20, 1),
('b1_m1_l3', 'b1_m1', 'Discussing the News', 'vocabulary', '{
  "words": [
    {"de": "das Ereignis", "en": "the event", "hint": "er-EYEG-nis", "example": "Das war ein wichtiges Ereignis."},
    {"de": "die Politik", "en": "the politics", "hint": "po-li-TEEK", "example": "Ich interessiere mich für Politik."},
    {"de": "die Wirtschaft", "en": "the economy", "hint": "VIRT-shaft", "example": "Die Wirtschaft wächst."},
    {"de": "die Gesellschaft", "en": "the society", "hint": "ge-ZEL-shaft", "example": "Das ist ein Problem in unserer Gesellschaft."},
    {"de": "die Schlagzeile", "en": "the headline", "hint": "SHLAG-tsy-luh", "example": "Die Schlagzeile heute war schockierend."},
    {"de": "das Interview", "en": "the interview", "hint": "IN-ter-vyoo", "example": "Sie gibt ein Interview im Radio."},
    {"de": "die Meinung", "en": "the opinion", "hint": "MY-noong", "example": "Meiner Meinung nach ist das falsch."},
    {"de": "zustimmen", "en": "to agree", "hint": "TSOO-shtim-en", "example": "Ich stimme dir zu."}
  ]
}', 15, 2),
('b1_m1_l4', 'b1_m1', 'The Passive Voice', 'grammar', '{
  "rule": "The Passive Voice (Das Passiv)",
  "explanation": "The passive voice focuses on the ACTION rather than who is performing it.\nMade with: werden + past participle (am Ende).\n\nActive: Der Journalist schreibt den Artikel.\n(The journalist writes the article.)\n\nPassive: Der Artikel WIRD von dem Journalisten GESCHRIEBEN.\n(The article is written by the journalist.)\n\nConjugation of werden (present):\nich werde, du wirst, er/sie/es wird, wir werden, ihr werdet, sie/Sie werden",
  "examples": [
    {"de": "Das Haus wird gebaut.", "en": "The house is being built."},
    {"de": "Die Nachrichten werden um 20 Uhr gesendet.", "en": "The news is broadcast at 8 PM."},
    {"de": "Ich werde oft gefragt.", "en": "I am often asked."},
    {"de": "Das Buch wird veröffentlicht.", "en": "The book is being published."}
  ],
  "exercises": [
    {"prompt": "Die Zeitung ___ jeden Tag gedruckt.", "options": ["wird", "wirst", "werde", "werden"], "answer": "wird"},
    {"prompt": "Die Fenster ___ vom Hausmeister geputzt.", "options": ["werden", "werden wir", "werdet", "wird"], "answer": "werden"},
    {"prompt": "Du ___ ins Büro gerufen.", "options": ["wirst", "wird", "werde", "werden"], "answer": "wirst"},
    {"prompt": "Ich ___ von meiner Chefin gelobt.", "options": ["werde", "wird", "wirst", "wurden"], "answer": "werde"}
  ]
}', 20, 3),
('b1_m1_l5', 'b1_m1', 'Media & News Quiz', 'practice', '{
  "questions": [
    {"prompt": "What sends the verb to the end of the sentence?", "options": ["A subordinating conjunction", "A main conjunction (und/aber)", "A preposition", "An adjective"], "answer": "A subordinating conjunction"},
    {"prompt": "Complete: Ich lese die Zeitung, ___ ich Informationen brauche.", "options": ["weil", "dass", "ob", "und"], "answer": "weil"},
    {"prompt": "How is the passive voice formed in the present tense?", "options": ["werden + Partizip II", "sein + Partizip II", "haben + Partizip II", "werden + Infinitiv"], "answer": "werden + Partizip II"},
    {"prompt": "What does ''die Schlagzeile'' mean?", "options": ["the headline", "the article", "the event", "the journalist"], "answer": "the headline"},
    {"prompt": "Complete: Der Brief ___ heute geschrieben.", "options": ["wird", "wirst", "werde", "werden"], "answer": "wird"}
  ]
}', 25, 4),
('b1_m1_l6', 'b1_m1', 'Module Review', 'review', '{
  "summary": "You have expanded your vocabulary for media, news, and discussing current events. You also learned critical B1 grammar: subordinating conjunctions (weil, dass, ob, wenn) that change word order, and the passive voice (werden + Partizip II) to focus on actions.",
  "key_phrases": ["Meiner Meinung nach...", "Ich stimme dir zu.", "Ich glaube, dass...", "Der Artikel wird geschrieben."]
}', 10, 5)
ON CONFLICT (id) DO NOTHING;


-- ════════════════════════════════════════
-- B1 MODULE 2: Formal Writing (5 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('b1_m2_l1', 'b1_m2', 'Formal Letters & Emails', 'vocabulary', '{
  "words": [
    {"de": "Sehr geehrte Damen und Herren", "en": "Dear Sir/Madam (formal)", "hint": "zehr ge-EHR-tuh DAH-men oont HEH-ren", "example": "Sehr geehrte Damen und Herren, ich schreibe Ihnen..."},
    {"de": "Mit freundlichen Grüßen", "en": "Yours sincerely", "hint": "mit FROIND-li-khen GREW-sen", "example": "Mit freundlichen Grüßen, Max Mustermann."},
    {"de": "die Anrede", "en": "the salutation", "hint": "AHN-ray-duh", "example": "Eine höfliche Anrede ist wichtig."},
    {"de": "der Betreff", "en": "the subject (of an email)", "hint": "be-TREF", "example": "Betreff: Meine Bewerbung."},
    {"de": "die Anlage", "en": "the attachment", "hint": "AHN-lah-guh", "example": "Im Anhang finden Sie die Anlage."},
    {"de": "Zögern Sie nicht, mich zu kontaktieren.", "en": "Do not hesitate to contact me.", "hint": "TSUH-gern zee nikht...", "example": "Bei Fragen zögern Sie nicht, mich zu kontaktieren."},
    {"de": "sich bewerben", "en": "to apply (for a job)", "hint": "zikh be-VER-ben", "example": "Ich bewerbe mich um die Stelle."},
    {"de": "der Lebenslauf", "en": "the resume / CV", "hint": "LAY-bens-lowf", "example": "Anbei sende ich meinen Lebenslauf."}
  ]
}', 15, 0),
('b1_m2_l2', 'b1_m2', 'The Genitive Case', 'grammar', '{
  "rule": "The Genitive Case (Der Genitiv)",
  "explanation": "The Genitive case shows possession (''s'' or ''of'' in English).\n\nArticle changes:\nder/das → des (+ s/es on the noun)\ndie → der\ndie (plural) → der\n\nExamples:\n- das Auto des Vaters (the father''s car / the car of the father)\n- das Buch der Lehrerin (the teacher''s book / the book of the teacher)\n- das Spielzeug des Kindes (the child''s toy)\n- die Fragen der Schüler (the questions of the students)",
  "examples": [
    {"de": "Das ist der Schreibtisch des Chefs.", "en": "This is the boss''s desk."},
    {"de": "Ich lese den Bericht der Kollegin.", "en": "I am reading the colleague''s report."},
    {"de": "Die Tür des Büros ist offen.", "en": "The door of the office is open."},
    {"de": "Die Namen der Kunden sind wichtig.", "en": "The names of the customers are important."}
  ],
  "exercises": [
    {"prompt": "Das Auto ___ Lehrers (m) ist blau.", "options": ["des", "der", "dem", "den"], "answer": "des"},
    {"prompt": "Die Tasche ___ Frau (f) ist neu.", "options": ["der", "des", "die", "dem"], "answer": "der"},
    {"prompt": "Die Spielzeuge ___ Kindes (n) sind im Zimmer.", "options": ["des", "der", "dem", "den"], "answer": "des"},
    {"prompt": "Die Namen ___ Kollegen (pl) stehen hier.", "options": ["der", "des", "den", "die"], "answer": "der"}
  ]
}', 20, 1),
('b1_m2_l3', 'b1_m2', 'Expressing Opinions Elaborately', 'grammar', '{
  "rule": "Expressing Opinions and Politeness",
  "explanation": "In formal contexts, we use Konjunktiv II (Subjunctive II) for politeness, and structured phrases for opinions.\n\nPolite requests:\n- Ich hätte gern... (I would like to have...)\n- Ich würde gern... (I would like to...)\n- Könnten Sie mir bitte helfen? (Could you please help me?)\n- Wären Sie so freundlich, ... (Would you be so kind...)\n\nOpinions:\n- Ich bin der Auffassung, dass... (I am of the opinion that...)\n- Aus meiner Sicht... (From my perspective...)\n- Einerseits..., andererseits... (On the one hand... on the other hand...)",
  "examples": [
    {"de": "Könnten Sie mir bitte die Dokumente schicken?", "en": "Could you please send me the documents?"},
    {"de": "Ich würde mich über eine Rückmeldung freuen.", "en": "I would appreciate your feedback."},
    {"de": "Ich bin der Meinung, dass das wichtig ist.", "en": "I am of the opinion that this is important."},
    {"de": "Einerseits ist es teuer, andererseits ist es nötig.", "en": "On the one hand it is expensive, on the other hand it is necessary."}
  ],
  "exercises": [
    {"prompt": "___ Sie bitte das Fenster schließen? (Could)", "options": ["Könnten", "Können", "Würden", "Müssen"], "answer": "Könnten"},
    {"prompt": "Ich ___ gern einen Kaffee. (would have)", "options": ["hätte", "hast", "wäre", "bin"], "answer": "hätte"},
    {"prompt": "___ meiner Sicht ist das eine gute Idee. (From)", "options": ["Aus", "Von", "Bei", "Mit"], "answer": "Aus"},
    {"prompt": "Ich würde mich ___ eine Antwort freuen.", "options": ["über", "auf", "um", "für"], "answer": "über"}
  ]
}', 20, 2),
('b1_m2_l4', 'b1_m2', 'Formal Writing Quiz', 'practice', '{
  "questions": [
    {"prompt": "How do you start a formal email to an unknown group?", "options": ["Hallo Leute,", "Sehr geehrte Damen und Herren,", "Liebe alle,", "Guten Morgen zusammen,"], "answer": "Sehr geehrte Damen und Herren,"},
    {"prompt": "Translate: ''the car of the man'' (using Genitive)", "options": ["das Auto von dem Mann", "das Auto des Mannes", "das Auto der Mann", "das Auto dem Mann"], "answer": "das Auto des Mannes"},
    {"prompt": "What is ''die Anlage'' in an email?", "options": ["the salutation", "the closing", "the subject", "the attachment"], "answer": "the attachment"},
    {"prompt": "How do you say ''Could you please...'' in a polite email?", "options": ["Könnten Sie bitte...", "Können du bitte...", "Müssen Sie...", "Wollen Sie..."], "answer": "Könnten Sie bitte..."},
    {"prompt": "How do you sign off a formal letter in German?", "options": ["Mit besten Grüßen", "Tschüss", "Mit freundlichen Grüßen", "Bis später"], "answer": "Mit freundlichen Grüßen"}
  ]
}', 25, 3),
('b1_m2_l5', 'b1_m2', 'Module Review', 'review', '{
  "summary": "You have learned the essential vocabulary for formal writing, including email etiquette, the genitive case (des/der) to express possession elegantly, and advanced structures using Konjunktiv II for high-politeness requests. You are now prepared for professional communication in German.",
  "key_phrases": ["Sehr geehrte Damen und Herren", "Mit freundlichen Grüßen", "Ich bewerbe mich um die Stelle", "das Büro des Chefs"]
}', 10, 4)
ON CONFLICT (id) DO NOTHING;


-- ════════════════════════════════════════
-- B2 MODULE 1: Academic German (7 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('b2_m1_l1', 'b2_m1', 'Academic Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "die Forschung", "en": "the research", "hint": "FOR-shoong", "example": "Die Forschung ist sehr vielversprechend."},
    {"de": "die Wissenschaft", "en": "the science", "hint": "VIS-en-shaft", "example": "Er arbeitet in der Wissenschaft."},
    {"de": "die hypothesis", "en": "die Hypothese", "hint": "hew-po-TAY-zuh", "example": "Die Hypothese muss bewiesen werden."},
    {"de": "untersuchen", "en": "to investigate / study", "hint": "oon-ter-ZOO-khen", "example": "Wir untersuchen das Phänomen."},
    {"de": "die Erkenntnis", "en": "the finding / realization", "hint": "er-KENT-nis", "example": "Diese neuen Erkenntnisse sind wichtig."},
    {"de": "die Daten (pl.)", "en": "the data", "hint": "DAH-ten", "example": "Die Daten wurden analysiert."},
    {"de": "vergleichen", "en": "to compare", "hint": "fer-GLY-khen", "example": "Man kann diese Ergebnisse nicht vergleichen."},
    {"de": "der Zusammenhang", "en": "the connection / context", "hint": "tsoo-ZAH-men-hang", "example": "In diesem Zusammenhang ist das relevant."}
  ]
}', 15, 0),
('b2_m1_l2', 'b2_m1', 'Relative Clauses', 'grammar', '{
  "rule": "Relative Clauses (Relativsätze)",
  "explanation": "Relative clauses give more information about a noun. They use relative pronouns (der, die, das, etc.) based on the gender and number of the noun, but the CASE depends on the role in the relative clause.\n\nThe verb goes to the END of a relative clause.\n\nNominative: Der Student, der viel lernt, bekommt gute Noten.\n(The student WHO learns a lot...)\n\nAccusative: Die Theorie, die er vorstellt, ist neu.\n(The theory THAT he presents...)\n\nDative: Das Experiment, von dem wir sprechen, ist komplex.\n(The experiment OF WHICH we speak...)",
  "examples": [
    {"de": "Die Professorin, die den Vortrag hält, ist berühmt.", "en": "The professor who gives the lecture is famous."},
    {"de": "Der Artikel, den ich lese, ist schwer.", "en": "The article that I am reading is hard."},
    {"de": "Die Daten, mit denen wir arbeiten, sind veraltet.", "en": "The data with which we are working is outdated."}
  ],
  "exercises": [
    {"prompt": "Der Mann, ___ dort steht, ist mein Kollege.", "options": ["der", "den", "dem", "des"], "answer": "der"},
    {"prompt": "Das Buch, ___ ich lese, ist spannend.", "options": ["das", "dem", "der", "den"], "answer": "das"},
    {"prompt": "Die Frau, ___ ich helfe, ist nett. (helfen = dative)", "options": ["der", "die", "den", "dem"], "answer": "der"},
    {"prompt": "Der Laptop, ___ neu ist, funktioniert gut.", "options": ["der", "das", "den", "dem"], "answer": "der"}
  ]
}', 20, 1),
('b2_m1_l3', 'b2_m1', 'Presenting & Defending arguments', 'vocabulary', '{
  "words": [
    {"de": "einerseits... andererseits...", "en": "on the one hand... on the other hand...", "hint": "EYE-ner-zyts... AHN-deh-rer-zyts", "example": "Einerseits haben wir Daten, andererseits fehlen uns Beweise."},
    {"de": "zusammenfassend lässt sich sagen", "en": "in summary, it can be said", "hint": "tsoo-ZAH-men-fa-send", "example": "Zusammenfassend lässt sich sagen, dass die Studie erfolgreich war."},
    {"de": "das Argument widerlegen", "en": "to refute the argument", "hint": "vee-der-LAY-gen", "example": "Man kann dieses Argument leicht widerlegen."},
    {"de": "verdeutlichen", "en": "to clarify / illustrate", "hint": "fer-DOIT-li-khen", "example": "Das Beispiel verdeutlicht das Problem."},
    {"de": "berücksichtigen", "en": "to take into account", "hint": "be-REWK-sikh-ti-gen", "example": "Wir müssen alle Faktoren berücksichtigen."},
    {"de": "infrage stellen", "en": "to question / put into doubt", "hint": "in-FRAH-guh shtel-en", "example": "Dieses Ergebnis müssen wir infrage stellen."},
    {"de": "folglich", "en": "consequently", "hint": "FOLG-likh", "example": "Die Kosten steigen, folglich müssen wir sparen."},
    {"de": "die Schlussfolgerung", "en": "the conclusion", "hint": "SHLOOS-fol-ge-roong", "example": "Die Schlussfolgerung ist logisch."}
  ]
}', 15, 2),
('b2_m1_l4', 'b2_m1', 'Passive Alternatives', 'grammar', '{
  "rule": "Passive Alternatives (Passiversatzformen)",
  "explanation": "In B2 German, academic writing uses elegant alternatives to the standard passive voice (werden).\n\n1. sein + zu + Infinitiv (can/must be done)\n- Das Problem ist zu lösen. = Das Problem kann/muss gelöst werden.\n(The problem is to be solved.)\n\n2. sich lassen + Infinitiv (can be done)\n- Das Ergebnis lässt sich nicht erklären. = Das Ergebnis kann nicht erklärt werden.\n(The result can be explained.)\n\n3. Adjectives ending in -bar or -lich (can be done)\n- Die Aufgabe ist machbar. = Die Aufgabe kann gemacht werden.\n(The task is doable.)",
  "examples": [
    {"de": "Die Hypothese ist leicht zu beweisen.", "en": "The hypothesis is easy to prove."},
    {"de": "Dieses Phänomen lässt sich beobachten.", "en": "This phenomenon can be observed."},
    {"de": "Die Schrift ist gut lesbar.", "en": "The writing is easily readable."},
    {"de": "Der Test ist morgen durchzuführen.", "en": "The test is to be carried out tomorrow."}
  ],
  "exercises": [
    {"prompt": "Die Texte ___ sich leicht übersetzen. (können übersetzt werden)", "options": ["lassen", "sind", "werden", "haben"], "answer": "lassen"},
    {"prompt": "Das Buch ___ schwer zu lesen. (kann schwer gelesen werden)", "options": ["ist", "lässt", "wird", "kann"], "answer": "ist"},
    {"prompt": "Das Wasser ist ___ (can be drunk).", "options": ["trinkbar", "trinkend", "getrunken", "zu trinken"], "answer": "trinkbar"},
    {"prompt": "Der Fehler ___ zu korrigieren. (muss...werden)", "options": ["ist", "lässt", "wird", "hat"], "answer": "ist"}
  ]
}', 20, 3),
('b2_m1_l5', 'b2_m1', 'Participles as Adjectives', 'grammar', '{
  "rule": "Participles as Adjectives (Partizipialattribute)",
  "explanation": "In high-level German, clauses are compressed into adjective phrases before a noun.\n\nPartizip I (Present action, active):\n- das weinende Kind (the crying child) = das Kind, das weint\n\nPartizip II (Completed action, passive):\n- das reparierte Auto (the repaired car) = das Auto, das repariert wurde\n\nExtended Attributes (Partizipialkonstruktionen) put lots of info BEFORE the noun:\n- Die vom Professor gestern erklärte Theorie...\n(The theory explained by the professor yesterday...)",
  "examples": [
    {"de": "Der sprechende Vogel ist laut.", "en": "The talking bird is loud."},
    {"de": "Das gelesene Buch liegt auf dem Tisch.", "en": "The read book lies on the table."},
    {"de": "Der schnell wachsende Markt bietet Chancen.", "en": "The rapidly growing market offers opportunities."},
    {"de": "Das von den Forschern untersuchte Virus...", "en": "The virus investigated by the researchers..."}
  ],
  "exercises": [
    {"prompt": "Ein ___ Hund beißt nicht. (barking)", "options": ["bellender", "gebellter", "bellt", "bellen"], "answer": "bellender"},
    {"prompt": "Die ___ E-Mail war wichtig. (received)", "options": ["erhaltene", "erhaltende", "erhält", "erhalten"], "answer": "erhaltene"},
    {"prompt": "Das ___ Wasser ist heiß. (boiling)", "options": ["kochende", "gekochte", "kocht", "kochen"], "answer": "kochende"},
    {"prompt": "Das frisch ___ Brot riecht gut. (baked)", "options": ["gebackene", "backende", "backt", "backen"], "answer": "gebackene"}
  ]
}', 20, 4),
('b2_m1_l6', 'b2_m1', 'Academic German Quiz', 'practice', '{
  "questions": [
    {"prompt": "Complete with relative pronoun: Der Artikel, ___ ich lese, ist interessant. (Accusative)", "options": ["den", "der", "das", "dem"], "answer": "den"},
    {"prompt": "Translate: ''This can be explained'' using ''sich lassen''.", "options": ["Das lässt sich erklären.", "Das wird erklärt sein.", "Das ist sich erklären.", "Das ist erklärbar."], "answer": "Das lässt sich erklären."},
    {"prompt": "What does ''zusammenfassend lässt sich sagen'' mean?", "options": ["in summary it can be said", "the conclusion is wrong", "let me explain briefly", "the truth is clear"], "answer": "in summary it can be said"},
    {"prompt": "Which means ''the recently studied data'' using an extended participle?", "options": ["die kürzlich untersuchten Daten", "die Daten untersuchten kürzlich", "die Daten, die untersuchten", "die kürzliche studieren Daten"], "answer": "die kürzlich untersuchten Daten"},
    {"prompt": "What does ''die Erkenntnis'' mean?", "options": ["the finding", "the experiment", "the test", "the university"], "answer": "the finding"}
  ]
}', 25, 5),
('b2_m1_l7', 'b2_m1', 'Module Review', 'review', '{
  "summary": "You have entered B2! You learned powerful academic vocabulary, complex syntax like relative clauses, passive alternatives (sein zu, sich lassen, -bar), and how to compress sentences using participle constructions (Partizip I & II attributively). Your written and spoken German is becoming highly sophisticated.",
  "key_phrases": ["Zusammenfassend lässt sich sagen...", "Die Hypothese lässt sich belegen.", "Die untersuchten Daten zeigen..."]
}', 10, 6)
ON CONFLICT (id) DO NOTHING;

-- ════════════════════════════════════════
-- B2 MODULE 2: Advanced Literature (5 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('b2_m2_l1', 'b2_m2', 'Literature Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "der Roman", "en": "the novel", "hint": "ro-MAHN", "example": "Dieser Roman ist ein Meisterwerk."},
    {"de": "die Handlung", "en": "the plot", "hint": "HAND-loong", "example": "Die Handlung ist sehr spannend."},
    {"de": "der Autor / die Autorin", "en": "the author", "hint": "OW-tor", "example": "Der bekannte Autor schreibt ein neues Buch."},
    {"de": "die Hauptfigur", "en": "the main character", "hint": "HOWPT-fi-goor", "example": "Die Hauptfigur ist ein Detektiv."},
    {"de": "das Kapitel", "en": "the chapter", "hint": "ka-PEE-tel", "example": "Ich habe das erste Kapitel beendet."},
    {"de": "die Spannung", "en": "the suspense/tension", "hint": "SHPAH-noong", "example": "Das Buch baut viel Spannung auf."},
    {"de": "der Verlag", "en": "the publisher", "hint": "fer-LAHG", "example": "Der Verlag hat das Manuskript akzeptiert."},
    {"de": "die literarische Epoche", "en": "the literary period", "hint": "li-teh-RAH-ri-shuh e-POH-khuh", "example": "Die Romantik ist eine wichtige Epoche."}
  ]
}', 15, 0),
('b2_m2_l2', 'b2_m2', 'Reported Speech (Konjunktiv I)', 'grammar', '{
  "rule": "Reported Speech with Konjunktiv I",
  "explanation": "To report what someone else said neutrally (without claiming it is true), we use Konjunktiv I (Subjunctive I).\n\nForm:\nTake the infinitive stem and add Konjunktiv endings: -e, -est, -e, -en, -et, -en.\n\nIrregular verb ''sein'': ich sei, du seiest, er/sie/es SEI, wir seien, ihr seiet, sie seien.\n\nExamples:\nDirect: Der Autor sagt: „Das Buch ist fertig.“\nReported: Der Autor sagt, das Buch SEI fertig. (Or: dass das Buch fertig SEI.)\n\nDirect: Sie behauptet: „Ich habe keine Zeit.“\nReported: Sie behauptet, sie HABE keine Zeit.",
  "examples": [
    {"de": "Er sagt, er gehe heute ins Kino.", "en": "He says he is going to the cinema today."},
    {"de": "Der Journalist berichtet, der Fehler sei korrigiert.", "en": "The journalist reports the error has been corrected."},
    {"de": "Sie behaupten, sie wüssten die Antwort.", "en": "They claim they know the answer."}
  ],
  "exercises": [
    {"prompt": "Er sagt, das Buch ___ gut. (is/sei)", "options": ["sei", "ist", "wäre", "bin"], "answer": "sei"},
    {"prompt": "Sie behauptet, sie ___ krank. (has/habe)", "options": ["habe", "hat", "hätte", "haben"], "answer": "habe"},
    {"prompt": "Der Autor berichtet, er ___ das Ende geändert. (has/habe)", "options": ["habe", "hat", "hätte", "habt"], "answer": "habe"},
    {"prompt": "Man sagt, die Hauptfigur ___ sterben. (will/werde)", "options": ["werde", "wird", "würde", "werden"], "answer": "werde"}
  ]
}', 20, 1),
('b2_m2_l3', 'b2_m3', 'Analyzing Texts', 'vocabulary', '{
  "words": [
    {"de": "interpretieren", "en": "to interpret", "hint": "in-ter-pre-TEE-ren", "example": "Man kann das Gedicht auf zwei Arten interpretieren."},
    {"de": "die Perspektive", "en": "the perspective", "hint": "per-spek-TEE-vuh", "example": "Aus dieser Perspektive macht es mehr Sinn."},
    {"de": "das Symbol", "en": "the symbol", "hint": "zim-BOHL", "example": "Das Wasser ist ein Symbol für das Leben."},
    {"de": "kritisieren", "en": "to criticize", "hint": "kri-ti-ZEE-ren", "example": "Die Gesellschaft wird im Text stark kritisiert."},
    {"de": "das Motiv", "en": "the motif (theme)", "hint": "mo-TEEF", "example": "Das Motiv der Rache zieht sich durch den Roman."},
    {"de": "der Tonfall", "en": "the tone", "hint": "TOHN-fal", "example": "Der Tonfall des Autors ist sarkastisch."},
    {"de": "schildern", "en": "to depict/narrate", "hint": "SHIL-dern", "example": "Der Autor schildert die Szene sehr detailliert."},
    {"de": "die Metapher", "en": "the metaphor", "hint": "meh-TAH-fer", "example": "Er benutzt eine schöne Metapher."}
  ]
}', 15, 2),
('b2_m2_l4', 'b2_m2', 'Advanced Literature Quiz', 'practice', '{
  "questions": [
    {"prompt": "Complete with Konjunktiv I: Er sagt, er ___ (sein) glücklich.", "options": ["sei", "ist", "wäre", "seien"], "answer": "sei"},
    {"prompt": "What does ''die Handlung'' mean in literature?", "options": ["the action", "the plot", "the hand", "the publisher"], "answer": "the plot"},
    {"prompt": "Which word translates to ''the main character''?", "options": ["die Hauptfigur", "der Held", "das Original", "das Kapitel"], "answer": "die Hauptfigur"},
    {"prompt": "Complete with Konjunktiv I: Sie berichtet, sie ___ (haben) einen neuen Job.", "options": ["habe", "hat", "hätte", "haben"], "answer": "habe"},
    {"prompt": "What is a ''Metapher''?", "options": ["A metaphor", "A meter", "A method", "A mystery"], "answer": "A metaphor"}
  ]
}', 25, 3),
('b2_m2_l5', 'b2_m2', 'Module Review', 'review', '{
  "summary": "This module introduced you to discussing literature at an advanced level. You learned vocabulary for analyzing novels, plots, and symbols. Most importantly, you learned Konjunktiv I, which is heavily used in German news and literature to report what people say without quoting them directly.",
  "key_phrases": ["Der Roman schildert...", "Er sagt, das Buch sei spannend.", "Das Symbol wird oft interpretiert."]
}', 10, 4)
ON CONFLICT (id) DO NOTHING;


-- ════════════════════════════════════════
-- B2 MODULE 3: Professional Life (6 lessons)
-- ════════════════════════════════════════

INSERT INTO public.lessons (id, module_id, title, type, content, xp_reward, sort_order) VALUES
('b2_m3_l1', 'b2_m3', 'Business Vocabulary', 'vocabulary', '{
  "words": [
    {"de": "das Unternehmen", "en": "the enterprise/company", "hint": "oon-ter-NAY-men", "example": "Das Unternehmen wird expandieren."},
    {"de": "der Vertrag", "en": "the contract", "hint": "fer-TRAHG", "example": "Wir müssen den Vertrag unterschreiben."},
    {"de": "die Abteilung", "en": "the department", "hint": "ap-TY-loong", "example": "Er leitet die Marketing-Abteilung."},
    {"de": "die Konkurrenz", "en": "the competition", "hint": "kon-koo-RENTS", "example": "Die Konkurrenz schläft nicht."},
    {"de": "der Umsatz", "en": "the revenue/turnover", "hint": "OOM-zats", "example": "Unser Umsatz ist dieses Jahr gestiegen."},
    {"de": "investieren", "en": "to invest", "hint": "in-ves-TEE-ren", "example": "Wir investieren in neue Technologien."},
    {"de": "die Beförderung", "en": "the promotion", "hint": "be-FUR-de-roong", "example": "Herzlichen Glückwunsch zur Beförderung!"},
    {"de": "der Gewinn", "en": "the profit", "hint": "ge-VIN", "example": "Der Gewinn war überraschend hoch."}
  ]
}', 15, 0),
('b2_m3_l2', 'b2_m3', 'The N-Declension', 'grammar', '{
  "rule": "N-Deklination (Weak Masculine Nouns)",
  "explanation": "Certain masculine nouns (usually ending in -e or representing people/animals) take an ''-(e)n'' ending in ALL cases EXCEPT the nominative singular.\n\nDer Name, der Kollege, der Junge, der Kunde, der Präsident, der Student, der Herr (special: Herr takes -n in sing, -en in pl).\n\nNominative: Der Kollege ist nett.\nAccusative: Ich sehe DEN Kollegen.\nDative: Ich helfe DEM Kollegen.\nGenitive: Das Büro DES Kollegen ist groß.",
  "examples": [
    {"de": "Ich spreche mit dem Präsidenten.", "en": "I am speaking with the president (Dative)."},
    {"de": "Wir haben einen neuen Kunden.", "en": "We have a new customer (Accusative)."},
    {"de": "Geben Sie das dem Herrn an der Rezeption.", "en": "Give this to the gentleman at reception (Dative)."}
  ],
  "exercises": [
    {"prompt": "Ich kenne den neuen ___ (Kollege) nicht.", "options": ["Kollegen", "Kollege", "Kolleges", "Kollegem"], "answer": "Kollegen"},
    {"prompt": "Das ist das Auto des ___ (Kunde).", "options": ["Kunden", "Kunde", "Kundes", "Kundem"], "answer": "Kunden"},
    {"prompt": "Ich helfe dem ___ (Student).", "options": ["Studenten", "Student", "Students", "Studentem"], "answer": "Studenten"},
    {"prompt": "Haben Sie den ___ (Name) notiert?", "options": ["Namen", "Name", "Names", "Namens"], "answer": "Namen"}
  ]
}', 20, 1),
('b2_m3_l3', 'b2_m3', 'Meetings & Negotiations', 'vocabulary', '{
  "words": [
    {"de": "verhandeln", "en": "to negotiate", "hint": "fer-HAN-deln", "example": "Wir müssen über den Preis verhandeln."},
    {"de": "der Kompromiss", "en": "the compromise", "hint": "kom-pro-MISS", "example": "Lassen Sie uns einen Kompromiss finden."},
    {"de": "zuständig sein", "en": "to be responsible (for)", "hint": "TSOO-shten-dig zyn", "example": "Ich bin für dieses Projekt zuständig."},
    {"de": "übereinstimmen", "en": "to agree / correspond", "hint": "ew-ber-EYN-shtim-en", "example": "Unsere Zahlen stimmen nicht überein."},
    {"de": "der Antrag", "en": "the proposal/application", "hint": "AHN-trahg", "example": "Der Antrag wurde genehmigt."},
    {"de": "die Agenda", "en": "the agenda", "hint": "a-GEN-da", "example": "Was steht heute auf der Agenda?"},
    {"de": "überzeugen", "en": "to convince", "hint": "ew-ber-TSOI-gen", "example": "Wir müssen den Kunden überzeugen."},
    {"de": "der Fortschritt", "en": "the progress", "hint": "FORT-shrit", "example": "Wir machen guten Fortschritt."}
  ]
}', 15, 2),
('b2_m3_l4', 'b2_m3', 'Prepositional Adverbs', 'grammar', '{
  "rule": "Prepositional Adverbs (da-words and wo-words)",
  "explanation": "To avoid repeating whole ideas, German uses da-words (for statements) and wo-words (for questions).\n\nda + preposition = about IT, for IT, with IT (not for people!)\nwo + preposition = WHAT about, WHAT for, WITH what\n*Add ''r'' if the preposition starts with a vowel (darauf, worüber).\n\nExamples:\n- Wartest du auf den Zug? -> Ja, ich warte DARAUF. (Yes, I wait for it.)\n- Wofür interessierst du dich? -> Ich interessiere mich FÜR das Projekt.\n- Hast du DAMIT ein Problem? -> Do you have a problem WITH THAT?\n\nIf asking about people: Auf WEN wartest du? (Whom do you wait for?)",
  "examples": [
    {"de": "Worüber sprecht ihr?", "en": "What are you talking about? (über was)"},
    {"de": "Wir sprechen darüber.", "en": "We are talking about it."},
    {"de": "Womit fährst du?", "en": "What are you traveling with?"},
    {"de": "Damit bin ich nicht einverstanden.", "en": "I don''t agree with that."}
  ],
  "exercises": [
    {"prompt": "___ denkst du? (What are you thinking about? - an + etwas)", "options": ["Woran", "Daran", "Worüber", "Womit"], "answer": "Woran"},
    {"prompt": "Ich interessiere mich nicht ___. (for it - für + etwas)", "options": ["dafür", "darüber", "davon", "damit"], "answer": "dafür"},
    {"prompt": "___ ärgerst du dich? (What are you angry about? - über + etwas)", "options": ["Worüber", "Woran", "Wofür", "Womit"], "answer": "Worüber"},
    {"prompt": "Ich habe ___ nichts zu tun. (nothing to do WITH THAT - mit + etwas)", "options": ["damit", "dafür", "davon", "darauf"], "answer": "damit"}
  ]
}', 20, 3),
('b2_m3_l5', 'b2_m3', 'Professional Life Quiz', 'practice', '{
  "questions": [
    {"prompt": "Translate using N-Declension: Ich kenne den __ (Kollege) nicht.", "options": ["Kollegen", "Kollege", "Kolleges", "Kollegenm"], "answer": "Kollegen"},
    {"prompt": "What does ''Wir müssen verhandeln'' mean?", "options": ["We must negotiate", "We must invest", "We must sign", "We must arrive"], "answer": "We must negotiate"},
    {"prompt": "How do you ask ''What are you waiting for?'' (warten auf)", "options": ["Worauf wartest du?", "Auf was wartest du?", "Darauf wartest du?", "Wofür wartest du?"], "answer": "Worauf wartest du?"},
    {"prompt": "How do you say ''I agree with that'' (einverstanden sein mit)", "options": ["Ich bin damit einverstanden.", "Ich bin mit das einverstanden.", "Ich bin womit einverstanden.", "Ich stimme dafür ein."], "answer": "Ich bin damit einverstanden."},
    {"prompt": "What is ''der Vertrag''?", "options": ["the contract", "the meeting", "the revenue", "the promotion"], "answer": "the contract"}
  ]
}', 25, 4),
('b2_m3_l6', 'b2_m3', 'Module Review', 'review', '{
  "summary": "You are now fully equipped for the German workplace. You learned crucial verbs for meetings and negotiations, how to deploy prepositional adverbs (da-words and wo-words) like a native to speak efficiently, and the N-declension rules for masculine weak nouns.",
  "key_phrases": ["Wir müssen über den Preis verhandeln.", "Ich bin damit nicht einverstanden.", "Ist der Kollege dafür zuständig?"]
}', 10, 5)
ON CONFLICT (id) DO NOTHING;
