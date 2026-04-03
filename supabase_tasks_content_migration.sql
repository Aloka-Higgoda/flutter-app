-- ============================================
-- NovaLingua: Tasks Content Migration
-- Run this in Supabase SQL Editor AFTER the previous tasks migration
-- ============================================

-- 1. Add `content` column to tasks
ALTER TABLE public.tasks
  ADD COLUMN IF NOT EXISTS content JSONB NOT NULL DEFAULT '{}'::jsonb;

-- 2. Update existing tasks with interactive JSON content

-- T1: A1 Reading Comprehension
UPDATE public.tasks SET content = '{
  "questions": [
    {"prompt": "Read: ''Das Café ist klein, aber sehr schön. Der Kaffee kostet drei Euro.''\\n\\nHow much does the coffee cost?", "options": ["Zwei Euro", "Drei Euro", "Vier Euro", "Fünf Euro"], "answer": "Drei Euro"},
    {"prompt": "Read: ''Ich trinke Tee und Maria isst Kuchen.''\\n\\nWhat does Maria do?", "options": ["She drinks tea.", "She drinks coffee.", "She eats cake.", "She bakes a cake."], "answer": "She eats cake."}
  ]
}' WHERE id = 't_read_1';

-- T2: Menu Reading
UPDATE public.tasks SET content = '{
  "questions": [
    {"prompt": "On a German menu, what are ''Pommes frites''?", "options": ["French Fries", "Fried Apples", "Potato Salad", "Fried Fish"], "answer": "French Fries"},
    {"prompt": "Which of these is a beverage?", "options": ["Hähnchen", "Apfelsaft", "Kartoffeln", "Käse"], "answer": "Apfelsaft"}
  ]
}' WHERE id = 't_read_2';

-- T3: News Skimming
UPDATE public.tasks SET content = '{
  "questions": [
    {"prompt": "Headline: ''Zugstreik in Berlin: Keine S-Bahnen heute.''\\nWhat is happening?", "options": ["Buses are late.", "Trains are striking.", "New train station opens.", "Free tickets today."], "answer": "Trains are striking."}
  ]
}' WHERE id = 't_read_3';

-- T4: Essential Shopping (Vocabulary)
UPDATE public.tasks SET content = '{
  "words": [
    {"de": "der Supermarkt", "en": "the supermarket", "hint": "ZOO-per-markt", "example": "Ich gehe in den Supermarkt."},
    {"de": "das Brot", "en": "the bread", "hint": "BROHT", "example": "Ich kaufe Brot."},
    {"de": "die Milch", "en": "the milk", "hint": "MILKH", "example": "Wo ist die Milch?"},
    {"de": "kaufen", "en": "to buy", "hint": "KOW-fen", "example": "Was möchtest du kaufen?"}
  ]
}' WHERE id = 't_vocab_1';

-- T5: Colors & Clothing (Vocabulary)
UPDATE public.tasks SET content = '{
  "words": [
    {"de": "das Hemd", "en": "the shirt", "hint": "HEMT", "example": "Das Hemd ist blau."},
    {"de": "die Hose", "en": "the pants", "hint": "HO-zuh", "example": "Die Hose ist neu."},
    {"de": "rot", "en": "red", "hint": "ROHT", "example": "Er trägt einen roten Pullover."},
    {"de": "schwarz", "en": "black", "hint": "SHVARTS", "example": "Die Schuhe sind schwarz."}
  ]
}' WHERE id = 't_vocab_2';

-- T6: Verbs of Motion (Vocabulary)
UPDATE public.tasks SET content = '{
  "words": [
    {"de": "gehen", "en": "to go / walk", "hint": "GAY-en", "example": "Wir gehen in den Park."},
    {"de": "laufen", "en": "to run", "hint": "LOW-fen", "example": "Er läuft sehr schnell."},
    {"de": "fahren", "en": "to drive", "hint": "FAH-ren", "example": "Ich fahre mit dem Auto."},
    {"de": "fliegen", "en": "to fly", "hint": "FLEE-gen", "example": "Sie fliegen nach Berlin."}
  ]
}' WHERE id = 't_vocab_3';

