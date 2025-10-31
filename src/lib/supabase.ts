import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export type Tool = {
  id: string;
  name: string;
  description: string;
  image_url: string;
  link: string;
  category: string;
  created_by: string | null;
  created_at: string;
  updated_at: string;
  is_active: boolean;
};

export const TOOL_CATEGORIES = [
  'Images AI',
  'Sound',
  'Videos and Montage AI',
  'Marketing',
  'Development',
  'Design',
  'SEO',
  'Social Media',
  'Other Tools'
] as const;

export type ToolCategory = typeof TOOL_CATEGORIES[number];
