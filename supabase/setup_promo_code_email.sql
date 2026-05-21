-- Run this script in the Supabase SQL Editor to add the creator_email column
-- This allows promo codes to be associated with an email address for notifications

ALTER TABLE public.promo_codes 
ADD COLUMN IF NOT EXISTS creator_email text;
