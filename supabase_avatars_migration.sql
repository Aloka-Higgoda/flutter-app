-- ============================================
-- NovaLingua: Avatars Bucket Migration
-- Run this in Supabase SQL Editor
-- ============================================

-- 1. Create a public storage bucket named "avatars"
INSERT INTO storage.buckets (id, name, public) 
VALUES ('avatars', 'avatars', true)
ON CONFLICT (id) DO NOTHING;

-- 2. Add avatar_url column to profiles if it doesn't exist
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- 3. Set up Storage Policies for the "avatars" bucket

-- Allow public access to all avatars
CREATE POLICY "Public profiles can be viewed by anyone." 
    ON storage.objects FOR SELECT 
    USING (bucket_id = 'avatars');

-- Allow authenticated users to upload their own avatar
CREATE POLICY "Users can upload their own avatar." 
    ON storage.objects FOR INSERT 
    WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);

-- Allow authenticated users to update their own avatar
CREATE POLICY "Users can update their own avatar." 
    ON storage.objects FOR UPDATE 
    USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
