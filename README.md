# GIA School Platform

Full-stack web application for a school/learning platform with separate frontend and backend services.

## Tech Stack

- **Frontend:** React, Vite, Tailwind CSS, React Query
- **Backend:** Node.js, Express
- **Database:** MySQL (`mysql2`)
- **Other Integrations:** AWS SDK, Razorpay, Fast2SMS

## Project Structure

```
GIA-SCHOOL-main/
├── backend/      # Express API
├── frontend/     # React + Vite app
└── .github/      # GitHub workflows/config
```

## Local Setup

### 1) Clone and enter project

```bash
git clone <your-repo-url>
cd GIA-SCHOOL-main
```

### 2) Backend setup

```bash
cd backend
npm install
```

Create a `.env` in `backend/` (example keys):

```env
PORT=3000
DB_HOST=localhost
DB_USER=root
DB_PASSWORD=your_password
DB_NAME=gia_school
JWT_SECRET=your_jwt_secret
RAZORPAY_KEY_ID=your_key
RAZORPAY_KEY_SECRET=your_secret
AWS_ACCESS_KEY_ID=your_access_key
AWS_SECRET_ACCESS_KEY=your_secret_key
AWS_REGION=your_region
```

Run backend:

```bash
npm run dev
```

### 3) Frontend setup

```bash
cd ../frontend
npm install
npm run dev
```

Frontend runs on Vite default port (`5173`) unless changed.

## Available Scripts

### Backend (`backend/package.json`)

- `npm run start` — run API with Node
- `npm run dev` — run API with Nodemon

### Frontend (`frontend/package.json`)

- `npm run dev` — start Vite dev server
- `npm run build` — production build
- `npm run preview` — preview production build
- `npm run lint` — run ESLint

## API Base Route

- Class Admin routes: `/api/v1/classAdmin`
- Class User routes: `/api/v1/classUser`
- Health check: `/health`

## Deployment Notes

- `backend/dockerfile` and `frontend/dockerfile` are available for containerized deployment.
- Configure production environment variables securely before deploying.

## Author

Customized and maintained by your team.
