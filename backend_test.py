"""
Backend API tests for Sri Pooja Homam — focused on new push-notification
endpoints and regression around bookings / live-streams.

Base URL: http://localhost:8001 (per review_request).
"""
import os
import sys
import uuid
import time
import requests

BASE = "http://localhost:8001/api"

ADMIN_MOBILE = "9999999999"
ADMIN_PASSWORD = "Admin@123"

results = []  # (name, ok, detail)


def record(name, ok, detail=""):
    results.append((name, ok, detail))
    status = "PASS" if ok else "FAIL"
    print(f"[{status}] {name} — {detail}")


def hdr(token):
    return {"Authorization": f"Bearer {token}"}


def admin_login():
    r = requests.post(f"{BASE}/auth/login", json={"mobile": ADMIN_MOBILE, "password": ADMIN_PASSWORD}, timeout=15)
    assert r.status_code == 200, f"admin login failed: {r.status_code} {r.text}"
    return r.json()["token"], r.json()["user"]


def create_devotee():
    suffix = uuid.uuid4().hex[:8]
    mobile = f"98{int(time.time()) % 100000000:08d}"[:10]
    email = f"ravi.kumar.{suffix}@example.com"
    payload = {
        "full_name": "Ravi Kumar",
        "mobile": mobile,
        "email": email,
        "address": "12 Temple Street",
        "city": "Chennai",
        "pincode": "600001",
        "password": "Devotee@123",
    }
    r = requests.post(f"{BASE}/auth/register", json=payload, timeout=15)
    assert r.status_code == 200, f"register failed: {r.status_code} {r.text}"
    otp = r.json()["otp_mock"]
    r2 = requests.post(f"{BASE}/auth/verify-otp", json={"mobile": mobile, "otp": otp}, timeout=15)
    assert r2.status_code == 200, f"verify-otp failed: {r2.status_code} {r2.text}"
    data = r2.json()
    return data["token"], data["user"], mobile


def test_push_token_auth_required():
    r = requests.post(f"{BASE}/users/push-token", json={"token": "ExponentPushToken[abc]", "platform": "ios"}, timeout=10)
    record("POST /users/push-token requires auth", r.status_code in (401, 403), f"got {r.status_code}")

    r2 = requests.delete(f"{BASE}/users/push-token", json={"token": "ExponentPushToken[abc]"}, timeout=10)
    record("DELETE /users/push-token requires auth", r2.status_code in (401, 403), f"got {r2.status_code}")

    r3 = requests.post(f"{BASE}/users/push-test", json={}, timeout=10)
    record("POST /users/push-test requires auth", r3.status_code in (401, 403), f"got {r3.status_code}")


def test_push_token_crud_and_upsert(token):
    fake_token = f"ExponentPushToken[test-{uuid.uuid4().hex[:12]}]"
    r = requests.post(f"{BASE}/users/push-token", json={"token": fake_token, "platform": "ios"}, headers=hdr(token), timeout=10)
    ok1 = r.status_code == 200 and r.json().get("ok") is True
    record("POST /users/push-token register (1st call)", ok1, f"{r.status_code} {r.text[:120]}")

    # Second call — upsert
    r2 = requests.post(f"{BASE}/users/push-token", json={"token": fake_token, "platform": "ios"}, headers=hdr(token), timeout=10)
    ok2 = r2.status_code == 200 and r2.json().get("ok") is True
    record("POST /users/push-token register (2nd call upsert)", ok2, f"{r2.status_code} {r2.text[:120]}")

    # Add another different token
    fake_token2 = f"ExponentPushToken[test-{uuid.uuid4().hex[:12]}]"
    r_add2 = requests.post(f"{BASE}/users/push-token", json={"token": fake_token2, "platform": "android"}, headers=hdr(token), timeout=10)
    record("POST /users/push-token (second distinct token)", r_add2.status_code == 200, f"{r_add2.status_code}")

    return fake_token, fake_token2


def test_push_test_with_tokens(token):
    r = requests.post(f"{BASE}/users/push-test", json={}, headers=hdr(token), timeout=30)
    if r.status_code != 200:
        record("POST /users/push-test returns 200", False, f"{r.status_code} {r.text[:200]}")
        return
    body = r.json()
    # Expected: {ok:true, sent:<n>, invalid:0, errors:[...], total:<n>}
    ok = (
        body.get("ok") is True
        and "sent" in body
        and "invalid" in body
        and "errors" in body
        and "total" in body
    )
    record(
        "POST /users/push-test response shape (ok/sent/invalid/errors/total)",
        ok,
        f"body={body}",
    )


