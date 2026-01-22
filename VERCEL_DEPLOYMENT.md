# Vercel Deployment Guide

## Quick Deploy Steps

### 1. Connect Your Repository
1. Go to [Vercel Dashboard](https://vercel.com/dashboard)
2. Click "Add New Project"
3. Import your GitHub repository
4. Select the repository containing this project

### 2. Configure Build Settings

In Vercel project settings, configure:

**Framework Preset:** Vite
**Root Directory:** `frontend`
**Build Command:** `npm run build`
**Output Directory:** `dist`
**Install Command:** `npm install`

### 3. Add Environment Variables

In Vercel Dashboard → Settings → Environment Variables, add:

| Key | Value | Environment |
|-----|-------|-------------|
| `VITE_API_BASE_URL` | Your API URL (e.g., `https://your-api.example.com/api`) | Production, Preview |

**Important:** Replace `your-api.example.com` with your actual backend API domain.

### 4. Deploy

Click "Deploy" and Vercel will:
- Install dependencies from `frontend/package.json`
- Build the Vite app
- Serve the static files from `frontend/dist`

### 5. Backend Hosting

The backend (Laravel/Node) needs separate hosting:
- **Options:** Railway, Render, DigitalOcean, AWS, or any VPS
- **Requirements:** PHP 8.1+, MySQL/PostgreSQL, Node.js (for server.js)
- **Update:** Set `VITE_API_BASE_URL` in Vercel to point to your backend URL

### 6. Custom Domain (Optional)

In Vercel Dashboard → Settings → Domains:
1. Add your custom domain
2. Configure DNS according to Vercel's instructions
3. SSL is automatic

## Troubleshooting

### Build Fails
- Check Node.js version (Vercel uses Node 18 by default)
- Verify `frontend/package.json` has correct dependencies
- Check build logs in Vercel dashboard

### API Calls Fail
- Verify `VITE_API_BASE_URL` is set correctly in Vercel
- Check CORS settings on your backend
- Ensure backend allows your Vercel domain

### Routes Show 404
- The `vercel.json` in the root handles SPA routing
- All routes redirect to `index.html` for Vue Router

## Local Testing Before Deploy

```bash
# Build locally to test
cd frontend
npm install
npm run build
npm run preview

# Should serve on http://localhost:4173
```

## Project Structure

```
FINALS_ACT/
├── frontend/           # Vue 3 + Vite SPA (Deploy to Vercel)
│   ├── src/
│   ├── package.json
│   ├── vite.config.js
│   └── .env.example
├── backend/            # Laravel API (Deploy separately)
├── vercel.json         # Vercel configuration
└── VERCEL_DEPLOYMENT.md
```

## Current Configuration

✅ **Axios client** - Uses `VITE_API_BASE_URL` env var with localhost fallback
✅ **Vercel config** - Configured for Vite SPA with proper routing
✅ **Build script** - Ready in `frontend/package.json`
✅ **Environment template** - `.env.example` provided

## Next Steps

1. Deploy backend to your hosting provider
2. Get backend API URL
3. Add `VITE_API_BASE_URL` to Vercel with backend URL
4. Deploy to Vercel
5. Test all features on production URL
