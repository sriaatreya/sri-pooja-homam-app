#====================================================================================================
# START - Testing Protocol - DO NOT EDIT OR REMOVE THIS SECTION
#====================================================================================================

# THIS SECTION CONTAINS CRITICAL TESTING INSTRUCTIONS FOR BOTH AGENTS
# BOTH MAIN_AGENT AND TESTING_AGENT MUST PRESERVE THIS ENTIRE BLOCK

# Communication Protocol:
# If the `testing_agent` is available, main agent should delegate all testing tasks to it.
#
# You have access to a file called `test_result.md`. This file contains the complete testing state
# and history, and is the primary means of communication between main and the testing agent.
#
# Main and testing agents must follow this exact format to maintain testing data. 
# The testing data must be entered in yaml format Below is the data structure:
# 
## user_problem_statement: {problem_statement}
## backend:
##   - task: "Task name"
##     implemented: true
##     working: true  # or false or "NA"
##     file: "file_path.py"
##     stuck_count: 0
##     priority: "high"  # or "medium" or "low"
##     needs_retesting: false
##     status_history:
##         -working: true  # or false or "NA"
##         -agent: "main"  # or "testing" or "user"
##         -comment: "Detailed comment about status"
##
## frontend:
##   - task: "Task name"
##     implemented: true
##     working: true  # or false or "NA"
##     file: "file_path.js"
##     stuck_count: 0
##     priority: "high"  # or "medium" or "low"
##     needs_retesting: false
##     status_history:
##         -working: true  # or false or "NA"
##         -agent: "main"  # or "testing" or "user"
##         -comment: "Detailed comment about status"
##
## metadata:
##   created_by: "main_agent"
##   version: "1.0"
##   test_sequence: 0
##   run_ui: false
##
## test_plan:
##   current_focus:
##     - "Task name 1"
##     - "Task name 2"
##   stuck_tasks:
##     - "Task name with persistent issues"
##   test_all: false
##   test_priority: "high_first"  # or "sequential" or "stuck_first"
##
## agent_communication:
##     -agent: "main"  # or "testing" or "user"
##     -message: "Communication message between agents"

# Protocol Guidelines for Main agent
#
# 1. Update Test Result File Before Testing:
#    - Main agent must always update the `test_result.md` file before calling the testing agent
#    - Add implementation details to the status_history
#    - Set `needs_retesting` to true for tasks that need testing
#    - Update the `test_plan` section to guide testing priorities
#    - Add a message to `agent_communication` explaining what you've done
#
# 2. Incorporate User Feedback:
#    - When a user provides feedback that something is or isn't working, add this information to the relevant task's status_history
#    - Update the working status based on user feedback
#    - If a user reports an issue with a task that was marked as working, increment the stuck_count
#    - Whenever user reports issue in the app, if we have testing agent and task_result.md file so find the appropriate task for that and append in status_history of that task to contain the user concern and problem as well 
#
# 3. Track Stuck Tasks:
#    - Monitor which tasks have high stuck_count values or where you are fixing same issue again and again, analyze that when you read task_result.md
#    - For persistent issues, use websearch tool to find solutions
#    - Pay special attention to tasks in the stuck_tasks list
#    - When you fix an issue with a stuck task, don't reset the stuck_count until the testing agent confirms it's working
#
# 4. Provide Context to Testing Agent:
#    - When calling the testing agent, provide clear instructions about:
#      - Which tasks need testing (reference the test_plan)
#      - Any authentication details or configuration needed
#      - Specific test scenarios to focus on
#      - Any known issues or edge cases to verify
#
# 5. Call the testing agent with specific instructions referring to test_result.md
#
# IMPORTANT: Main agent must ALWAYS update test_result.md BEFORE calling the testing agent, as it relies on this file to understand what to test next.

#====================================================================================================
# END - Testing Protocol - DO NOT EDIT OR REMOVE THIS SECTION
#====================================================================================================



#====================================================================================================
# Testing Data - Main Agent and testing sub agent both should log testing data below this section
#====================================================================================================

user_problem_statement: "Sri Pooja Homam - temple management app. Current focus: (1) verify Back/Cancel buttons work everywhere, (2) implement push notifications for booking confirmations, live stream starts, and pooja reminders, (3) provide Super Admin desktop URL."

