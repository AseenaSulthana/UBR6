-- Add missing columns for soft delete functionality
-- Run this script on your database to fix the project deletion issue

USE unbound3d_platform; -- Replace with your actual database name

-- Add the missing columns to projects table
ALTER TABLE projects 
ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
ADD COLUMN deleted_at TIMESTAMP NULL;

-- Create index for better performance on deleted projects queries
CREATE INDEX idx_projects_is_deleted ON projects(is_deleted);
CREATE INDEX idx_projects_deleted_at ON projects(deleted_at);

-- Optional: Update any existing "deleted" projects if you have them
-- UPDATE projects SET is_deleted = 1, deleted_at = updated_at WHERE status = 'deleted';

SELECT 'Database schema updated successfully! Projects table now has is_deleted and deleted_at columns.' as message;
