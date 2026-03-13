-- Initialize database
CREATE DATABASE IF NOT EXISTS devops_app;

-- Create user if not exists (PostgreSQL syntax)
DO
$do$
BEGIN
   IF NOT EXISTS (
      SELECT FROM pg_catalog.pg_roles
      WHERE  rolname = 'app_user') THEN

      CREATE ROLE app_user LOGIN PASSWORD 'app_password';
   END IF;
END
$do$;

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE devops_app TO app_user;