frontend:
  - task: "Back & Modal close buttons (useSafeBack)"
    implemented: true
    working: true
    file: "frontend/src/hooks/useSafeBack.ts + all admin/auth/detail screens"
    stuck_count: 0
    priority: "high"
    needs_retesting: false
    status_history:
        - working: true
          agent: "main"
          comment: "Verified via screenshot playwright — /admin/temples back → /admin, /admin back → /profile, modal close on Edit Temple closes without navigation."

  - task: "Push token registration on login (expo-notifications)"
    implemented: true
    working: "NA"
    file: "frontend/src/services/notifications.ts, frontend/src/context/AuthContext.tsx, frontend/app/_layout.tsx, frontend/app.json"
    stuck_count: 0
    priority: "medium"
    needs_retesting: false
    status_history:
        - working: "NA"
          agent: "main"
          comment: "Added expo-notifications + expo-device. Registers token after login, saves via POST /api/users/push-token. Handles tap response in _layout. No-op on web (cannot be tested via playwright). Needs physical-device testing in Expo Go."

  - task: "Traditional temple-themed background (all tabs)"
    implemented: true
    working: true
    file: "frontend/src/components/TraditionalBackground.tsx, frontend/app/(tabs)/_layout.tsx + all 6 tab screens"
    stuck_count: 0
    priority: "medium"
    needs_retesting: false
    status_history:
        - working: true
          agent: "main"
          comment: "New TraditionalBackground component using react-native-svg: warm cream gradient base (FDF5E4 → F7E9CF) + seamless 8-petal mandala tile in gold (8% opacity) + 4 corner lotus medallions with 12-petals. Rendered once at (tabs)/_layout.tsx as absolute-positioned SVG behind the Tabs component; all 6 tab containers set to transparent so pattern shows through. Verified on Home/Temples/Calendar/Profile — content remains fully readable, no performance hit, crisp on every DPR (vector-based)."

  - task: "Agora live broadcasting (tokens + scaffolding)"
    implemented: true
    working: true
    file: "backend/server.py, backend/agora_service.py, frontend/src/services/agoraService.ts, frontend/src/services/agoraSdk.ts, frontend/src/services/agoraSdk.web.ts, frontend/app/live-broadcast/[id].tsx, frontend/app/admin/live-streams.tsx"
    stuck_count: 0
    priority: "high"
    needs_retesting: true
    status_history:
        - working: true
          agent: "main"
          comment: "Backend: /api/live-streams/config (public) reports agora_configured; /api/live-streams/{id}/token (auth-required) issues Agora RTC tokens with publisher/subscriber roles via agora-token-builder (verified end-to-end with placeholder keys — 115-char token built). Returns 503 with clear message when AGORA_APP_ID/CERTIFICATE are empty. Frontend: react-native-agora installed + expo-dev-client; web-safe via agoraSdk.web.ts stub (verified Metro bundles 1470 modules, no errors on web). Admin live-streams screen got a red Go-Live button per row → opens live-broadcast/[id] with SafeArea top/bottom bar, bottom 'Go Live' CTA. Graceful degradation messages: 'Broadcasting requires the mobile app' on web/Expo Go, 'Agora not configured' when backend has no keys. When keys ARE set + dev-build is used, will join channel with publisher role. Live-streams schema extended with channel_name + provider fields."

  - task: "Profile photo upload (avatar)"
    implemented: true
    working: true
    file: "backend/server.py, frontend/app/(tabs)/profile.tsx, frontend/src/context/AuthContext.tsx"
    stuck_count: 0
    priority: "medium"
    needs_retesting: true
    status_history:
        - working: true
          agent: "main"
          comment: "Backend: PUT /api/users/me/photo (base64 data URL, 2MB size cap), DELETE /api/users/me/photo, PUT /api/users/me (partial profile update). Verified via curl — upload returns photo_url, /me returns it, delete clears it, 401 without auth. Frontend: tappable 96px avatar with gold camera badge → bottom-sheet offering Take Photo / Choose from Library / Remove Photo. Uses expo-image-picker with 1:1 aspect crop + 0.6 quality. AuthContext now exposes setUser() so uploads reflect instantly without refetching. Web-only: Take Photo hidden on web."

  - task: "Calendar tab with 8-language Panchangam (2026)"
    implemented: true
    working: true
    file: "frontend/app/(tabs)/calendar.tsx, frontend/src/data/panchang2026.json, frontend/src/i18n/panchang.ts, frontend/app/(tabs)/_layout.tsx"
    stuck_count: 0
    priority: "medium"
    needs_retesting: false
    status_history:
        - working: true
          agent: "main"
          comment: "New Calendar bottom tab (6-tab layout). Month grid view for all 12 months of 2026 with tithi-based markers (ekadashi dot, purnima ring, amavasya black dot), festival days highlighted in red. Tap any date → full detail modal (Samvatsara, Masam, Paksha, Ritu, Ayanam, Festivals, Vratam, Tithi, Nakshatra, approx Sunrise/Sunset). Language picker bottom-sheet supports Telugu, English, Hindi, Tamil, Kannada, Malayalam, Bengali, Marathi. Data is fully pre-computed JSON (365 days, ~84KB) using mean-longitude formula for tithi/nakshatra + hardcoded 35+ major festival dates. Screenshots verified Telugu/Hindi/English rendering + day-detail modal."

  - task: "Pooja icon fix on Home tab"
    implemented: true
    working: true
    file: "frontend/app/(tabs)/index.tsx"
    stuck_count: 0
    priority: "low"
    needs_retesting: false
    status_history:
        - working: true
          agent: "main"
          comment: "Replaced low-quality 'flower' Ionicon with 'rose' which renders as a cleaner lotus-bud shape on the Home category card. Verified via screenshot."

