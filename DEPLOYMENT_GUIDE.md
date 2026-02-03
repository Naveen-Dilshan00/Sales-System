# Sales System Deployment Guide

This guide covers deploying the **PostgreSQL Database** to DigitalOcean and the **Full Stack Application** (Frontend + Backend) to Vercel.

## Prerequisites
- GitHub Repository with your latest code (including the `database-postgres` folder).
- DigitalOcean Account.
- Vercel Account.

---

## Part 1: Database Setup (DigitalOcean)

### 1. Create PostgreSQL Cluster
1.  Log in to [DigitalOcean Control Panel](https://cloud.digitalocean.com/).
2.  Click **Create** -> **Databases**.
3.  **Engine**: Select **PostgreSQL**.
4.  **Configuration**:
    - Choose a **Data Center** close to you (e.g., NYC, BLR).
    - Choose a plan (e.g., Basic / $15/mo for production, or cheaper for testing if available).
5.  **Name**: Give it a name like `sales-system-db`.
6.  Click **Create Database Cluster**.

### 2. Get Connection Details
1.  Once the database is created (takes about 5 mins), go to the **Overview** tab.
2.  Look for **Connection Details**.
3.  Select **Parameters** or **Connection String** (Select from dropdown: "Public Network").
4.  **Copy the Connection String**. It looks like:
    `postgresql://doadmin:AVNS_...@db-postgresql-nyc1-....db.ondigitalocean.com:25060/defaultdb?sslmode=require`
    *Keep this safe! You will need it for Vercel and for seeding.*

### 3. Allow Access (Trusted Sources)
1.  In the database settings, look for **Trusted Sources**.
2.  Click **Edit**.
3.  Add your current **IP Address** (so you can run scripts from your computer).
4.  **Important for Vercel**: Since Vercel uses dynamic IPs, you usually need to allow all incoming connections (`0.0.0.0/0`) OR use a connection pooler if strictly required. For now, allowing all incoming connections (or just your IP for seeding) is the start.
    *Security Note: For production, simply using the password/ssl protection is often sufficient, but restricted IPs are better if possible.*

### 4. Seed the Database
You need to run the converted SQL scripts to create your tables and data.
**Tool**: Use a tool like **pgAdmin**, **DBeaver**, or **VS Code SQLTools extension**.

**Connection Steps (VS Code SQLTools):**
1.  Install "SQLTools" and "SQLTools PostgreSQL" extension.
2.  Click "Add New Connection" -> "PostgreSQL".
3.  Fill in Host, Port, Database (`defaultdb`), User (`doadmin`), Password from DigitalOcean.
4.  Connect.

**Execution Order (CRITICAL):**
Open and run these files in your `database-postgres` folder in this exact order:
1.  `01_tables.sql` (Creates tables)
2.  `02_data.sql` (Inserts sample data)
3.  `03_functions.sql` (Creates helper functions)
4.  `04_views.sql` (Creates reports/views)
5.  `05_triggers.sql` (Sets up automation)
6.  `06_procedures.sql` (Sets up complex business logic)

---

## Part 2: Application Deployment (Vercel)

The backend code has been essentially "merged" into the frontend structure to run as Serverless Functions. You only need to deploy **one** project.

### 1. Push to GitHub
Ensure all recent changes (including `api/index.js`, `vercel.json`, and backend code updates) are committed and pushed to your GitHub repository.

### 2. Import Project in Vercel
1.  Log in to [Vercel](https://vercel.com/).
2.  Click **Add New ...** -> **Project**.
3.  Import your `Sales-System` git repository.

### 3. Configure Project
- **Framework Preset**: Vercel should detect **Next.js** automatically.
- **Root Directory**: `Sales-System` (or `./` if your package.json is in the root). 

### 4. Environment Variables
Expand the **Environment Variables** section and add:

| Key | Value |
| :--- | :--- |
| `DATABASE_URL` | The Connection String you copied from DigitalOcean. |
| `NEXT_PUBLIC_API_URL` | Leave this empty initially, or set to `/api`. The frontend uses relative paths or this var. |
| `DB_USER` | (Optional, if you used individual vars) |
| `DB_PASSWORD` | (Optional, if you used individual vars) |

*Note: Our updated code primarily uses `DATABASE_URL`.*

### 5. Deploy
1.  Click **Deploy**.
2.  Vercel will build your frontend and deploy your `api/` folder as serverless functions.
3.  Wait for the "Congratulations!" screen.

---

## Part 3: Verification

1.  Open your Vercel Dashboard for the project.
2.  Click the **Visit** button to see your live app.
3.  Test the API functionality:
    - Go to `https://your-project.vercel.app/api/agents` in the browser.
    - If you see JSON data (list of agents), the Database connection is working!
    - If you see an error, check the **Vercel Logs** tab for details.

## Troubleshooting

- **Database Connection Error?**
    - Check your IP Whitelist on DigitalOcean (try `0.0.0.0/0` temporarily).
    - Ensure `?sslmode=require` is at the end of your connection string.
- **Missing Data?**
    - Did you run all 6 SQL scripts?
    - Be sure to run `02_data.sql` to populate the initial tables.
