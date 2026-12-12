# Intsinzi Exam Lab on Supabase + GitHub

```
GitHub repository ──push──> GitHub Actions ──> Supabase Edge Function  (payments, passes, exams, admin API)
                                          └──> GitHub Pages            (exam site + admin page)
Supabase Postgres  = payments, passes, settings (locked: only the Edge Function can read it)
```
Supabase does not host web pages, so the HTML runs on GitHub Pages and talks to Supabase. All secrets live in Supabase, never in the repository.

## Deploy (about 30 minutes)

### 1. Supabase project
1. Create a project at supabase.com (choose a region close to Rwanda). Note the **project reference** (the part before `.supabase.co`).
2. Open **SQL Editor**, paste `supabase/migrations/20260101000000_init.sql`, press **Run**.
3. Open **Edge Functions > Secrets** and add (names cannot start with `SUPABASE_`):

| Secret | Value |
|---|---|
| `ADMIN_TOKEN` | your administrator password (long, random) |
| `SESSION_SECRET` | another long random string |
| `ANTHROPIC_API_KEY` | from console.anthropic.com (billing enabled) |
| `ALLOWED_ORIGIN` | `https://YOUR-GITHUB-USERNAME.github.io` (no trailing slash or path) |
| `OWNER_MTN`, `OWNER_AIRTEL` | optional; default 0788454771 and 0733647522 (editable later in the admin page) |

4. Account menu > **Access Tokens**: create a token for GitHub.

### 2. GitHub
1. Create a repository and push this folder to branch `main`.
2. Repository **Settings > Secrets and variables > Actions**: add `SUPABASE_ACCESS_TOKEN` (the token above) and `SUPABASE_PROJECT_ID` (the project reference).
3. **Settings > Pages > Source: GitHub Actions**. (GitHub Pages on a free account needs a public repository. That is safe here because no secret is stored in the code. On a private repository you need a paid GitHub plan, or host `frontend/` on Cloudflare Pages.)
4. Push to `main`. The **Deploy** workflow publishes the function and the site. Your site: `https://YOUR-GITHUB-USERNAME.github.io/REPO-NAME/`

### 3. Check and start
1. Open `https://PROJECT-REF.supabase.co/functions/v1/api/health`. You should see `"ok":true,"secrets":true`.
2. Open `.../REPO-NAME/admin.html`, sign in with `ADMIN_TOKEN`, set prices (defaults: FRW 59 per exam, FRW 1,899 monthly pass; O-Level, A-Level and mock prices are placeholders).
3. Pay yourself FRW 59 from another phone to your MoMo number, enter the transaction ID on the site, confirm it in the admin page, and check the exam opens.
4. Share the site address.

## Daily use
Open the admin page, match each pending transaction ID and amount with your SMS, press **Confirm**. The buyer's page opens automatically. As administrator you take any exam free (sign in as `ADMIN` on the exam site).

## Good to know
- **Free plan limits:** an Edge Function may run up to 150 s (400 s on paid plans) and 2 s of CPU per request. Papers of 100 questions are generated in parallel but can approach 150 s; use a paid plan for heavy use. Free projects pause after about a week of low activity (the keep-alive workflow helps; paid plans never pause).
- **Backups:** free projects have no daily backups. Export payments from the admin page (CSV) weekly, or upgrade.
- **Automatic payments:** after MTN approves MoMo Collections, add `MOMO_BASE`, `MOMO_ENV`, `MOMO_CURRENCY`, `MOMO_SUB_KEY`, `MOMO_USER`, `MOMO_KEY`, `CALLBACK_SECRET` as secrets, then choose **Automatic** in the admin page.
- **Rate limits** are per running instance (best effort). Passwords are hashed (PBKDF2); pass logins are 10 random characters.
- Updating: edit, commit, push. The workflow redeploys both parts. Database changes: run the new SQL in the SQL Editor.
