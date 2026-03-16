# Paisa — Personal Finance Tracker

> Auto-capture every UPI, credit card, and bank SMS transaction. Beautiful dashboard. Zero manual effort.

---

## What This Does

- **Auto-ingests** bank/UPI SMS via iPhone Shortcuts → AI parses merchant, amount, category
- **Dashboard** with monthly spend, daily trend chart, category breakdown
- **Manual entry** for cash transactions
- **Edit categories** by tapping any transaction
- **Month navigation** to browse history
- **PWA** — installs to iPhone home screen like a native app

---

## Stack

| Layer | Tech |
|-------|------|
| Frontend + API | Next.js 14 (App Router) |
| Database | Supabase (Postgres, free tier) |
| Hosting | Vercel (free tier) |
| SMS Parsing | Claude AI (claude-sonnet-4) |
| Automation | iPhone Shortcuts |

---

## Setup Guide

### Step 1 — Clone & push to GitHub

```bash
git clone <this-repo>
cd finance-tracker
git remote set-url origin https://github.com/YOUR_USERNAME/paisa-finance.git
git push -u origin main
```

### Step 2 — Create Supabase project

1. Go to [supabase.com](https://supabase.com) → New project
2. Note your **Project URL** and **API keys** (Settings → API)
3. Open **SQL Editor** → paste and run `supabase-schema.sql`
4. Verify: Table Editor should show a `transactions` table with one test row

### Step 3 — Deploy to Vercel

1. Go to [vercel.com](https://vercel.com) → New Project → Import your GitHub repo
2. Add these **Environment Variables** (Project Settings → Environment Variables):

```
NEXT_PUBLIC_SUPABASE_URL       = https://xxxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY  = eyJ...
SUPABASE_SERVICE_ROLE_KEY      = eyJ...
ANTHROPIC_API_KEY              = sk-ant-...
INGEST_SECRET                  = <any random string you choose, e.g. "mySecret123abc">
```

3. Deploy. Your app is live at `https://your-project.vercel.app`

> **Get your Anthropic API key** at [console.anthropic.com](https://console.anthropic.com)  
> **Generate INGEST_SECRET**: open Terminal and run `openssl rand -hex 16`

### Step 4 — Install as iPhone App (PWA)

1. Open your Vercel URL in **Safari** on iPhone
2. Tap the **Share** button (box with arrow)
3. Tap **Add to Home Screen**
4. Name it "Paisa" → Add

It now lives on your home screen like a native app.

---

## iPhone Shortcuts Automation

This is the magic. Every time you get a bank/UPI SMS, a Shortcut fires and sends it to your tracker.

### One-Time Setup

1. Open the **Shortcuts** app on iPhone
2. Tap **Automation** tab → **+** → **New Automation**
3. Choose trigger: **Message Received**
4. Set:
   - **From**: Leave empty (matches all senders) OR add specific bank sender IDs like `HDFCBK`, `SBIINB`, `ICICIB`, `AXISBK`, `PAYTMB`, `GPAY`
   - **Message Contains**: `debited` (catches most bank SMS)
   - Tick: **Run Immediately** (toggle off "Ask Before Running")
5. Tap **Next** → **New Blank Automation**
6. Add action: **Get Contents of URL**
7. Configure:
   - **URL**: `https://your-project.vercel.app/api/ingest`
   - **Method**: POST
   - **Headers**: 
     - Key: `Authorization` Value: `Bearer YOUR_INGEST_SECRET`
     - Key: `Content-Type` Value: `application/json`
   - **Body**: JSON → add field `sms` with value: **Shortcut Input** (tap the variable picker → select the message text)
8. Tap **Done**

### Create Multiple Automations

Repeat the above for different triggers to catch all transaction types:

| Trigger | Message Contains | Catches |
|---------|-----------------|---------|
| Message Received | `debited` | Most debit alerts |
| Message Received | `credited` | Credits & salary |
| Message Received | `spent on` | Credit card (HDFC style) |
| Message Received | `payment of` | Various UPI |
| Message Received | `UPI Ref` | UPI transactions |

### Test It

Send yourself a test SMS or forward a real one. Check your dashboard — the transaction should appear within seconds.

---

## SMS Formats Supported

The AI parser handles all major Indian bank formats:

```
HDFC Bank: Rs.1,250.00 debited from A/c *4321 on 15-Jan-25 to VPA zomato@upi
SBI:       Your A/c XX1234 debited INR 500.00 on 15/01/25 by UPI
ICICI:     ICICI Bank Acct XX1234 debited INR 2000 on 15-01-25. Info: PHONEPE
Axis:      INR 349.00 debited from Axis Bank A/c ending 5678 to Swiggy
Kotak:     Kotak Bank: Rs 1500 debited from a/c XX9012 on 15-Jan
Credit Card: Your HDFC Bank Credit Card ending 1234 has been used for Rs.599.00 at Netflix
```

---

## API Reference

### POST /api/ingest
Receives SMS from iPhone Shortcuts.

```bash
curl -X POST https://your-app.vercel.app/api/ingest \
  -H "Authorization: Bearer YOUR_SECRET" \
  -H "Content-Type: application/json" \
  -d '{"sms": "Rs.500 debited from A/c *1234 to GPay"}'
```

### GET /api/transactions?month=2025-01
Returns transactions for a month.

### GET /api/stats?month=2025-01
Returns aggregated stats, daily trend, category breakdown.

---

## Cost

| Service | Free Tier |
|---------|-----------|
| Vercel | Unlimited personal projects |
| Supabase | 500MB DB, 2GB bandwidth |
| Anthropic API | ~$0.003 per SMS parsed (~300 SMS = $1) |

For personal use (100–200 SMS/month), Anthropic cost is negligible — roughly ₹5–10/month.

---

## Troubleshooting

**Transaction not appearing after SMS?**
- Check Shortcuts ran: Shortcuts app → Automation → tap the shortcut → view run history
- Check Vercel logs: Vercel dashboard → your project → Functions → `/api/ingest`

**"Unauthorized" error in Shortcuts?**
- Verify `INGEST_SECRET` in Vercel env vars matches what you put in the Shortcut header

**Categories wrong?**
- Tap any transaction → select the correct category → it saves instantly
- The AI is ~90% accurate on common merchants

**Supabase connection error?**
- Double-check your env vars in Vercel — no trailing spaces
- Make sure you ran the SQL schema in Supabase
