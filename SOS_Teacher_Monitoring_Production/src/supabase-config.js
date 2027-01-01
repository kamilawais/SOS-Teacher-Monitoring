// Supabase public browser settings. Set these in .env.local for local development
// and in Vercel Project Settings -> Environment Variables for deployment.
// Never use a service_role key in this browser application.
export const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL || '';
export const SUPABASE_ANON_KEY = import.meta.env.VITE_SUPABASE_ANON_KEY || '';
export const ADMIN_EMAIL = import.meta.env.VITE_ADMIN_EMAIL || '';
export const isSupabaseConfigured = Boolean(SUPABASE_URL && SUPABASE_ANON_KEY && ADMIN_EMAIL);