def test_push_test_no_tokens():
    # Create a brand new devotee (no tokens registered yet) and call push-test
    tok, _user, _mobile = create_devotee()
    r = requests.post(f"{BASE}/users/push-test", json={}, headers=hdr(tok), timeout=15)
    if r.status_code != 200:
        record("POST /users/push-test (no tokens) returns 200", False, f"{r.status_code} {r.text[:200]}")
        return
    body = r.json()
    ok = body.get("ok") is False and body.get("sent") == 0 and body.get("reason") == "no tokens registered"
    record("POST /users/push-test (no tokens) response correct", ok, f"body={body}")


def test_delete_push_token(token, fake_token):
    r = requests.delete(f"{BASE}/users/push-token", json={"token": fake_token}, headers=hdr(token), timeout=10)
    record(
        "DELETE /users/push-token ok",
        r.status_code == 200 and r.json().get("ok") is True,
        f"{r.status_code} {r.text[:120]}",
    )
    # Delete same again — should still ok (idempotent-ish)
    r2 = requests.delete(f"{BASE}/users/push-token", json={"token": fake_token}, headers=hdr(token), timeout=10)
    record(
        "DELETE /users/push-token idempotent",
        r2.status_code == 200 and r2.json().get("ok") is True,
        f"{r2.status_code}",
    )


def test_booking_confirm_payment_with_push(devotee_token):
    # Register a push token first so push path is exercised
    fake_token = f"ExponentPushToken[book-{uuid.uuid4().hex[:10]}]"
    requests.post(f"{BASE}/users/push-token", json={"token": fake_token, "platform": "ios"}, headers=hdr(devotee_token), timeout=10)

    # Pick any pooja
    r = requests.get(f"{BASE}/poojas", timeout=10)
    if r.status_code != 200 or not r.json():
        record("GET /poojas for booking test", False, f"{r.status_code}")
        return
    pooja = r.json()[0]

    # Create booking
    b = requests.post(
        f"{BASE}/bookings",
        json={"pooja_id": pooja["id"], "devotee_name": "Ravi Kumar", "gotra": "Kashyapa", "nakshatra": "Rohini", "notes": "Please chant loudly"},
        headers=hdr(devotee_token),
        timeout=15,
    )
    if b.status_code != 200:
        record("POST /bookings create", False, f"{b.status_code} {b.text[:200]}")
        return
    booking = b.json()
    record("POST /bookings create", True, f"id={booking['id']}")

    # Confirm payment — push will fire-and-forget; must NOT block/fail
    start = time.time()
    c = requests.post(
        f"{BASE}/bookings/confirm-payment",
        json={"booking_id": booking["id"]},
        headers=hdr(devotee_token),
        timeout=30,
    )
    elapsed = time.time() - start
    if c.status_code != 200:
        record("POST /bookings/confirm-payment", False, f"{c.status_code} {c.text[:200]}")
        return
    upd = c.json()
    ok = (
        upd.get("status") == "confirmed"
        and upd.get("payment_status") == "paid"
        and upd.get("razorpay_payment_id")
    )
    record(
        "POST /bookings/confirm-payment — status=confirmed, payment_status=paid",
        ok,
        f"elapsed={elapsed:.2f}s status={upd.get('status')} payment_status={upd.get('payment_status')}",
    )


