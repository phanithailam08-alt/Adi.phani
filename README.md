# WorkTrack — Staff & Payment Manager

Mobile-friendly business website for tracking each worker's daily amount due, amount received, total pending balance, and payment history.

## How the worker ledger works

For each daily entry, select a worker and enter:
- **New amount due today** — new amount the worker owes for the day's work.
- **Amount received today** — money received from that worker today.
- Date and optional note.

The website calculates each worker's outstanding balance as:

`Pending = Sum of all amount due - Sum of all amount received`

Example: amount due ₹30,000 and amount received ₹25,000 = ₹5,000 pending. On a later day, enter a further receipt of ₹2,000; the pending balance becomes ₹3,000.

## Setup

1. Install Node.js 20 or later.
2. Create a free project at https://supabase.com.
3. In Supabase Dashboard → SQL Editor, run the complete `supabase/schema.sql` file.
4. In Supabase Project Settings → API, copy the Project URL and publishable/anon key.
5. Create `.env` in this folder:

   ```env
   VITE_SUPABASE_URL=https://YOUR-PROJECT.supabase.co
   VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
   ```

6. Run:

   ```bash
   npm install
   npm run dev
   ```

7. Open the local URL, create your account, add workers, then add daily entries.

## Deploy

Push the project to GitHub and import it into Vercel or Netlify. Set the same two environment variables in the hosting dashboard, deploy, and configure the deployed HTTPS URL in Supabase Authentication → URL Configuration.

## Reminder behavior

The app lists every worker with a positive pending balance. If browser notification permission is granted, it sends one notification per worker per calendar day when the website is opened and the pending balances load. The website must be opened for this browser-based reminder check. **This starter does not send scheduled notifications while the site is closed.** For reliable daily reminders when the phone/browser is closed, a production push-notification setup is required (service worker + push subscription + scheduled server-side job such as Supabase Edge Functions/Cron + push provider).

## Security

- Supabase Auth handles signup and login.
- Row Level Security policies keep each account's worker and payment records private.
- Only the publishable/anon key belongs in the frontend. Never expose a Supabase service-role key.

## Staff and daily payment tracking

- The sidebar contains a **Staff** section for adding, editing, reviewing, and deleting staff profiles.
- **Daily details** lets you choose a staff member and date, then enter today's total amount to give and the amount actually given.
- The page calculates **Pending today** as today's amount to give minus today's amount given.
- The Staff list and dashboard calculate the overall outstanding balance from all saved entries.
- Existing daily entries can be edited or deleted from the Daily details table.
- The dashboard shows today's total to give, given today, and pending today separately from the overall totals.
