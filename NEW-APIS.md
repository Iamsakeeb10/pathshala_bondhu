# New APIs — December 2026

What is new for the **teacher app**, the **parent app** and the **admin app**. Every other endpoint is in [API.md](API.md).

| # | Method | Path | App | What |
|---|---|---|---|---|
| 1 | POST | `/v1/parent/login` | Parent | **Changed:** sign in with mobile number and password |
| 2 | POST | `/v1/teacher/device-token` | Teacher | Save the phone's push token |
| 3 | POST | `/v1/parent/device-token` | Parent | Save the phone's push token |
| 4 | POST | `/v1/teacher/logout`, `/v1/parent/logout` | Both | **Changed:** also stops push to the phone |
| 5 | GET | `/v1/teacher/progress` | Teacher | Rating sheet of a class |
| 6 | POST | `/v1/teacher/progress` | Teacher | Save ratings |
| 7 | GET | `/v1/student/progress` | Parent | Daily, weekly or monthly progress |
| 8 | GET | `/v1/progress/toppers` | Teacher, Parent | Best students of the school |
| 9 | GET | `/v1/admin/student-progress` | Admin | Toppers and every student's score |
| 10 | GET | `/v1/admin/student-progress/{student}` | Admin | Progress of one student |
| 11 | GET | `/v1/admin/dashboard` | Admin | **Changed:** home-screen summary in `stats`, faster, cached 30 s |
| 12 | GET | `/v1/admin/dashboard` | Admin | **Changed:** money fields documented; month rows carry the website table's column names |
| 13 | GET | `/v1/admin/monthly-fees/unpaid?scope=all` | Admin | **Changed:** every unpaid month in one list |
| 14 | GET | `/v1/admin/fees/collected` | Admin | **New:** monthly, admission and other fees collected (also the income list) |
| 15 | GET | `/v1/admin/monthly-fees`, `/v1/admin/expenses` | Admin | **Changed:** totals of the whole filter |
| 16 | GET | `/v1/admin/monthly-fees/class-report`, `/student-report` | Admin | **Changed:** now return data (before, only a redirect message) |

## Basics

- Base URL: `https://pathshalabondhu.top/api` (local: `http://127.0.0.1:8000/api`)
- Headers: `Accept: application/json`, `Authorization: Bearer <token>` (not for login), and `Accept-Language: bn` or `en`.
- Dates are `YYYY-MM-DD`, in Bangladesh time.
- `401`: token missing or signed out, go to login. `422`: show `errors.<field>[0]` under the field.

---

## 1. Parent login

`POST /v1/parent/login` — no token needed.

| Field | Required | Notes |
|---|---|---|
| `phone` | yes, unless `parent_id` is sent | `01711000000`, `+880 1711-000000` and Bangla digits all work |
| `password` | yes | |
| `parent_id` | no | The parent's unique ID. Needed only after a `409`. Older apps can keep signing in with `parent_id` + `password` |
| `device_id` | no | FCM token, for push notifications |

```json
{ "phone": "01711000000", "password": "123456", "device_id": "fcm-token" }
```

| Answer | Meaning | What the app should do |
|---|---|---|
| `200` | `{ "token": "...", "parent": { ... } }` | Save the token, open the home screen |
| `401` | Wrong number or password | Show `message` |
| `409` | The number and password fit more than one account, e.g. children in two schools | Show `accounts` as a list (below) |
| `422` | A field is missing or not valid | Show `errors` |
| `429` | Too many wrong passwords: 5 a minute, 30 an hour per number | Show `message`, wait `Retry-After` seconds |

The `409` answer:

```json
{
  "message": "This number has more than one account. Choose one.",
  "accounts": [
    { "parent_id": "11110001", "school": "School A", "students": ["Rahim"] },
    { "parent_id": "22220002", "school": "School B", "students": ["Karim"] }
  ]
}
```

When the parent picks one, send the same call again with its `parent_id`:

```json
{ "phone": "01711000000", "password": "123456", "parent_id": "11110001", "device_id": "fcm-token" }
```