def test_live_streams(admin_token):
    # Get a temple to associate with
    r = requests.get(f"{BASE}/temples", timeout=10)
    if r.status_code != 200 or not r.json():
        record("GET /temples for livestream test", False, f"{r.status_code}")
        return
    temple = r.json()[0]

    # Create a live stream with is_live=True (should trigger push but not raise)
    payload = {
        "temple_id": temple["id"],
        "title": f"Test Live Seva {uuid.uuid4().hex[:6]}",
        "stream_url": "https://example.com/stream.m3u8",
        "is_paid_only": False,
        "is_live": True,
    }
    c = requests.post(f"{BASE}/live-streams", json=payload, headers=hdr(admin_token), timeout=30)
    if c.status_code != 200:
        record("POST /live-streams (is_live=true)", False, f"{c.status_code} {c.text[:200]}")
        return
    created = c.json()
    ok_create = (
        created.get("id")
        and created.get("title") == payload["title"]
        and created.get("stream_url") == payload["stream_url"]
        and created.get("is_live") is True
        and created.get("temple_id") == temple["id"]
    )
    record("POST /live-streams CRUD response fields preserved", ok_create, f"id={created.get('id')}")

    # Create another as is_live=False, then toggle True (should fire push too)
    payload2 = {
        "temple_id": temple["id"],
        "title": f"Test Toggle Stream {uuid.uuid4().hex[:6]}",
        "stream_url": "https://example.com/stream2.m3u8",
        "is_paid_only": True,
        "is_live": False,
    }
    c2 = requests.post(f"{BASE}/live-streams", json=payload2, headers=hdr(admin_token), timeout=30)
    if c2.status_code != 200:
        record("POST /live-streams (is_live=false)", False, f"{c2.status_code} {c2.text[:200]}")
        return
    created2 = c2.json()

    # Now update to is_live=True
    payload2_upd = {**payload2, "is_live": True}
    u = requests.put(f"{BASE}/live-streams/{created2['id']}", json=payload2_upd, headers=hdr(admin_token), timeout=30)
    if u.status_code != 200:
        record("PUT /live-streams toggle is_live 0→1", False, f"{u.status_code} {u.text[:200]}")
        return
    updated = u.json()
    ok_upd = (
        updated.get("id") == created2["id"]
        and updated.get("is_live") is True
        and updated.get("title") == payload2["title"]
        and updated.get("stream_url") == payload2["stream_url"]
    )
    record("PUT /live-streams toggle is_live 0→1 (fields preserved, no raise)", ok_upd, f"is_live={updated.get('is_live')}")

    # Cleanup
    requests.delete(f"{BASE}/live-streams/{created['id']}", headers=hdr(admin_token), timeout=10)
    requests.delete(f"{BASE}/live-streams/{created2['id']}", headers=hdr(admin_token), timeout=10)


def test_regression_sanity(admin_token):
    endpoints = [
        ("GET /auth/me", "GET", "/auth/me", True),
        ("GET /temples", "GET", "/temples", False),
        ("GET /poojas", "GET", "/poojas", False),
        ("GET /live-streams", "GET", "/live-streams", False),
        ("GET /admin/stats", "GET", "/admin/stats", True),
    ]
    for name, method, path, auth in endpoints:
        headers = hdr(admin_token) if auth else {}
        r = requests.request(method, f"{BASE}{path}", headers=headers, timeout=15)
        record(f"{name} → 200", r.status_code == 200, f"{r.status_code}")


def main():
    print(f"Testing against {BASE}")
    try:
        admin_token, _admin = admin_login()
    except AssertionError as e:
        print(f"FATAL: {e}")
        sys.exit(1)
    record("Admin login", True, "got token")

    # 1) Auth required on push endpoints
    test_push_token_auth_required()

    # 2) Create devotee
    devotee_token, _devotee, _dev_mobile = create_devotee()
    record("Devotee register + verify-otp", True, "got token")

    # 3) Push-token register/upsert
    fake_token, fake_token2 = test_push_token_crud_and_upsert(devotee_token)

    # 4) Push-test with tokens
    test_push_test_with_tokens(devotee_token)

    # 5) Push-test no tokens
    test_push_test_no_tokens()

    # 6) Delete push token
    test_delete_push_token(devotee_token, fake_token)

    # 7) Booking confirm payment (with push fire-and-forget)
    test_booking_confirm_payment_with_push(devotee_token)

    # 8) Live stream create + toggle
    test_live_streams(admin_token)

    # 9) Regression
    test_regression_sanity(admin_token)

    # Summary
    print("\n====== SUMMARY ======")
    passed = sum(1 for _, ok, _ in results if ok)
    failed = [r for r in results if not r[1]]
    print(f"{passed}/{len(results)} passed")
    for name, ok, detail in results:
        mark = "OK" if ok else "FAIL"
        print(f"  [{mark}] {name} — {detail}")
    if failed:
        sys.exit(2)


if __name__ == "__main__":
    main()
