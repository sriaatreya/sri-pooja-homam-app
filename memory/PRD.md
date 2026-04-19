# Sri Pooja Homam (శ్రీ పూజా హోమం) - Product Requirements

## Product Vision
A premium, Srimandir-inspired mobile app (Expo, Android + iOS) that connects devotees with temples for Pooja/Homam booking, paid live-streaming, and devotional video content — with a built-in admin panel for managing everything.

## Users & Roles
- **Super Admin** — full control (mobile: 9999999999, password: Admin@123). Seeded on backend startup.
- **Admin (Temple Admin)** — CRUD temples/poojas/videos/live-streams.
- **Devotee** — register, book poojas, pay, watch live streams (paid-only).

All roles log in with **Mobile Number + Password**.

## Core Features (v1)

### Authentication
- Register: full_name, mobile, email, address, city, pincode, password → OTP via WhatsApp **(MOCKED — OTP returned in API response as `otp_mock`)**
- Verify-OTP → auto login with JWT Bearer token (stored in AsyncStorage)
- Login with mobile + password; Super admin seeded automatically

### Devotee Experience
- **Home**: Featured temples carousel, upcoming poojas, Live Now banner, categories
- **Temples**: Search + list of all temples with banners/logos
- **Temple Detail**: Logo, deity, about, filterable list of Poojas & Homams with prices
- **Booking Flow**: Select pooja → devotee details (name/gotra/nakshatra) → Razorpay payment **(MOCKED)** → Success screen with receipt
- **Live Streams**: Paid-only access (needs confirmed booking for that temple). Video player with **Sri Pooja Homam watermark** overlay.
- **Reels**: Vertical-style grid of devotional short videos with captions
- **Bookings**: History + pay pending bookings

### Admin Panel (in-app, role-gated)
- Dashboard with live stats: Revenue, Bookings, Devotees, Temples, Live count
- Manage Temples (create/edit; super_admin can delete)
- Manage Poojas/Homams per temple (CRUD, type, price, duration, schedule)
- Manage Live Streams (URL-based: YouTube Live / HLS / MP4; paid-only toggle)
- Manage Videos (upload URL + thumbnail + caption)
- Manage Bookings (all bookings, filter paid/pending, total revenue)
- Manage Users (super_admin only): activate/deactivate, promote devotee ↔ admin

## Design System
- **Palette**: Deep Maroon `#8B1515`, Gold `#D4AF37`, Saffron `#FF9933`, Cream `#FDFBF7`
- **Branding**: `శ్రీ పూజా హోమం` + "Sri Pooja Homam"
- **App icon**: User-provided maroon+silver Telugu Sri logo
- Premium devotional aesthetic, generous spacing, rounded-24 cards, gradient accents
- Strict avoidance of AI-slop purple gradients

## Mocked Integrations (clearly flagged)
- **WhatsApp OTP**: Backend returns `otp_mock` in `/api/auth/register` response; OTP screen auto-fills for UX. Swap to Twilio WhatsApp Business API later.
- **Razorpay Payment**: `/api/bookings/confirm-payment` flips booking to paid. Swap with real Razorpay SDK when keys are available.

## Tech Stack
- **Mobile**: Expo SDK 54, expo-router, React Native, expo-av (video player), expo-linear-gradient, AsyncStorage, axios
- **Backend**: FastAPI, Motor (MongoDB async), bcrypt, PyJWT
- **Data**: MongoDB (temples, poojas, bookings, videos, live_streams, users)

## Smart Business Enhancement
The app unlocks a **recurring revenue loop**: paid booking → unlocks live streaming for that temple → increases engagement → encourages more bookings and donations (Donate CTA present on live screen). Revenue dashboard shows aggregate temple earnings in real time.

## Future Enhancements (post-MVP)
- Real WhatsApp OTP (Twilio) + Razorpay live keys
- In-app live camera broadcasting (Agora / 100ms)
- Multi-language: Hindi, Tamil, Kannada
- Push notifications for booking reminders & live start
- Temple admin role assignment per temple
- Astrology/horoscope add-on
