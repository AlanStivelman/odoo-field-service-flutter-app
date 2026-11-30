# Taqnix Field Service: mobile API contract (v1)

Base URL: `https://<odoo>/api/fsm/v1`. JSON in and out (`Content-Type: application/json`). Times are ISO 8601 UTC strings (`2026-10-26T09:30:00Z`).
Authenticated calls send `Authorization: Bearer <token>`. Errors: HTTP status + `{"error": {"code": "...", "message": "..."}}`
(`401 unauthorized`, `403 forbidden`, `404 not_found`, `400 bad_request`, `409 conflict`, `429 too_many_requests`).
`Accept-Language` selects the language of server texts. Ids are Odoo integer ids. Every client-made record carries a `uuid` (v4); the server
never applies the same op uuid twice (idempotent sync).

## 1. Session

| Call | Body | Answer |
|---|---|---|
| `GET /ping` (no auth) | | `{ok:true, api_version:1, server_time}` |
| `POST /auth/login` | `{login, password, device:{id, name, platform:'android'\|'ios', app_version, push_token?}}` | `{token, user:{id, name, email, employee_id, team_ids:[], image_url}, config}` |
| `POST /auth/logout` | | `{ok:true}` |
| `POST /auth/push-token` | `{push_token, platform}` | `{ok:true}` |
| `GET /auth/me` | | `{user, config}` |
| `GET /config` | | `config` |

Only Odoo internal users of the group *Field service: technician* may sign in (`403 not_technician` otherwise).

`config` (changes rarely, refresh at every login and every 6 hours):
```json
{
 "company": {"name": "Acme", "currency": {"symbol": "$", "position": "before", "decimals": 2, "code": "USD"}},
 "features": {"signature_required": true, "photos_before_required": false, "photos_after_required": false, "checklist_required": false,
              "allow_create_orders": false, "allow_add_products": true, "allow_edit_price": false, "show_prices": true,
              "invoice": {"create": true, "post": false, "send": true}, "allow_decline": true, "allow_negative_van_stock": true,
              "late_edit_hours": 24},
 "hold_reasons": [{"id": 1, "name": "Lunch break", "code": "break", "requires_note": false, "pauses_timer": true}],
 "service_types": [{"id": 1, "name": "HVAC repair", "color": "#2563eb", "default_minutes": 90, "billing_mode": "time", "checklist": [{"id": 1, "name": "Check filters", "required": true}]}],
 "tracking": {"mode": "on_shift", "interval_moving_s": 30, "interval_idle_s": 300, "distance_filter_m": 25, "low_battery_pct": 20,
              "work_start": 7.0, "work_end": 19.0, "batch_size": 100, "privacy_text": "..."},
 "geofence": {"enabled": true, "radius_m": 100, "action": "prompt", "dwell_s": 30},
 "sync": {"poll_interval_s": 120, "photo_max_px": 1600, "photo_quality": 70},
 "map": {"tile_url": "https://tile.openstreetmap.org/{z}/{x}/{y}.png", "attribution": "© OpenStreetMap contributors"},
 "firebase": {"api_key": "", "project_id": "", "android_app_id": "", "ios_app_id": "", "sender_id": ""}
}
```
`tracking.mode`: `off`, `on_job` (only while an order is en_route/arrived/in_progress), `on_shift` (between work_start and work_end, always).