If the parent changes `parent_phone` with `PUT /v1/parent/profile`, the new number is the one to sign in with.

---

## 2–3. Push token

- `POST /v1/teacher/device-token` with a teacher token
- `POST /v1/parent/device-token` with a parent token

Call it after login and every time Firebase gives a new token (`onTokenRefresh`).

| Field | Required | Notes |
|---|---|---|
| `device_id` | yes | FCM token, max 255 |

```json
{ "device_id": "fcm-token-from-firebase" }
```

Answer `200`:

```json
{ "success": true, "message": "Device saved." }
```

`403`: the token belongs to another kind of account. `409` (parent only): this parent has no user account, so push is not available.

What a push message contains: [API.md, "Push notifications (FCM)"](API.md#push-notifications-fcm).

## 4. Logout

`POST /v1/teacher/logout` · `POST /v1/parent/logout`

Send the phone's FCM token, so this phone gets no more push. Without it, push stops only when the account is not
signed in on any other phone.

```json
{ "device_id": "fcm-token-from-firebase" }
```

Answer: `200` with a `message`.

---

## Student progress: how it works

Teachers rate students each day. Parents see the result at once, and all parents see the toppers.

**Plan feature.** The school's plan must include **Student progress**. If not, endpoints 5 to 10 answer `403`
with a `message`: show it and hide the screen.

**What is rated.** 0 to 10 points each:

| `key` | Label |
|---|---|
| `homework` | Homework |
| `discipline` | Discipline |
| `attention` | Attention in class |
| `behaviour` | Good behaviour |
| `cleanliness` | Cleanliness |

Do not hard-code this list. Build the form from `criteria` in the answer; its labels follow `Accept-Language`.

**How `score` is counted** (0 to 100):

- One rating: the average of the points given. Homework 8 and discipline 9 make 85. What was left out does not lower the score.
- One day: the average of all teachers who rated the student that day.
- A week or month: the average of the rated days.

**Period.** Endpoints 7 to 10 take the same two query fields:

| Query | Notes |
|---|---|
| `period` | `day`, `week` (Sunday to Saturday) or `month` |
| `date` | Any day in the period, not in the future. Default today |

The answer says which days it covers in `from` and `to`.

**Rank.** For a week or month, a student is ranked only after being rated on at least half as many days as the
most-rated student of the class. Otherwise the rank is `null`. Students with the same score share a rank, and the
next score gets the next number (1, 1, 2).

---

## 5. Rating sheet (teacher)

`GET /v1/teacher/progress?class_id=5&date=2026-12-21`

| Query | Required | Notes |
|---|---|---|
| `class_id` | yes | From `GET /v1/teacher/classes` |
| `date` | no | Default today, not in the future |

`scores`, `score` and `note` are **this teacher's own** rating, `null` when not rated yet.

```json
{
  "date": "2026-12-21",
  "criteria": [
    { "key": "homework", "label": "Homework", "max": 10 },
    { "key": "discipline", "label": "Discipline", "max": 10 },
    { "key": "attention", "label": "Attention in class", "max": 10 },
    { "key": "behaviour", "label": "Good behaviour", "max": 10 },
    { "key": "cleanliness", "label": "Cleanliness", "max": 10 }
  ],
  "students": [
    {
      "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null },
      "scores": { "homework": 8, "discipline": 9 },
      "score": 85,
      "note": "Good work"
    },
    {
      "student": { "id": 42, "name": "Mita", "class": "Class 5", "roll_no": "13", "photo_url": null },
      "scores": null,
      "score": null,
      "note": null
    }
  ]
}
```

`403` not a teacher, or not in the plan · `422` see `errors`.

## 6. Save ratings (teacher)

`POST /v1/teacher/progress`

One student or a whole class, up to 200 at a time.

| Field | Required | Notes |
|---|---|---|
| `date` | no | Default today, not in the future |
| `entries[].student_id` | yes | Each student once |
| `entries[].scores` | no | `key` → whole number, 0 to 10. Leave out what was not rated |
| `entries[].note` | no | Max 500. **The parent sees it** |

```json
{
  "date": "2026-12-21",
  "entries": [
    { "student_id": 41, "scores": { "homework": 8, "discipline": 9, "behaviour": 10 }, "note": "Good work" },
    { "student_id": 42, "scores": { "homework": 6 } }
  ]
}
```

- Saving again **replaces** this teacher's whole rating of that student and day, so send all scores and the note, not only what changed.
- An entry without any score **removes** the rating, and its note with it.

Answer `200`:

```json
{ "message": "Progress saved.", "date": "2026-12-21", "saved": 2 }
```

`403` not a teacher, or not in the plan · `422` see `errors`, e.g. `entries.0.student_id` when the student is not in this school. On `422` nothing is saved.

---

## 7. My children's progress (parent)

`GET /v1/student/progress?period=week&date=2026-12-21`

| Query | Required | Notes |
|---|---|---|
| `period` | no | Default `day` |
| `date` | no | Default today |
| `student_id` | no | One child. Default all children |

```json
{
  "period": "week",
  "from": "2026-12-20",
  "to": "2026-12-26",
  "children": [
    {
      "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null },
      "score": 87.5,
      "days_rated": 2,
      "class_rank": 1,
      "criteria": [
        { "key": "homework", "label": "Homework", "max": 10, "score": 8.5 },
        { "key": "cleanliness", "label": "Cleanliness", "max": 10, "score": null }
      ],
      "days": [
        { "date": "2026-12-20", "score": 85 },
        { "date": "2026-12-21", "score": 90 }
      ],
      "notes": [
        { "date": "2026-12-21", "teacher": "Karim Sir", "note": "Good work" }
      ]
    }
  ]
}
```

| Field | Notes |
|---|---|
| `score` | 0 to 100. `null`: no teacher has rated the child in this period |
| `class_rank` | Place in the class, or `null` (see *Rank*) |
| `criteria[].score` | Average points, 0 to 10. `null`: not rated. All criteria are always listed; the sample is shortened |
| `days` | Rated days only, oldest first. Use it for the chart |

`403` not a parent, or not in the plan · `404` `student_id` is not this parent's child · `422` see `errors`.

## 8. Toppers (parent and teacher)

`GET /v1/progress/toppers?period=day`

| Query | Required | Notes |
|---|---|---|
| `period` | no | Default `day`, so without any query you get today's toppers |
| `date` | no | Default today |
| `class_id` | no | One class. Default the whole school |

```json
{
  "period": "day",
  "from": "2026-12-21",
  "to": "2026-12-21",
  "toppers": [
    {
      "rank": 1,
      "score": 96,
      "days_rated": 1,
      "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null }
    }
  ]
}
```

The first three places. Because of shared ranks there can be more than three students (50 at most). The list is empty
when nobody has been rated yet.

`403` not a parent or teacher, or not in the plan · `422` see `errors`.

---

## 9. All students (admin)

`GET /v1/admin/student-progress?period=month&class_id=5&page=1`

For the school admin, and staff whose role has **Student progress: view**. Read only.

| Query | Required | Notes |
|---|---|---|
| `period` | no | Default `day` |
| `date` | no | Default today |
| `class_id` | no | Default the whole school |
| `page` | no | 50 students a page |

Admin answers are wrapped in `success` and `data`:

```json
{
  "success": true,
  "data": {
    "filters": { "period": "month", "date": "2026-12-21", "from": "2026-12-01", "to": "2026-12-31", "class_id": "5" },
    "today": "2026-12-21",
    "classes": [ { "id": 5, "name": "Class 5" } ],
    "toppers": [
      {
        "rank": 1,
        "score": 96,
        "days_rated": 12,
        "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null }
      }
    ],
    "rated": 1,
    "students": {
      "current_page": 1,
      "last_page": 1,
      "per_page": 50,
      "total": 2,
      "data": [
        {
          "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null },
          "score": 96,
          "days_rated": 12,
          "rank": 1
        },
        {
          "student": { "id": 42, "name": "Mita", "class": "Class 5", "roll_no": "13", "photo_url": null },
          "score": null,
          "days_rated": 0,
          "rank": null
        }
      ]
    }
  }
}
```

`rated` is how many students have a score. `students` also carries the usual page links. Ranked students come first,
then those rated on too few days, then those not rated.

A wrong `period` or `date` gives no error here: the default is used instead.

## 10. One student (admin)

`GET /v1/admin/student-progress/41?period=month`

| Query | Required | Notes |
|---|---|---|
| `period` | no | Default `month` |
| `date` | no | Default today |

`data` holds `filters`, `today` and `progress`. `progress` has the same fields as one item of `children` in
[endpoint 7](#7-my-childrens-progress-parent).

`404`: the student is not in this school.

## 11. Dashboard home-screen summary (admin)

`GET /v1/admin/dashboard` (add `?refresh=1` on pull-to-refresh)

`data.stats` now also holds today's attendance, pending leave, this month's unpaid fees and the classes, so the home
screen no longer needs `student-attendance`, `teacher-attendance`, `leaves`, `monthly-fees/unpaid` or `classes`.

```json
"today_student_attendance": {"present": 18, "late": 2, "absent": 1, "leave": 0, "total": 19, "enrolled": 20, "percentage": 94.7},
"today_teacher_attendance": {"present": 1, "late": 0, "absent": 4, "leave": 0, "total": 5, "enrolled": 5, "percentage": 20},
"pending_leaves": 0,
"unpaid_fees_count": 27,
"unpaid_fees_amount": 11600,
"unpaid_fees_month": "2026-12",
"classes": [{"id": 1, "name": "Class Five", "numeric_value": 5, "students_count": 9}]
```

- `present` counts present **and** late; `total` is today's marked records without approved leave; `percentage` = present / total.
- `enrolled` is the number of students or teachers; `enrolled - total - leave` have not been marked yet.
- The unpaid figures equal `monthly-fees/unpaid` for this month and all classes (`totalCount`, `totalDue`).
- A key is `null` when the user may not open that screen (staff role, plan feature, or money figures hidden).
- The answer is kept 30 seconds per user. Send `?refresh=1` after the app saved attendance, a leave decision or a payment.

## 12-16. Money: dashboard, dues, collected fees (admin)

Every total is worked out by the server with the dashboard's own rules. Full fields and sample answers are in
[API.md](API.md) under each path.

| Screen / card | Request | Figure |
|---|---|---|
| Due this month | `monthly-fees/unpaid` | `totalDue` |
| Total due (all time) | `monthly-fees/unpaid?scope=all` | `totalDue` = dashboard `feeSummary.total_due` |
| Collected this month | `fees/collected?month=December&year=2026` | `totalCollected` = dashboard month row `total_collected` |
| Total collected (all time) | `fees/collected` | `totalCollected` = dashboard `feeSummary.total_collected` |
| Income this month | `fees/collected?month=December&year=2026` | `totalCollected` = dashboard `stats.total_income` |
| Expenses this month | `expenses?month=12&year=2026` | `totalAmount` = dashboard `stats.total_expenses` |
| Monthly fees paid | `monthly-fees?month=December&year=2026&status=paid` | `totalPaid` = month row `monthly_fee_collected` |

- Income uses the **same** rule as total collected, so there is no separate income list. Do not add `finances` and
  `monthly-fees` together: `finances` holds other-fee receipts only.
- Monthly fees count in the month they are billed for; admission and other fees in the month of their date.
- Unpaid rows now carry `month`, `year` / `payment_year`, `amount` and `discount`; `fee_amount` is still what is owed.
- With `scope=all` a student has one row per unpaid month: key rows by `id` + `year` + `month`. Key collected rows by `source` + `id`.
- `fees/collected` needs the *Fee collection* plan feature and, for staff, *Fee collection: view*.
- After saving a payment, send `?refresh=1` to the dashboard, or its cards can lag the lists by up to 30 seconds.

---

## Before these work on a server

Run `php artisan migrate`. Without it, parent login and student progress fail.
