// scripts/migrate.mjs
// Applies the SQL files in supabase/migrations to your database, in order, once each.
// Run it YOURSELF in your own terminal (never let an AI tool run it or read .env.db.local):
//   npm run db:migrate                 -> structure + security (001-003, 005)
//   npm run db:migrate -- --with-seed  -> also adds demo data (004)
//   npm run db:migrate -- --dry-run    -> only shows what WOULD run
// The connection string comes from DATABASE_URL in .env.db.local. It contains your
// database password. It is NEVER printed and NEVER goes in the app.

import { readFileSync, readdirSync } from 'node:fs'
import { join, dirname } from 'node:path'
import { fileURLToPath } from 'node:url'
import { createInterface } from 'node:readline/promises'
import pg from 'pg'

const here = dirname(fileURLToPath(import.meta.url))
const dir = join(here, '..', 'supabase', 'migrations')

const args = process.argv.slice(2)
const withSeed = args.includes('--with-seed')
const dryRun = args.includes('--dry-run')

const url = process.env.DATABASE_URL
if (!url) {
  console.error('DATABASE_URL is missing. Paste your connection string after DATABASE_URL= in .env.db.local')
  process.exit(1)
}

// Show only the host so you can confirm the target. Never print the password.
let host = 'unknown host'
try { host = new URL(url).host.split('@').pop() } catch { /* ignore */ }

const files = readdirSync(dir).filter(f => f.endsWith('.sql')).sort()

// Supabase needs SSL. rejectUnauthorized:false encrypts the connection but does not
// verify the server certificate. Fine for setup; tighten later with Supabase's CA file.
const client = new pg.Client({ connectionString: url, ssl: { rejectUnauthorized: false } })

try {
  await client.connect()

  // Bookkeeping lives in its own schema so it is not exposed through the public API.
  await client.query('create schema if not exists private_meta')
  await client.query(`
    create table if not exists private_meta.applied_migrations (
      filename text primary key,
      applied_at timestamptz not null default now()
    )`)

  const { rows } = await client.query('select filename from private_meta.applied_migrations')
  const done = new Set(rows.map(r => r.filename))
  const pending = files.filter(f => !done.has(f) && (withSeed || !f.includes('seed')))

  if (pending.length === 0) {
    console.log('Nothing to apply. Database is up to date.')
  } else {
    console.log(`Target database host: ${host}`)
    console.log('Will apply, in order:')
    pending.forEach(f => console.log('  -', f))

    if (dryRun) {
      console.log('Dry run only. Nothing was changed.')
    } else {
      const rl = createInterface({ input: process.stdin, output: process.stdout })
      const answer = await rl.question('Type YES to continue: ')
      rl.close()
      if (answer.trim() !== 'YES') {
        console.log('Cancelled. Nothing was changed.')
      } else {
        for (const f of pending) {
          const sql = readFileSync(join(dir, f), 'utf8')
          try {
            await client.query('begin')   // each file is all-or-nothing
            await client.query(sql)
            await client.query(
              'insert into private_meta.applied_migrations (filename) values ($1)', [f])
            await client.query('commit')
            console.log('applied ', f)
          } catch (err) {
            await client.query('rollback')
            console.error('FAILED  ', f, '-', err.message)
            process.exitCode = 1
            break
          }
        }
      }
    }
  }
} catch (err) {
  console.error('Could not connect or run:', err.message)
  process.exitCode = 1
} finally {
  await client.end().catch(() => {})
}
