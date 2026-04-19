# 🪷 Sri Pooja Homam

> A premium temple management and pooja booking mobile app. Devotees can book poojas at supported temples, watch live darshan streams, track bookings, and follow a multi-lingual Hindu Panchangam calendar. Super-admins have a full management panel for temples, poojas, videos, users, bookings, and live streams — with real-time push notifications and mobile live-broadcasting (Agora) built in.

![Tech Stack](https://img.shields.io/badge/Expo-SDK%2054-000020) ![React Native](https://img.shields.io/badge/React%20Native-0.79-61DAFB) ![FastAPI](https://img.shields.io/badge/FastAPI-0.110-009688) ![MongoDB](https://img.shields.io/badge/MongoDB-Motor-4DB33D)

---

## ✨ Features

### For Devotees 🙏
- **📱 Mobile OTP registration** (currently mocked, Twilio-ready)
- **🏛️ Browse temples** with detailed info (location, deity, history, gallery)
- **🕉️ Book poojas & homams** (Abhishekam, Archana, Homam, etc.) with scheduling, gotra input
- **💳 Secure payment** (mocked Razorpay flow, live-keys-ready)
- **🎥 Live darshan streams** — HLS/YouTube fallback + real-time Agora broadcasts
- **📅 Panchangam Calendar** — full 2026 almanac in **8 Indian languages** (Telugu, English, Hindi, Tamil, Kannada, Malayalam, Bengali, Marathi) with tithi, nakshatra, festivals, vratam, masam, ayanam, ritu
- **🔔 Push notifications** — booking confirmations, live-stream alerts (Expo Push Service)
- **👤 Profile** — upload avatar photo, view bookings history, edit details

### For Super Admins 🛡️
- **📊 Dashboard** with live stats (temples, poojas, bookings, users, revenue)
- **🏛️ Temple CRUD** (add/edit/delete temples with images)
- **🕉️ Pooja CRUD** (prices, duration, type=pooja/homam, which temple)
- **👥 User management** (block/unblock devotees, view status)
- **📋 Bookings view** (all bookings across devotees, payment status)
- **📹 Video management** (upload temple videos with captions + watermarks)
- **🔴 Live streaming** — schedule HLS streams, or go LIVE from phone camera (Agora)

---

## 🗂️ Project structure

```
.
├── backend/                       # FastAPI + MongoDB (Motor)
│   ├── server.py                  # main API surface
│   ├── agora_service.py           # Agora RTC token generation
│   ├── push_notify.py             # Expo Push Service helper
│   ├── requirements.txt
│   └── .env                       # secrets — NEVER commit
├── frontend/                      # Expo SDK 54 + Expo Router
│   ├── app/                       # file-based routing
│   │   ├── (auth)/                # login, register, verify-otp
│   │   ├── (tabs)/                # Home, Temples, Calendar, Live, Bookings, Profile
│   │   ├── admin/                 # super-admin panel
│   │   ├── temple/[id].tsx        # temple detail
│   │   ├── book-pooja/[id].tsx    # booking flow
│   │   ├── live-stream/[id].tsx   # watch HLS
│   │   └── live-broadcast/[id].tsx # Agora broadcaster (admin only)
│   └── src/
│       ├── components/
│       ├── constants/theme.ts
│       ├── context/AuthContext.tsx
│       ├── data/panchang2026.json
│       ├── hooks/useSafeBack.ts
│       ├── i18n/panchang.ts
│       └── services/              # api.ts, agoraService.ts, notifications.ts
├── memory/
│   ├── PRD.md
│   └── test_credentials.md
├── test_result.md                 # testing protocol + results
└── README.md
```

---

## 🧰 Tech stack

| Layer              | Technology                                                          |
| ------------------ | ------------------------------------------------------------------- |
| **Frontend**       | Expo SDK 54 · React Native 0.79 · Expo Router (file-based)          |
| **UI**             | `react-native-svg` · `expo-linear-gradient` · `@expo/vector-icons`  |
| **Video / Live**   | `expo-av` (HLS) · `react-native-agora` (broadcast)                  |
| **Notifications**  | `expo-notifications` + Expo Push Service                            |
| **Media**          | `expo-image-picker` (profile photo, image uploads)                  |
| **State**          | React Context (auth), local `useState` / `useReducer`               |
| **Storage**        | `@react-native-async-storage/async-storage`                         |
| **Backend**        | FastAPI (Python 3.11) · Motor (async MongoDB)                       |
| **Auth**           | JWT (python-jose) · bcrypt password hashing                         |
| **Payments**       | Razorpay (mocked flow — live keys pluggable)                        |
| **SMS / WhatsApp** | Twilio (mocked OTP — live creds pluggable)                          |

---

## 🚀 Getting started

### Prerequisites
- **Node.js** ≥ 20 + **Yarn**
- **Python** 3.11
- **MongoDB** (local) or Atlas URI
- **Expo CLI** (`npm i -g expo`)

### Backend

```bash
cd backend
pip install -r requirements.txt
# Configure .env — see "Environment variables" below
uvicorn server:app --host 0.0.0.0 --port 8001 --reload
```

### Frontend

```bash
cd frontend
yarn install
yarn start            # opens Metro; scan QR with Expo Go
# OR for live-broadcasting (Agora) support, make a dev-client build:
npx eas build --profile development --platform android
```

---

## 🔐 Environment variables

All secrets live in `backend/.env` only.

### `backend/.env`

```env
# --- Database + core ---
MONGO_URL="mongodb://localhost:27017"
DB_NAME="sri_pooja_homam"

# --- Auth ---
JWT_SECRET="change-me-to-a-long-random-string"

# --- Seeded super-admin ---
ADMIN_MOBILE="9999999999"
ADMIN_PASSWORD="Admin@123"
ADMIN_NAME="Super Admin"

# --- Agora Live Broadcasting (optional) ---
# Get from https://console.agora.io → Project → App ID + App Certificate
AGORA_APP_ID=""
AGORA_APP_CERTIFICATE=""

# --- Razorpay (optional, when going live) ---
# RAZORPAY_KEY_ID=""
# RAZORPAY_KEY_SECRET=""

# --- Twilio WhatsApp (optional, when going live) ---
# TWILIO_ACCOUNT_SID=""
# TWILIO_AUTH_TOKEN=""
# TWILIO_WHATSAPP_NUMBER=""
```

> ⚠️ **Never commit `.env` files.** The repo's `.gitignore` excludes them by default.

---

## 👤 Default credentials

| Role        | Mobile       | Password    |
| ----------- | ------------ | ----------- |
| Super Admin | `9999999999` | `Admin@123` |

Update these in production via `backend/.env` before first run, and rotate the password after first login.

---

## 📡 Key API endpoints

All routes are prefixed with `/api`.

### Auth
| Method | Path                 | Auth   | Description                    |
| ------ | -------------------- | ------ | ------------------------------ |
| POST   | `/auth/register`     | public | register devotee + mock OTP    |
| POST   | `/auth/verify-otp`   | public | verify OTP and issue JWT       |
| POST   | `/auth/login`        | public | mobile + password login        |
| GET    | `/auth/me`           | user   | current user profile           |

### Users
| Method | Path                  | Auth  | Description                       |
| ------ | --------------------- | ----- | --------------------------------- |
| PUT    | `/users/me`           | user  | partial profile update            |
| PUT    | `/users/me/photo`     | user  | upload avatar (base64 data URL)   |
| DELETE | `/users/me/photo`     | user  | remove avatar                     |
| POST   | `/users/push-token`   | user  | register Expo push token          |
| DELETE | `/users/push-token`   | user  | unregister on logout              |
| POST   | `/users/push-test`    | user  | send a test notification          |

### Temples · Poojas · Bookings · Videos
Standard RESTful CRUD under `/temples`, `/poojas`, `/bookings`, `/videos`.

### Live Streams
| Method | Path                         | Auth    | Description                          |
| ------ | ---------------------------- | ------- | ------------------------------------ |
| GET    | `/live-streams`              | public  | list active streams                  |
| GET    | `/live-streams/config`       | public  | is Agora configured?                 |
| POST   | `/live-streams`              | admin   | create stream (push to all devotees) |
| PUT    | `/live-streams/{id}`         | admin   | update stream                        |
| POST   | `/live-streams/{id}/token`   | user    | mint Agora RTC token (pub/sub)       |
| DELETE | `/live-streams/{id}`         | admin   | delete stream                        |

### Admin
| Method | Path                 | Auth   | Description           |
| ------ | -------------------- | ------ | --------------------- |
| GET    | `/admin/stats`       | admin  | dashboard metrics     |
| GET    | `/users`             | admin  | list all users        |
| PUT    | `/users/{id}/status` | admin  | block / unblock user  |

Interactive docs available at **`http://localhost:8001/docs`**.

---

## 📅 Panchangam data

The **2026 Panchangam** (`frontend/src/data/panchang2026.json`, ~84 KB) is pre-computed:
- **Tithi & nakshatra** — via the mean-longitude astronomical formula (approximate, good for visual planning)
- **Festivals** — 35+ major Hindu festivals hardcoded (Makar Sankranti, Ugadi, Ram Navami, Diwali, etc.)
- **Vratam days** — derived from tithi (Ekadashi, Purnima, Amavasya, Pradosha, etc.)

To upgrade to **exact astronomical data**, plug in ProKerala or VedicRishi API and replace `data/panchang2026.json` at runtime.

---

## 🌐 Deployment

### Emergent Platform (recommended)
1. Use the **Save to GitHub** button in Emergent to push securely — no tokens needed
2. Deploy backend + frontend via **Deploy** button — auto-configures services

### Manual
- Backend: any Python ASGI host (Render, Railway, Fly, AWS) — `uvicorn server:app --port 8001`
- Frontend: `expo export:web` → deploy static bundle to Vercel/Netlify, or `eas build` for native binaries

---

## 🗺️ Roadmap

- [x] Push notifications (booking + live-stream alerts)
- [x] Agora live-broadcasting scaffolding (tokens + UI)
- [x] 8-language Panchangam calendar
- [x] Profile photo upload
- [x] Traditional temple-themed UI with cream/gold/maroon palette
- [ ] **Razorpay live payments** (awaiting production keys)
- [ ] **Twilio WhatsApp real OTP** (awaiting credentials + template approval)
- [ ] Editable profile fields UI surfacing `PUT /users/me`
- [ ] Multi-temple admin roles (per-temple admins)
- [ ] Live astronomy via ProKerala / VedicRishi API
- [ ] Offline-first booking queue with optimistic updates

---

## 🙏 Credits

Built with love for devotees. **Sri Pooja Homam** • 2026.

## 📝 License

Private / commercial — © 2026 Sri Pooja Homam. All rights reserved.
