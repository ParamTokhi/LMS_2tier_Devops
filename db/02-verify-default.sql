-- This file is added to avoid verification step when a new user tries to sign up.
-- When a new user is added without a verify value, set it to 1 (verified).

USE lms;
ALTER TABLE users ALTER COLUMN verify SET DEFAULT 1;