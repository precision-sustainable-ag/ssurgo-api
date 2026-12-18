import dotenv from 'dotenv';
import { Pool } from 'pg';

dotenv.config({ override: true });

const pool = new Pool({
  user: process.env.USER,
  password: process.env.PASSWORD,
  host: process.env.HOST,
  database: process.env.DATABASE,
  port: process.env.PORT,
  // options: `-c search_path=${process.env.DB_SCHEMA || 'public'},public`,
  options: `-c search_path=ssurgo2026,public`,
  ssl: {
    rejectUnauthorized: false,
  },
});

console.log((await pool.query('SHOW search_path')).rows);

export { pool };
