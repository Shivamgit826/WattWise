# WattWise — Electricity Usage Estimator

A lightweight full-stack project built with HTML, CSS, JavaScript, Supabase Auth/Postgres and Chart.js. Deploy the static files on Netlify.

## 1. Set up Supabase
1. Create a project at https://supabase.com.
2. Open **SQL Editor → New query** and paste/run `database/schema.sql`.
3. In **Project Settings → API**, copy Project URL and the public anon/publishable key (not service-role/secret).
4. Paste both into the top of `js/app.js`:
   - `SUPABASE_URL`
   - `SUPABASE_KEY`
5. In Authentication → URL Configuration, set Site URL to your eventual Netlify URL (or localhost while testing). Add that URL to Redirect URLs.
6. Email confirmation may be enabled. Confirm the email when prompted.

## 2. Run locally
Open the folder using a local static server (recommended VS Code Live Server). Opening `index.html` directly can cause browser restrictions. No build step is required.

## 3. Test
- Register a new account and sign in.
- Settings: set tariff and fixed charge.
- Appliances: quick-add or add your own; edit/search/filter/delete.
- Dashboard: schedule-derived totals and charts; logged record charts only populate after logging usage.
- Usage history: log hours/date, edit/delete records. Records preserve appliance name, wattage and quantity snapshots.
- Floating tip: next and dismiss; rotates automatically and includes safety warnings.

## 4. Deploy to Netlify
1. Push this folder to a GitHub repository or drag the project folder to Netlify's manual deploy page.
2. Copy the Netlify URL.
3. Supabase Authentication → URL Configuration: set Site URL to the Netlify URL and add it under Redirect URLs.
4. Ensure the URL/key are configured in `js/app.js`. Redeploy.

## Notes
- Dashboard appliance schedule totals are projections based on the schedule settings. Historical usage charts use saved usage records, not invented values.
- Estimated bill = scheduled monthly kWh × tariff + configured fixed charges.
- RLS policies restrict each table's records to the signed-in owner. Never put service-role keys in frontend code.
