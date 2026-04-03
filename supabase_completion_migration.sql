-- ============================================
-- NovaLingua: Course Completion Tracking
-- Run this in Supabase SQL Editor to add
-- enrollment/completion timestamps
-- ============================================

-- Add timestamp columns to track course duration
ALTER TABLE public.user_courses
  ADD COLUMN IF NOT EXISTS enrolled_at TIMESTAMPTZ DEFAULT now();

ALTER TABLE public.user_courses
  ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ;

-- Backfill existing enrollments with current timestamp
UPDATE public.user_courses
  SET enrolled_at = now()
  WHERE enrolled_at IS NULL;