## 2. Order object
```json
{
 "id": 12, "name": "FSM/2026/0012", "state": "assigned", "state_label": "Assigned", "priority": 1,
 "service_type": {"id": 1, "name": "HVAC repair", "color": "#2563eb"},
 "customer": {"id": 7, "name": "Ahmed Trading", "phone": "+971...", "mobile": "", "email": "a@b.com"},
 "contact_name": "Mr Ahmed", "contact_phone": "+971...",
 "address": {"text": "12 Garden St, Dubai, UAE", "street": "", "street2": "", "city": "", "zip": "", "state": "", "country": ""},
 "latitude": 25.2048, "longitude": 55.2708, "geofence_radius_m": 100,
 "description": "AC not cooling", "instructions": "Call before arrival",
 "scheduled_start": "2026-10-26T09:00:00Z", "scheduled_end": "2026-10-26T10:30:00Z", "planned_minutes": 90,
 "assigned_to": {"id": 5, "name": "Sara"}, "team": "North team", "assignment_mode": "direct", "offered_until": null,
 "timer": {"running": false, "worked_seconds": 0, "running_since": null},
 "time_logs": [{"uuid": "...", "kind": "work", "started_at": "...", "ended_at": "...", "seconds": 1800, "reason": null}],
 "events": [{"uuid": "...", "from": "assigned", "to": "en_route", "at": "...", "latitude": 0, "longitude": 0, "accuracy": 8, "source": "manual", "by": "Sara"}],
 "materials": [{"uuid": "...", "id": 3, "product_id": 9, "name": "Filter 20x20", "default_code": "FLT-20", "barcode": "6291...", "qty": 2, "uom": "Units",
                "unit_price": 12.5, "billable": true, "subtotal": 25.0, "note": "", "consumed": false}],
 "photos": [{"uuid": "...", "id": 4, "kind": "before", "caption": "", "taken_at": "...", "thumb_url": "/api/fsm/v1/photos/4?size=thumb", "url": "/api/fsm/v1/photos/4"}],
 "signature": {"signer_name": "Mr Ahmed", "signed_at": "...", "url": "/api/fsm/v1/orders/12/signature"},
 "checklist": [{"id": 5, "name": "Check filters", "required": true, "done": false, "note": ""}],
 "technician_notes": "", "customer_feedback": "",
 "invoice": {"id": 31, "name": "INV/2026/0007", "state": "draft", "amount_total": 190.0, "currency": "USD", "sent_at": null, "pdf_url": "/api/fsm/v1/orders/12/invoice.pdf"},
 "estimate": {"labor_minutes": 95, "billable_minutes": 120, "labor_amount": 120.0, "materials_amount": 25.0, "fees_amount": 25.0, "total": 170.0, "currency": "USD"},
 "required": {"signature": true, "photos_before": false, "photos_after": false, "checklist": false},
 "travel_km": 0.0, "updated_at": "2026-10-26T08:00:00Z"
}
```
`state` ∈ `draft assigned en_route arrived in_progress on_hold completed cancelled`. `priority` 0 normal, 1 high, 2 urgent.
Order list items in `offers` use the same object (without `events`, `time_logs`, `photos`, `materials`) plus `distance_km`.

## 3. Sync: `POST /sync`
Request:
```json
{"device_id": "abc", "cursor": "2026-10-26T08:00:00Z", "catalog_cursor": null, "include_catalog": false,
 "location": {"lat": 25.2, "lng": 55.2},
 "ops": [{"uuid": "...", "type": "transition", "order_id": 12, "device_time": "2026-10-26T09:01:10Z", "payload": {}}]}
```
At most 200 ops per call, applied in the order sent. Answer:
```json
{"server_time": "...", "cursor": "...",
 "results": [{"uuid": "...", "status": "applied", "order_id": 12, "code": null, "message": null, "data": {}}],
 "orders": [ order, ... ], "removed_order_ids": [3], "offers": [ order, ... ],
 "catalog": {"products": [], "deleted_ids": [], "cursor": "..."}, "van_stock": [{"product_id": 9, "qty": 14.0}]}
```
* `orders`: my orders changed since `cursor` (`null` = all open and the last 7 days of completed ones). `removed_order_ids`: orders that are no longer mine (reassigned, cancelled by the dispatcher) so the app can drop or flag them.
* `offers`: orders open to me right now (assignment mode `pool` or `nearby`), recomputed on every call (needs `location`).
* `catalog` only when `include_catalog`; `van_stock` always (small).
* `results[].status`: `applied`, `duplicate` (same uuid seen before, the stored result is returned in `data`), `rejected` (see `code`), `conflict` (the server state differs; the fresh order is in `orders`).
  Codes: `not_assigned`, `order_closed`, `invalid_transition`, `missing_requirement` (message lists what: signature, photos_before, photos_after, checklist), `already_taken`, `not_allowed`, `not_found`, `insufficient_stock`, `invalid_payload`.