backend:
  - task: "Auth login + seeded super admin (/api/auth/login)"
    implemented: true
    working: true
    file: "backend/server.py"
    stuck_count: 0
    priority: "high"
    needs_retesting: false
    status_history:
        - working: true
          agent: "main"
          comment: "Verified via curl — returns token for mobile 9999999999 / Admin@123."

  - task: "Push token CRUD + send via Expo Push API"
    implemented: true
    working: true
    file: "backend/server.py, backend/push_notify.py"
    stuck_count: 0
    priority: "high"
    needs_retesting: false
    status_history:
        - working: true
          agent: "main"
          comment: "New endpoints: POST /api/users/push-token (upsert), DELETE /api/users/push-token, POST /api/users/push-test. Manually verified via curl — register/upsert works, delete works, test-push correctly reaches Expo service (got DeviceNotRegistered for fake token which proves end-to-end HTTP path). Hooks added: confirm_payment → push to user, create_live_stream/update_live_stream (is_live transition) → push to all. Needs retest: make sure existing bookings/live-stream endpoints still behave identically for all other fields; verify auth protection on new endpoints."
        - working: true
          agent: "testing"
          comment: "Comprehensive backend test run (21/21 PASS) via /app/backend_test.py against http://localhost:8001/api. Covered: (1) Auth enforcement — POST/DELETE /users/push-token and POST /users/push-test all return 401 without Bearer. (2) Upsert behaviour — registering the same token twice both return {ok:true}; second distinct token also accepted. (3) POST /users/push-test with tokens returned {ok:true, sent, invalid, errors, total} shape exactly as spec; Expo responded with DeviceNotRegistered in errors for fake tokens — expected and counts as HTTP-path success. (4) POST /users/push-test with zero tokens returned {ok:false, sent:0, reason:'no tokens registered'}. (5) DELETE /users/push-token — 200 {ok:true}, idempotent on second call. (6) Booking regression — created booking + POST /bookings/confirm-payment returned status=confirmed, payment_status=paid, razorpay_payment_id set; fire-and-forget push did not block (response in ~0.00s) or 500 even though registered token is fake. (7) Live-stream regression — POST /live-streams with is_live=true succeeded and preserved all fields (id, title, stream_url, temple_id, is_live); PUT /live-streams/{id} toggling is_live false→true succeeded and preserved fields without raising. (8) Regression sanity — GET /auth/me, /temples, /poojas, /live-streams, /admin/stats all return 200 for admin. No regressions detected. Backend logs show Expo responses handled cleanly (only WARNING logs for fake tokens)."

metadata:
  created_by: "main_agent"
  version: "1.1"
  test_sequence: 2
  run_ui: false

test_plan:
  current_focus:
    - "Push notifications integration (expo-notifications + backend send)"
  stuck_tasks: []
  test_all: false
  test_priority: "high_first"

agent_communication:
    - agent: "main"
      message: "Back button fix verified with screenshots. Starting push notifications implementation next."
    - agent: "testing"
      message: "Backend push-notification + regression testing complete. 21/21 tests PASS via /app/backend_test.py against http://localhost:8001/api. All new endpoints (POST/DELETE /users/push-token, POST /users/push-test) work correctly with proper auth enforcement and upsert semantics. Booking confirm-payment and live-stream create/update fire pushes fire-and-forget without blocking or 500ing even when tokens are invalid (Expo returns DeviceNotRegistered as expected). No regressions on /auth/me, /temples, /poojas, /live-streams, /admin/stats. Backend is ready."
