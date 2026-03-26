-- Create databases
CREATE DATABASE user_db;
CREATE DATABASE order_db;
CREATE DATABASE payment_db;

-- Connect to each database and create schemas if needed
\c user_db;
CREATE SCHEMA IF NOT EXISTS public;

\c order_db;
CREATE SCHEMA IF NOT EXISTS public;

\c payment_db;
CREATE SCHEMA IF NOT EXISTS public;