### Op types (`type`, payload)
| type | payload | rules |
|---|---|---|
| `transition` | `{to, lat, lng, accuracy, source:'manual'\|'geofence'\|'system', reason_id?, note?}` | `device_time` is the authoritative event time. Allowed: draft→assigned (dispatcher only), assigned→en_route, en_route→arrived, en_route→in_progress, arrived→in_progress, in_progress→on_hold, on_hold→in_progress, in_progress→completed, any open state→assigned (release job, only if setting allows), assigned/en_route/arrived/in_progress/on_hold→cancelled (dispatcher only). Completing checks the `required` flags. The server opens/closes `time_logs` from the events (work while `in_progress`, pause while `on_hold`). |
| `claim` | `{lat, lng}` | Accept an offered job: first technician wins (`already_taken`). |
| `decline` | `{reason?}` | Only if `allow_decline`; the job goes back to the pool / dispatcher. |
| `material_set` | `{line_uuid, product_id, qty, unit_price?, billable, note?, barcode?, deleted?}` | Upsert by `line_uuid` (client authoritative). `unit_price` honoured only if `allow_edit_price`. Lines become `consumed` when the order completes. |
| `photo_add` | `{photo_uuid, kind:'before'\|'after'\|'other', image_b64, caption?, lat?, lng?, taken_at}` | JPEG base64, max 6 MB decoded. |
| `signature_set` | `{signer_name, image_b64 (PNG), lat?, lng?, signed_at}` | Replaces the previous signature. |
| `notes_set` | `{technician_notes?, customer_feedback?}` | Last writer wins. |
| `checklist_set` | `{item_id, done, note?}` | |
| `order_create` | `{client_ref, customer_id? , customer?:{name, phone, email, street, city, zip, country_code}, service_type_id, description, lat?, lng?, scheduled_start?}` | Only if `allow_create_orders`; the order is created assigned to me; `data.order_id` is the new id. |
| `invoice` | `{action:'create'\|'post'\|'send', email?, message?}` | Allowed per `features.invoice`. `create` makes the draft customer invoice of the order (once); `post` confirms it; `send` posts if needed and emails the invoice with its PDF to the customer (or `email`). `data`: `{invoice_id, name, state, amount_total, sent}`. Requires the order to be completed. |

Conflict policy: assignment and state are **server-authoritative** (a rejected transition returns the server state); field data (time from event times, materials, photos, signature, notes, checklist) is **client-authoritative** and merged by uuid, newest `device_time` wins. A completed order stays editable by its technician for `late_edit_hours`.

## 4. Tracking: `POST /tracking/batch`
```json
{"points": [{"uuid": "...", "lat": 25.2, "lng": 55.2, "accuracy": 8.5, "speed": 3.2, "heading": 270, "altitude": 12,
             "battery": 76, "charging": false, "network": "wifi", "order_id": 12, "moving": true, "recorded_at": "2026-10-26T09:00:00Z"}]}
```
≤ 500 points. Answer `{"accepted": 98, "duplicates": 2, "rejected": 0, "geofence": {"order_id": 12, "action": "prompt"}|null, "next_interval_s": 30}`.
`network`: `wifi`, `cellular`, `ethernet`, `none`, `unknown`. The server also checks the geofence and may change the order state itself (when the setting says `auto_arrived` / `auto_start`).

## 5. Jobs, catalog, files
| Call | Answer |
|---|---|
| `GET /jobs/available?lat=&lng=` | `{offers:[order+distance_km]}` (same as `offers` in sync) |
| `GET /orders/<id>` | one order (full) |
| `GET /catalog/products?updated_since=&limit=200&offset=0` | `{products:[{id, name, default_code, barcode, uom, uom_id, price, category, image_url, billable_default, tracking, van_qty, updated_at}], total, server_time, deleted_ids:[]}` |
| `GET /catalog/lookup?barcode=...` | `{product}` or 404 |
| `GET /van-stock` | `{location:{id, name}, lines:[{product_id, qty}]}` |
| `GET /customers?q=` | `{customers:[{id, name, phone, email, city}]}` (≤ 20) |
| `GET /photos/<id>?size=thumb\|full` | image/jpeg |
| `GET /orders/<id>/signature` | image/png |
| `GET /orders/<id>/invoice.pdf`, `GET /orders/<id>/report.pdf` | application/pdf |

## 6. Push notifications (FCM data payload)
`{"type": "job_assigned"|"job_offered"|"job_updated"|"job_cancelled"|"geofence_arrival"|"message", "order_id": "12"}`; the app answers by syncing.
Firebase values come from `config.firebase`.


## Addendum (v1.0 clarifications)

* **Giving a job back** (`allow_release`): a `transition` op with `to: "assigned"` on a job the technician accepted (states en_route, arrived, in_progress, on_hold). The job returns to the dispatcher (or to the offer). `decline` refuses an offer, or an assigned job that has not started (`allow_decline`).
* An invoice `name` is an empty string while the invoice is a draft. Events carry `id` (and `uuid` when the app created them).
* `device_time` is ISO 8601; offsets are converted to UTC and times more than 5 minutes in the future are clamped to the server time.
* `/sync` answers at most 500 orders; when more changed, the returned `cursor` continues from the last order sent.
* The push token is the FCM registration token of the device.
* Operations on draft orders are refused (`not_assigned`); a technician cannot move an order to `draft` or `cancelled`.