-- T7: Nominative vs Accusative (Grammar)
UPDATE public.tasks SET content = '{
  "rule": "Nominative vs. Accusative",
  "explanation": "In German, the subject is in the Nominative case (der, die, das, die), and the direct object is in the Accusative case (den, die, das, die).",
  "examples": [
    {"de": "Der Hund bellt. (Nominative)", "en": "The dog barks."},
    {"de": "Ich sehe den Hund. (Accusative)", "en": "I see the dog."}
  ],
  "exercises": [
    {"prompt": "Ich habe ___ Stift. (der Stift)", "options": ["der", "den", "dem", "das"], "answer": "den"},
    {"prompt": "___ Mann trinkt Kaffee. (der Mann)", "options": ["Der", "Den", "Dem", "Das"], "answer": "Der"}
  ]
}' WHERE id = 't_gram_1';

-- T8: Dative Prepositions (Grammar)
UPDATE public.tasks SET content = '{
  "rule": "Dative Prepositions",
  "explanation": "These prepositions always take the Dative case: aus, bei, mit, nach, seit, von, zu.",
  "examples": [
    {"de": "Ich fahre mit dem Zug.", "en": "I travel by train."}
  ],
  "exercises": [
    {"prompt": "Er kommt ___ der Türkei. (die Türkei)", "options": ["aus", "von", "mit", "bei"], "answer": "aus"},
    {"prompt": "Ich spreche mit ___ Arzt. (der Arzt)", "options": ["der", "den", "dem", "das"], "answer": "dem"}
  ]
}' WHERE id = 't_gram_2';

-- T9: Modal Verbs usage (Grammar)
UPDATE public.tasks SET content = '{
  "rule": "Modal Verbs",
  "explanation": "Modal verbs (können, müssen, dürfen) push the main verb to the end of the sentence in its infinitive form.",
  "examples": [
    {"de": "Ich muss heute arbeiten.", "en": "I must work today."}
  ],
  "exercises": [
    {"prompt": "Hier darf man nicht ___.", "options": ["parken", "parkt", "geparkt", "geparken"], "answer": "parken"},
    {"prompt": "___ du Deutsch sprechen?", "options": ["Kann", "Kannst", "Können", "Könnt"], "answer": "Kannst"}
  ]
}' WHERE id = 't_gram_3';

-- T10: Formal Email Intro (Writing as multiple choice)
UPDATE public.tasks SET content = '{
  "questions": [
    {"prompt": "Which greeting is the most formal in an email to a company?", "options": ["Hallo Leute,", "Sehr geehrte Damen und Herren,", "Lieber Herr,", "Guten Morgen!"], "answer": "Sehr geehrte Damen und Herren,"},
    {"prompt": "How do you politely end a formal email?", "options": ["Tschüss", "Bis bald", "Mit freundlichen Grüßen", "Dein Freund"], "answer": "Mit freundlichen Grüßen"}
  ]
}' WHERE id = 't_write_1';

-- T11: Short Biography (Writing as multiple choice)
UPDATE public.tasks SET content = '{
  "questions": [
    {"prompt": "What is the correct way to say ''I like to play basketball''?", "options": ["Ich spiele gern Basketball.", "Ich gern spiele Basketball.", "Spiele ich gern Basketball.", "Basketball ich spiele gern."], "answer": "Ich spiele gern Basketball."},
    {"prompt": "Translate: ''My hobbies are reading and swimming.''", "options": ["Meine Hobbys ist lesen und schwimmen.", "Meine Hobbys sind Lesen und Schwimmen.", "Ich hobby lesen und schwimmen.", "Hobbys meine sind lesen und schwimmen."], "answer": "Meine Hobbys sind Lesen und Schwimmen."}
  ]
}' WHERE id = 't_write_2';

-- T12: Describing a Picture (Writing as multiple choice)
UPDATE public.tasks SET content = '{
  "questions": [
    {"prompt": "Look at a dog under the table. How do you say ''The dog is under the table''?", "options": ["Der Hund ist auf dem Tisch.", "Der Hund ist unter dem Tisch.", "Der Hund ist über den Tisch.", "Der Hund ist in der Tisch."], "answer": "Der Hund ist unter dem Tisch."}
  ]
}' WHERE id = 't_write_3';
