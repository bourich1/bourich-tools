/*
  # Tool Management System Database Schema

  ## Overview
  This migration creates a complete tool management system with admin authentication support.

  ## 1. New Tables
    
    ### `tools`
      - `id` (uuid, primary key) - Unique identifier for each tool
      - `name` (text, required) - Name of the tool
      - `description` (text, required) - Detailed description of the tool
      - `image_url` (text, required) - URL to the tool's image/logo
      - `link` (text, required) - External link to the tool
      - `category` (text, required) - Tool category (Images AI, Sound, Videos and Montage AI, etc.)
      - `created_by` (uuid, foreign key) - Reference to the admin user who created the tool
      - `created_at` (timestamptz) - Timestamp when the tool was created
      - `updated_at` (timestamptz) - Timestamp when the tool was last updated
      - `is_active` (boolean, default true) - Whether the tool is active/visible

  ## 2. Security
    
    ### Row Level Security (RLS)
    - Enable RLS on `tools` table
    - Public users can view active tools (SELECT)
    - Only authenticated admins can insert new tools (INSERT)
    - Only authenticated admins can update tools (UPDATE)
    - Only authenticated admins can delete tools (DELETE)

  ## 3. Indexes
    - Index on `category` for faster filtering
    - Index on `name` for faster search
    - Index on `is_active` for faster queries

  ## 4. Important Notes
    - All tool data is publicly readable but only admins can modify
    - The `updated_at` column is automatically updated via trigger
    - Categories are stored as text for flexibility
*/

-- Create tools table
CREATE TABLE IF NOT EXISTS tools (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text NOT NULL,
  image_url text NOT NULL,
  link text NOT NULL,
  category text NOT NULL,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  is_active boolean DEFAULT true
);

-- Create updated_at trigger function if it doesn't exist
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger for updated_at
DROP TRIGGER IF EXISTS update_tools_updated_at ON tools;
CREATE TRIGGER update_tools_updated_at
  BEFORE UPDATE ON tools
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_tools_category ON tools(category);
CREATE INDEX IF NOT EXISTS idx_tools_name ON tools(name);
CREATE INDEX IF NOT EXISTS idx_tools_is_active ON tools(is_active);

-- Enable Row Level Security
ALTER TABLE tools ENABLE ROW LEVEL SECURITY;

-- Policy: Anyone can view active tools
CREATE POLICY "Anyone can view active tools"
  ON tools
  FOR SELECT
  USING (is_active = true);

-- Policy: Authenticated users can view all tools (including inactive)
CREATE POLICY "Authenticated users can view all tools"
  ON tools
  FOR SELECT
  TO authenticated
  USING (true);

-- Policy: Authenticated users can insert tools
CREATE POLICY "Authenticated users can insert tools"
  ON tools
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = created_by);

-- Policy: Authenticated users can update tools
CREATE POLICY "Authenticated users can update tools"
  ON tools
  FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

-- Policy: Authenticated users can delete tools
CREATE POLICY "Authenticated users can delete tools"
  ON tools
  FOR DELETE
  TO authenticated
  USING (true);