# Pathshala Bondhu — API reference

All mobile-app APIs of the school system in one file: the **teacher app**, the **parent app**,
endpoints shared by both, and the **school admin app**.

> This file is generated. Edit `docs/admin-api/apps.md` (teacher, parent, shared parts) or
> `docs/admin-api/notes.php` (admin part), then run `php docs/admin-api/build.php`.

## Contents

1. [Basics](#1-basics)
2. [Teacher app](#2-teacher-app)
3. [Parent app](#3-parent-app)
4. [Shared by every app](#4-shared-by-every-app)
5. [School admin app](#5-school-admin-app)

---

## 1. Basics

| | |
|---|---|
| Base URL | `https://pathshalabondhu.top/api` (local: `http://127.0.0.1:8000/api`) |
| Format | JSON in, JSON out. Send `Accept: application/json` on every call. |
| Sign-in | Each app has its own login. It returns a `token`. |
| Token | Send it on every other call: `Authorization: Bearer <token>` |
| Language | `Accept-Language: bn` for Bangla messages, `en` for English. |
| Files | Calls that upload a file use `multipart/form-data`. |

### Which login to use

| App | Login | Who | Paths |
|---|---|---|---|
| Teacher app | `POST /v1/teacher/login` (email + password) | Accounts with the **teacher** role | `/v1/teacher/...` and the shared paths |
| Parent app | `POST /v1/parent/login` (mobile number + password) | Parents (one login sees all their children) | `/v1/student/...`, `/v1/online-exams/...` and the shared paths |
| Admin app | `POST /v1/admin/login` (email + password) | School admin, accountant, staff given access | `/v1/admin/...` only |

A token works only for its own app. For example, a teacher token gets `403` on `/v1/admin/...`
(unless the school admin gave that teacher **staff access**), and a parent token gets `403` on teacher paths.

### Status codes

| Code | Meaning | What the app should do |
|---|---|---|
| 200 / 201 | OK / created | Show the result. |
| 401 | Token missing, wrong or signed out | Go to the login screen. |
| 403 | Not allowed: wrong app, role, or the school's **plan** does not include the feature | Show `message`; hide the screen. |
| 404 | Not found (or belongs to another school) | Show `message`. |
| 409 | Not possible right now (e.g. exam still running) | Show `message`. |
| 422 | Form errors | Show `errors.<field>[0]` under each field. |
| 429 | Too many requests | Wait a few seconds and try again. |

A 422 answer looks like:

```json
{
  "message": "The class id field is required.",
  "errors": { "class_id": ["The class id field is required."] }
}
```

### Plan features

Some screens exist only when the school's plan includes them. When the plan does not, the call returns
`403` with a message such as *"Your plan does not include Smart attendance."* Plan-gated features in the
teacher and parent apps:

| Feature | Endpoints |
|---|---|
| Smart attendance (QR ID cards) | `/v1/teacher/smart-attendance/*` |
| Leave management | `/v1/teacher/leaves*`, `/v1/student/leaves*` |
| Online exams | `/v1/online-exams/*` |
| Student progress | `/v1/teacher/progress`, `/v1/student/progress`, `/v1/progress/toppers` |

---

## 2. Teacher app

Every teacher of the school can use these, with the token from **Teacher login**. They need no extra
permission from the school admin.

### Sign in and profile

#### `POST /v1/teacher/login` — Teacher login

No token needed.

| Field | Required | Notes |
|---|---|---|
| `email` | yes | |
| `password` | yes | |
| `device_id` | no | FCM token, for push notifications |

```json
{ "email": "teacher@school.com", "password": "secret123", "device_id": "fcm-token" }
```

Answer `200`: `{ "token": "1|abc...", "user": { "id": 5, "name": "...", "school_id": 1, "teacher": { ... } } }`
· `401` wrong email or password · `403` the account is not a teacher.

#### `POST /v1/teacher/logout` — Sign out
Revokes the token and stops push notifications to this phone. Send the phone's FCM token as `device_id`
(optional, but without it push stops only when the account is not signed in anywhere else).

```json
{ "device_id": "fcm-token-from-firebase" }
```

#### `POST /v1/teacher/device-token` — Save push-notification token
Call after login and every time Firebase gives the app a new FCM token (`onTokenRefresh`).

| Field | Required | Notes |
|---|---|---|
| `device_id` | yes | FCM token, max 255 |

```json
{ "device_id": "fcm-token-from-firebase" }
```

Answer `200`: `{ "success": true, "message": "Device saved." }` · `403` not a teacher account.

#### `GET /v1/teacher/me` — My account
The user with the teacher record.

#### `PUT /v1/teacher/profile` — Update my profile

All fields are optional; send only what changes.

| Field | Notes |
|---|---|
| `name` | max 255 |
| `email` | must be unique |
| `password` + `password_confirmation` | min 8 |
| `department`, `specialization` | max 255 |
| `bio` | max 1000 |

### Classes and students

#### `GET /v1/teacher/classes` — Classes of my school
#### `GET /v1/teacher/academic-sessions` — Academic sessions (years)

#### `GET /v1/teacher/students` — Students of a class

| Query | Required |
|---|---|
| `class_id` | yes |
| `academic_session_id` | no |

### Student attendance (by hand)

#### `GET /v1/teacher/attendance` — Attendance sheet of a class for a day

| Query | Required |
|---|---|
| `class_id` | yes |
| `date` | yes, `YYYY-MM-DD` |
| `academic_session_id` | no |

#### `POST /v1/teacher/attendance` — Save the attendance sheet

```json
{
  "class_id": 3,
  "academic_session_id": 1,
  "date": "2026-12-20",
  "attendances": [
    { "student_id": 41, "status": "present" },
    { "student_id": 42, "status": "absent", "remarks": "Sick" }
  ]
}
```

`status`: `present`, `absent`, `late`, `leave`, `excused`. A student already marked by a QR scan keeps the
scan unless the teacher changes their status.

### Smart attendance (QR ID card scan)

Needs the **Smart attendance** plan feature. **Any teacher of the school** may scan **any student of the
same school**; no staff permission is needed. Each scan stores the date, the time (`marked_at`) and the
teacher who scanned (`marked_by`). Limit: 120 scans per minute.

#### `POST /v1/teacher/smart-attendance/scan` — Scan a student's card

| Field | Required | Notes |
|---|---|---|
| `qr` | yes | The text read from the QR code: the full link (`https://.../smart-attendance/s/AbC123...`) or just the token |

```json
{ "qr": "https://pathshalabondhu.top/smart-attendance/s/Xy7Kp2Qa9LmN" }
```

| Answer | Meaning |
|---|---|
| `201` `result: "marked"` | Marked present now |
| `200` `result: "already"` | Was already present today (nothing changed) |
| `404` `result: "invalid"` | Not a student card of this school |
| `403` | Not a teacher, or the plan does not include Smart attendance |
| `422` | Cannot be marked: admitted after today, left the school (TC issued), or no current academic session. The reason is in `errors.qr[0]` |

```json
{
  "result": "marked",
  "message": "Rahim marked present.",
  "student": { "id": 41, "student_id": "S-2026-041", "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": "https://.../storage/avatars/41.jpg" },
  "attendance": { "id": 900, "date": "2026-12-20", "status": "present", "marked_at": "2026-12-20T08:01:12+06:00", "marked_by": "Karim Sir", "source": "app" }
}
```

#### `GET /v1/teacher/smart-attendance/today` — Today's scans

| Query | Notes |
|---|---|
| `mine=1` | Only my scans |

Answer: `{ "date": "2026-12-20", "total": 2, "scans": [ { "student": {...}, "status": "present", "marked_at": "...", "marked_by": "...", "source": "app" } ] }`

### My own attendance

#### `GET /v1/teacher/my-attendance` — My attendance history

All filters are optional: `start_date`, `end_date`, `month` (1–12), `year`, `status`
(`present`, `absent`, `late`, `leave`), `academic_session_id`.

### Teacher attendance

Always the teacher's own school: a `school_id` sent by the app is ignored. Parent tokens get `403`.

#### `GET /v1/teacher-attendance/by-date` — Teacher attendance of a day
Query: `date` (required), `status`. A teacher only sees their own record.

#### `GET /v1/teacher-attendance/by-date-range`
Query: `start_date`, `end_date` (required), `status`.

#### `GET /v1/teacher-attendance/summary`
Query: `date` (required). Totals present / absent / leave for the school.

#### `POST /v1/teacher-attendance/mark` — Mark one teacher

```json
{ "teacher_id": 2, "date": "2026-12-20", "status": "present", "check_in_time": "08:00", "check_out_time": "14:00", "remarks": "" }
```

#### `POST /v1/teacher-attendance/bulk-mark` — Mark many teachers
`{ "date": "2026-12-20", "attendances": [ { "teacher_id": 2, "status": "present" } ] }`

### Student progress (daily rating, plan feature: Student progress)

A teacher rates students each day on homework, discipline and good habits, 0 to 10 points each. Parents see the
result at once. When several teachers rate a student on one day, the day's score is their average.

#### `GET /v1/teacher/progress` — Rating sheet of a class

| Query | Required | Notes |
|---|---|---|
| `class_id` | yes | |
| `date` | no | `YYYY-MM-DD`, default today, not in the future |

Build the form from `criteria`. `scores`, `score` and `note` are this teacher's own rating, `null` when not rated yet.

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
      "scores": { "homework": 8, "discipline": 9 }, "score": 85, "note": "Good work"
    }
  ]
}
```

#### `POST /v1/teacher/progress` — Save ratings

One student or a whole class (up to 200). Saving again replaces this teacher's rating of that day.

| Field | Required | Notes |
|---|---|---|
| `date` | no | default today |
| `entries[].student_id` | yes | |
| `entries[].scores` | no | criterion key → 0 to 10. Leave out what was not rated; it does not lower the score. No scores at all removes the rating |
| `entries[].note` | no | max 500, shown to the parent |

```json
{
  "date": "2026-12-21",
  "entries": [
    { "student_id": 41, "scores": { "homework": 8, "discipline": 9, "behaviour": 10 }, "note": "Good work" }
  ]
}
```

Answer `200`: `{ "message": "Progress saved.", "date": "2026-12-21", "saved": 1 }` · `403` not a teacher · `422` see `errors`.

### Routine

#### `GET /v1/teacher/routines` — My class routine
Query: `academic_session_id`, `day` (`Sunday` … `Saturday`), both optional.

### Diary (homework)

A teacher can write a diary for any class of their own school, the same as attendance; no class-routine entry is needed. A class, subject or session from another school is refused with `422` and `errors.<field>`.

#### `GET /v1/teacher/diary-options` — Classes and subjects for the diary form
Use this to fill the class and subject pickers. Classes and subjects in the teacher's own routine come first with `in_my_routine: true`. A class with no subjects linked lists every subject of the school.

```json
{
  "current_session": { "id": 4, "title": "2026", "is_current": true },
  "classes": [
    { "id": 10, "name": "Four", "in_my_routine": true,
      "subjects": [ { "id": 6, "name": "English", "code": null, "in_my_routine": true } ] }
  ]
}
```

#### `GET /v1/teacher/diaries` — My diaries
Filters: `class_id`, `academic_session_id`, `from_date`, `to_date`, `status`.

#### `GET /v1/teacher/diaries/{id}` — One diary

#### `POST /v1/teacher/diaries` — Write a diary
`multipart/form-data` when attaching a file.

| Field | Required | Notes |
|---|---|---|
| `class_id`, `academic_session_id`, `subject_id` | yes | |
| `diary_date` | yes | `YYYY-MM-DD` |
| `submission_date` | no | on or after `diary_date` |
| `title` | yes | max 255 |
| `description` | yes | max 5000 |
| `attachment` | no | pdf, doc, docx, xls, xlsx, max 5 MB |
| `status` | no | `draft` or `published` |

#### `PUT /v1/teacher/diaries/{id}` — Edit a diary
Same fields, all optional.

#### `DELETE /v1/teacher/diaries/{id}` — Delete a diary

### Leave (plan feature: Leave management)

#### `GET /v1/teacher/leaves` — My leave types and applications
`types[]` holds each type with `days_per_year`, `used` and `remaining`; `leaves[]` holds my applications.

#### `POST /v1/teacher/leaves` — Apply for leave

```json
{ "leave_type_id": 1, "start_date": "2026-12-22", "end_date": "2026-12-23", "reason": "Family program" }
```

`leave_type_id` is required when the school has leave types. Answer `201` with the pending leave.

#### `POST /v1/teacher/leaves/{leave}/cancel` — Cancel a pending application

### Question bank

| Method | Path | What |
|---|---|---|
| GET | `/v1/questions` | My questions |
| POST | `/v1/questions` | Add a question |
| GET | `/v1/questions/{id}` | One question |
| PUT | `/v1/questions/{id}` | Edit |
| DELETE | `/v1/questions/{id}` | Delete |

Body for add or edit: `class_id`, `subject_id`, `question_type` (`mcq`, `true_false`, `short_answer`, `essay`,
`matching`, `fill_blank`, `math_problem`, `creative`), `question_text`, `marks` (min 0.5), and
`options[]` (`{ "text": "...", "is_correct": true }`) for `mcq` and `matching`, or
`correct_answer` (`True` / `False`) for `true_false`.

#### `GET /v1/classes`, `GET /v1/subjects` — Lists for the question form

---

## 3. Parent app

Sign in with the **mobile number** the school saved for the parent, and the password. One login covers all of the parent's children:
most answers return a list with one entry per child (`student_id`, name, class, and the data).

### Sign in and profile

#### `POST /v1/parent/login` — Parent login

No token needed.

| Field | Required | Notes |
|---|---|---|
| `phone` | yes, unless `parent_id` is sent | Mobile number. `01711000000`, `+880 1711-000000` and Bangla digits all work |
| `password` | yes | |
| `parent_id` | no | The parent's unique ID. Older apps may keep signing in with this and `password` |
| `device_id` | no | FCM token for push notifications |

```json
{ "phone": "01711000000", "password": "123456", "device_id": "fcm-token" }
```

| Answer | Meaning |
|---|---|
| `200` | `{ "token": "...", "parent": { ... } }` |
| `401` | Wrong number or password |
| `409` | The number and password fit more than one account (e.g. children in two schools). Show `accounts`, then send the same call again with the chosen `parent_id` added |
| `429` | Too many wrong passwords (5 a minute, 30 an hour per number). Wait `Retry-After` seconds |

```json
{
  "message": "This number has more than one account. Choose one.",
  "accounts": [
    { "parent_id": "11110001", "school": "School A", "students": ["Rahim"] },
    { "parent_id": "22220002", "school": "School B", "students": ["Karim"] }
  ]
}
```

#### `POST /v1/parent/logout` — Sign out
Revokes the token and stops push notifications to this phone. Send the phone's FCM token as `device_id`
(optional, but without it push stops only when the account is not signed in anywhere else).

```json
{ "device_id": "fcm-token-from-firebase" }
```

#### `POST /v1/parent/device-token` — Save push-notification token
Call after login and every time Firebase gives the app a new FCM token (`onTokenRefresh`).

| Field | Required | Notes |
|---|---|---|
| `device_id` | yes | FCM token, max 255 |

```json
{ "device_id": "fcm-token-from-firebase" }
```

Answer `200`: `{ "success": true, "message": "Device saved." }` · `403` not a parent account · `409` the parent has no user account.

#### `GET /v1/parent/me` — My account
#### `GET /v1/parent/students` — My children

#### `PUT /v1/parent/profile` — Update profile
Optional: `father_name`, `mother_name`, `father_job`, `mother_job`, `parent_phone`, `address`,
`password` + `password_confirmation` (min 8). Changing `parent_phone` changes the number used to sign in.

### My children's school life

| Method | Path | What | Query |
|---|---|---|---|
| GET | `/v1/student/attendance` | Attendance of a month, per child | `month` (1–12), `year` |
| GET | `/v1/student/fees/monthly` | Monthly fees of a year: paid and due, per child | `year` |
| GET | `/v1/student/diaries` | Homework diaries | `date` |
| GET | `/v1/student/result` | Exam results | |
| GET | `/v1/routines` | Class routine | |
| GET | `/v1/exam-routines` | Exam routine | |
| GET | `/v1/booklist` | Book list of the class | |

Month and year default to now.

### Progress (plan feature: Student progress)

#### `GET /v1/student/progress` — Daily, weekly or monthly progress

| Query | Notes |
|---|---|
| `period` | `day` (default), `week` (Sunday to Saturday) or `month` |
| `date` | Any day in the period, `YYYY-MM-DD`, default today |
| `student_id` | One child; default all children |

`score` is 0 to 100, `null` when no teacher has rated the child in the period. `days` is for the chart.
`class_rank` is `null` when the child has too few rated days (see *Toppers* in section 4).

```json
{
  "period": "week", "from": "2026-12-20", "to": "2026-12-26",
  "children": [
    {
      "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null },
      "score": 87.5, "days_rated": 2, "class_rank": 1,
      "criteria": [ { "key": "homework", "label": "Homework", "max": 10, "score": 8.5 } ],
      "days": [ { "date": "2026-12-20", "score": 85 }, { "date": "2026-12-21", "score": 90 } ],
      "notes": [ { "date": "2026-12-21", "teacher": "Karim Sir", "note": "Good work" } ]
    }
  ]
}
```

### Leave for a child (plan feature: Leave management)

| Method | Path | Body |
|---|---|---|
| GET | `/v1/student/leaves` | — |
| POST | `/v1/student/leaves` | `student_id`, `leave_type_id`, `start_date`, `end_date`, `reason` |
| POST | `/v1/student/leaves/{leave}/cancel` | — |

### Online exams (plan feature: Online exams)

The child sits the exam in the parent app. **Every call takes `student_id`** (query for GET, body for POST).

| Method | Path | What |
|---|---|---|
| GET | `/v1/online-exams?student_id=` | Exams of the child's class, with the attempt state |
| GET | `/v1/online-exams/{exam}?student_id=` | Details and instructions |
| POST | `/v1/online-exams/{exam}/start` | Start (or resume). Returns the questions and `seconds_left` |
| POST | `/v1/online-exams/{exam}/answer` | Save one answer: `question_id`, `option_id` (null clears it) |
| POST | `/v1/online-exams/{exam}/submit` | Hand in. Optional `answers`: `{ "<question_id>": <option_id> }` |
| GET | `/v1/online-exams/{exam}/result?student_id=` | Score and answers. `409` while the exam is still running |

Save each answer as it is chosen. When time runs out the exam is handed in automatically.

---

## 4. Shared by every app

### Notifications

| Method | Path | What |
|---|---|---|
| GET | `/v1/notifications` | All, paginated (`per_page`, `type`) |
| GET | `/v1/notifications/unread` | Unread only |
| GET | `/v1/notifications/unread/count` | Badge count |
| GET | `/v1/notifications/{id}` | One notification |
| POST | `/v1/notifications/{id}/mark-read` | Mark one as read |
| POST | `/v1/notifications/mark-multiple-read` | `notification_ids: [1, 2]` |
| POST | `/v1/notifications/mark-all-read` | Mark all as read |
| DELETE | `/v1/notifications/{id}` | Delete one |
| DELETE | `/v1/notifications/delete-multiple` | `notification_ids: [1, 2]` |
| DELETE | `/v1/notifications/delete-all-read` | Delete all read ones |

A push notification is listed here even when the user had no phone registered at the time.

### Push notifications (FCM)

What the phone receives when the school sends a notification (`POST /v1/admin/notifications/send`).
Each message has both `notification` (title, body) and `data`. Every `data` value is a **string**.

```json
{
  "message": {
    "token": "<device FCM token>",
    "notification": { "title": "Holiday", "body": "School is closed tomorrow." },
    "data": {
      "type": "announcement",
      "user_id": "45",
      "school_id": "1",
      "class_id": "3",
      "delivery_channel": "push"
    }
  }
}
```

| `data` key | Notes |
|---|---|
| `type` | The `notification_type` sent by the admin; `announcement` when not given |
| `user_id` | User who receives it |
| `school_id` | School that sent it |
| `class_id` | Class ID when one was sent, otherwise an empty string `""` |
| `delivery_channel` | `push` or `both` |

There is no `route` key, so choose the screen from `type`. No Android `channel_id` or `priority` is set: set the
app's default channel with `com.google.firebase.messaging.default_notification_channel_id` in `AndroidManifest.xml`.

### Toppers (plan feature: Student progress)

#### `GET /v1/progress/toppers` — Best students of the school

For every parent and teacher of the school.

| Query | Notes |
|---|---|
| `period`, `date` | As in `GET /v1/student/progress`; without them, today's toppers |
| `class_id` | Only one class; default the whole school |

The first three places. Students with the same score share a place, so there can be more than three (50 at most).
For a week or month, a student needs ratings on at least half as many days as the most-rated student of the class.

```json
{
  "period": "day", "from": "2026-12-21", "to": "2026-12-21",
  "toppers": [
    { "rank": 1, "score": 96, "days_rated": 1, "student": { "id": 41, "name": "Rahim", "class": "Class 5", "roll_no": "12", "photo_url": null } }
  ]
}
```

### App update check

#### `POST /app/check-update` — No token needed

| Field | Required | Notes |
|---|---|---|
| `current_version_code` | yes | integer build number |
| `platform` | yes | `android` or `ios` |
| `current_version` | no | e.g. `1.4.0` |
| `android_version` | no | 1–15 |
| `device_abi` | no | `arm64-v8a`, `armeabi-v7a`, `x86` |

Tells the app whether a newer version exists and whether the update is `force` or `optional`.

### Other

| Method | Path | What |
|---|---|---|
| GET | `/verify-token` | Check that the token is still valid |
| GET | `/v1/teachers` | Teachers of my school (`search`, `per_page` up to 100). Not for parent tokens (`403`) |
| GET | `/v1/parents` | Parents of my school (`search`, `per_page` up to 100). Not for parent tokens (`403`) |

---

## 5. School admin app

The admin app mirrors the website's school-admin pages, so every page of the website has an API here.
Sign in with `POST /v1/admin/login`. Who may call what:

- **Admin** = school admin, **Accountant** = accountant role.
- **Staff** = an employee the school admin gave a staff role (Staff & HR › Staff roles). The role
  decides which modules they can view, create, edit or delete; `GET /v1/admin/me` returns it in `access`.
- **Plan**: the call returns `403` when the school's plan does not include that feature.

A teacher who also scans QR cards should use the teacher app's
[`/v1/teacher/smart-attendance/scan`](#smart-attendance-qr-id-card-scan), which every teacher may use.
The admin path `/v1/admin/smart-attendance/scan` is for the admin and for staff given access.

The interactive guide with sample answers is at `/docs/admin-api` (and `docs/admin-api/index.html`).

### Admin endpoints (291)

Paths start with `/v1/admin`. Built 22 December 2026 from the endpoint snapshot.

- [Sign in](#51-sign-in)
- [Account](#52-account)
- [School](#53-school)
- [Academic setup](#54-academic-setup)
- [Students](#55-students)
- [Teachers & staff](#56-teachers--staff)
- [Staff access](#57-staff-access)
- [Parents](#58-parents)
- [Attendance](#59-attendance)
- [Exams & results](#510-exams--results)
- [Classroom](#511-classroom)
- [Finance](#512-finance)
- [Notifications](#513-notifications)

### 5.1 Sign in

#### `POST /v1/admin/device-token` — Save push-notification token

Who: Admin, Accountant

Call when Firebase gives the app a new FCM token.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `device_id` | body | string | required | max 500 chars |

```json
{
    "device_id": "fcm-token-from-firebase"
}
```

#### `POST /v1/admin/login` — Sign in

Who: Admin, Accountant

Exchange the admin's email and password for a token. Send the token as `Authorization: Bearer <token>` on every other call. Only **school admins**, **accountants** and **staff given access** (see *Who can do what*) of an **active** school can sign in; teachers and parents use their own apps unless the admin gave them staff access. Limited to 10 attempts per minute. Pass `device_id` (the FCM token) to receive push notifications.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `email` | body | email | required |  |
| `password` | body | string | required |  |
| `device_name` | body | string | optional | max 100 chars |
| `device_id` | body | string | optional | max 500 chars |

```json
{
    "email": "admin@school.com",
    "password": "secret123",
    "device_name": "Pixel 7",
    "device_id": "fcm-token-from-firebase"
}
```

#### `POST /v1/admin/logout` — Sign out

Who: Admin, Accountant

Revokes the token used for the call.

#### `GET /v1/admin/me` — Who am I (profile, school, features, menu)

Who: Admin, Accountant

Call on app start. `features` lists the plan features the school has (hide screens that are not in it). `menu` is the website's sidebar for this user, with `api_path` for each item: build the app's home screen from it and it will match what the user may open. `access` is `null` for the admin and the accountant; for staff it holds their `role`, `permissions` (module → view/create/edit/delete), `see_finance` (hide money figures when false) and `denied_routes`.

### 5.2 Account

#### `GET /v1/admin/dashboard` — Dashboard

Who: Admin, Accountant, staff with **Admin only**

Counts, income vs expense trend, fee collection summary and recent sign-ups, as on the website's dashboard.

#### `PUT /v1/admin/password` — Change my password

Who: Admin, Accountant, staff with **Admin only**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `current_password` | body | string | required | the current password |
| `password` | body | string | required | send password_confirmation too · different from current_password |

```json
{
    "current_password": "old-pass",
    "password": "NewPass123!",
    "password_confirmation": "NewPass123!"
}
```

#### `GET /v1/admin/profile` — My profile

Who: Admin, Accountant, staff with **Admin only**

#### `PATCH /v1/admin/profile` — Update my name and email

Who: Admin, Accountant, staff with **Admin only**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `email` | body | email | required | lower case · max 255 chars · must be unique |

```json
{
    "name": "Head Master",
    "email": "admin@school.com"
}
```

### 5.3 School

#### `GET /v1/admin/school-media` — School media (gallery, banners)

Who: Admin, staff with **Admin only**

#### `POST /v1/admin/school-media` — Upload school media

Who: Admin, staff with **Admin only**

multipart/form-data.

#### `DELETE /v1/admin/school-media/{school_medium}` — Delete a media file

Who: Admin, staff with **Admin only**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `school_medium` | path | integer | required | id |

#### `GET /v1/admin/school/profile` — School profile

Who: Admin, staff with **Admin only**

#### `PUT /v1/admin/school/profile` — Update school profile (and logo)

Who: Admin, staff with **Admin only** · Send as `multipart/form-data`

To change the logo send **multipart/form-data** with `POST` and `_method=PUT` (see "Uploading files").

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `email` | body | email | optional | max 255 chars |
| `phone` | body | string | optional | max 50 chars |
| `address` | body | string | optional | max 500 chars |
| `zila_id` | body | integer | optional | id from zilas |
| `upazila_id` | body | integer | optional | id from upazilas |
| `logo` | body | image | optional | jpg / png / webp · also checked by the server |
| `plan_id` | body | integer | optional | id from plans |
| `plan_expires_at` | body | date | optional | YYYY-MM-DD |

```json
{
    "name": "Pathshala School",
    "email": "info@school.com",
    "phone": "01700000000",
    "address": "Mirpur, Dhaka",
    "zila_id": 1,
    "upazila_id": 1
}
```

#### `GET /v1/admin/upazilas` — Upazila list

Who: Admin, staff with **Admin only**

#### `GET /v1/admin/upazilas-by-zila` — Upazilas of a district

Who: Admin, staff with **Admin only**

Query: `zila_id`.

#### `GET /v1/admin/zilas` — Districts (zila) list

Who: Admin, staff with **Admin only**

### 5.4 Academic setup

#### `GET /v1/admin/academic-sessions` — List academic sessions

Who: Admin, staff with **Sessions & semesters: view**

#### `POST /v1/admin/academic-sessions` — Create an academic session

Who: Admin, staff with **Sessions & semesters: add**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `title` | body | string | required | max 255 chars · must be unique |
| `is_current` | body | boolean | optional |  |

```json
{
    "title": "2027",
    "is_current": false
}
```

#### `GET /v1/admin/academic-sessions/create` — New academic session: form options

Who: Admin, staff with **Sessions & semesters: add**

#### `PUT /v1/admin/academic-sessions/{academic_session}` — Update an academic session

Who: Admin, staff with **Sessions & semesters: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `academic_session` | path | integer | required | id |
| `title` | body | string | required | max 255 chars · must be unique |
| `is_current` | body | boolean | optional |  |

```json
{
    "title": "Title"
}
```

#### `DELETE /v1/admin/academic-sessions/{academic_session}` — Delete an academic session

Who: Admin, staff with **Sessions & semesters: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `academic_session` | path | integer | required | id |

#### `GET /v1/admin/academic-sessions/{academic_session}/edit` — Edit academic session: current values and form options

Who: Admin, staff with **Sessions & semesters: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `academic_session` | path | integer | required | id |

#### `GET /v1/admin/classes` — List class

Who: Admin, staff with **Classes & subjects: view**

#### `POST /v1/admin/classes` — Create a class

Who: Admin, staff with **Classes & subjects: add**

Send `numeric_value` (e.g. 7 for Class Seven): it orders the classes and is needed by the database.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `numeric_value` | body | integer | optional |  |

```json
{
    "name": "Class Seven",
    "numeric_value": 7
}
```

#### `GET /v1/admin/classes/create` — New class: form options

Who: Admin, staff with **Classes & subjects: add**

#### `GET /v1/admin/classes/{class}` — Get one class

Who: Admin, staff with **Classes & subjects: view**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class` | path | integer | required | id |

#### `PUT /v1/admin/classes/{class}` — Update a class

Who: Admin, staff with **Classes & subjects: edit**

`subjects` is the full list of subject ids taught in the class.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `numeric_value` | body | integer | optional |  |
| `subjects` | body | array | optional |  |
| `subjects[]` | body | integer | optional | id from subjects |

```json
{
    "name": "Class Seven",
    "numeric_value": 7,
    "subjects": [
        1,
        2,
        3
    ]
}
```

#### `DELETE /v1/admin/classes/{class}` — Delete a class

Who: Admin, staff with **Classes & subjects: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class` | path | integer | required | id |

#### `GET /v1/admin/classes/{class}/edit` — Edit class: current values and form options

Who: Admin, staff with **Classes & subjects: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class` | path | integer | required | id |

#### `GET /v1/admin/subjects` — List subjects

Who: Admin, staff with **Classes & subjects: view**

#### `POST /v1/admin/subjects` — Create a subject

Who: Admin, staff with **Classes & subjects: add**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade_id` | body | integer | optional | id from grades |
| `grade_system_id` | body | integer | required | id from grade systems |
| `name` | body | string | required | max 255 chars |
| `code` | body | string | optional | max 255 chars |
| `description` | body | string | optional |  |
| `max_marks` | body | integer | optional | min 1 · max 1000 |
| `classes` | body | array | optional |  |
| `classes[]` | body | integer | optional | id from classes |

```json
{
    "name": "Mathematics",
    "code": "MAT",
    "grade_system_id": 1,
    "max_marks": 100,
    "classes": [
        1,
        2
    ]
}
```

#### `GET /v1/admin/subjects/create` — New subject: form options

Who: Admin, staff with **Classes & subjects: add**

#### `GET /v1/admin/subjects/{subject}` — Get one subject

Who: Admin, staff with **Classes & subjects: view**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `subject` | path | integer | required | id |

#### `PUT /v1/admin/subjects/{subject}` — Update a subject

Who: Admin, staff with **Classes & subjects: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `subject` | path | integer | required | id |
| `grade_id` | body | integer | optional | id from grades |
| `grade_system_id` | body | integer | required | id from grade systems |
| `name` | body | string | required | max 255 chars |
| `code` | body | string | optional | max 255 chars |
| `description` | body | string | optional |  |
| `max_marks` | body | integer | optional | min 1 · max 1000 |
| `classes` | body | array | optional |  |
| `classes[]` | body | integer | optional | id from classes |

```json
{
    "grade_system_id": 1,
    "name": "Name"
}
```

#### `DELETE /v1/admin/subjects/{subject}` — Delete a subject

Who: Admin, staff with **Classes & subjects: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `subject` | path | integer | required | id |

#### `GET /v1/admin/subjects/{subject}/edit` — Edit subject: current values and form options

Who: Admin, staff with **Classes & subjects: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `subject` | path | integer | required | id |

### 5.5 Students

#### `GET /v1/admin/admissions` — List admissions

Who: Admin, staff with **Students & admissions: view**

#### `POST /v1/admin/admissions` — Create an admission

Who: Admin, staff with **Students & admissions: add** · Send as `multipart/form-data`

`student_mode`: `existing` + `student_id`, or `new` + the student fields (as in *Admit a student*). `fee_items` are the admission fees charged.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student_mode` | body | string | required | one of: existing, new |
| `student_id` | body | integer | if student_mode = existing | id from students |
| `fee_items` | body | array | required | min 1 |
| `fee_items[].fee_type_id` | body | integer | required | id from fee types |
| `fee_items[].amount` | body | number | required | min 0 |
| `admission_date` | body | date | required | YYYY-MM-DD |
| `notes` | body | string | optional |  |
| `name` | body | string | if student_mode = new | max 255 chars |
| `class_id` | body | integer | if student_mode = new | id from classes |
| `academic_session_id` | body | integer | if student_mode = new | id from academic sessions |
| `roll_no` | body | number | if student_mode = new | min 1 · also checked by the server |
| `parent_mode` | body | string | if student_mode = new | one of: existing, new |
| `parent_id` | body | integer | if parent_mode = existing | id from parents |
| `father_name` | body | string | if parent_mode = new | max 255 chars |
| `mother_name` | body | string | optional | max 255 chars |
| `father_job` | body | string | optional | max 255 chars |
| `mother_job` | body | string | optional | max 255 chars |
| `parent_phone` | body | string | optional | max 20 chars |
| `address` | body | string | optional |  |
| `avatar` | body | image | optional | jpg / png / webp · also checked by the server |

```json
{
    "student_mode": "existing",
    "student_id": 25,
    "admission_date": "2026-01-05",
    "fee_items": [
        {
            "fee_type_id": 1,
            "amount": 2000
        }
    ],
    "notes": "Paid in cash"
}
```

#### `GET /v1/admin/admissions/create` — New admission: form options

Who: Admin, staff with **Students & admissions: add**

#### `GET /v1/admin/admissions/{admission}` — Get one admission

Who: Admin, staff with **Students & admissions: view**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `admission` | path | integer | required | id |

#### `PUT /v1/admin/admissions/{admission}` — Update an admission

Who: Admin, staff with **Students & admissions: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `admission` | path | integer | required | id |
| `student_id` | body | integer | required | id from students |
| `fee_items` | body | array | required | min 1 |
| `fee_items[].fee_type_id` | body | integer | required | id from fee types |
| `fee_items[].amount` | body | number | required | min 0 |
| `admission_date` | body | date | required | YYYY-MM-DD |
| `notes` | body | string | optional |  |

```json
{
    "student_id": 1,
    "fee_items": [],
    "admission_date": "2026-12-20"
}
```

#### `DELETE /v1/admin/admissions/{admission}` — Delete an admission

Who: Admin, staff with **Students & admissions: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `admission` | path | integer | required | id |

#### `GET /v1/admin/admissions/{admission}/edit` — Edit admission: current values and form options

Who: Admin, staff with **Students & admissions: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `admission` | path | integer | required | id |

#### `GET /v1/admin/admissions/{admission}/print` — Admission receipt (printable)

Who: Admin, staff with **Students & admissions: view** · Answer: a printable HTML page

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `admission` | path | integer | required | id |

#### `GET /v1/admin/classes/{class}/promote` — Promotion: students of a class and options

Who: Admin, staff with **Student promotion: view** · Plan feature: **Student promotion**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class` | path | integer | required | id |

#### `POST /v1/admin/classes/{class}/promote` — Promote students to the next class

Who: Admin, staff with **Student promotion: edit** · Plan feature: **Student promotion**

Moves the class's students to `target_class_id` in session `new_session` (created if new), ranked by the result of `exam_id`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class` | path | integer | required | id |
| `target_class_id` | body | integer | required | id from classes · not 1 |
| `new_session` | body | string | required | max 255 chars |
| `source_session` | body | string | optional | max 255 chars |
| `exam_id` | body | integer | required | id from exams |

```json
{
    "target_class_id": 2,
    "new_session": "2027",
    "source_session": "2026",
    "exam_id": 6
}
```

#### `GET /v1/admin/student-progress` — Student progress and toppers

Who: Admin, staff with **Student progress: view** · Plan feature: **Student progress**

Query (all optional): `period` (`day` | `week` | `month`), `date` (any day in the period, default today), `class_id`, `page`. `toppers` are the first three places, ties included; `students` lists everyone, `score` is `null` when not rated and `rank` is `null` with too few rated days. Ratings are given in the teacher app.

#### `GET /v1/admin/student-progress/{student}` — Progress of one student

Who: Admin, staff with **Student progress: view** · Plan feature: **Student progress**

Query (optional): `period` (default `month`), `date`. Average per criterion, score per day and the teachers' notes.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |

#### `GET /v1/admin/students` — List students

Who: Admin, staff with **Students & admissions: view**

Query (all optional): `search`, `class_id`, `status` (`current` | `left`), `page`. Each row has `joined_on` (Y-m-d) and `joined_from`: the earliest admission date (`admission`), or the day the student was added when there is no admission record (`added`). Monthly fees are owed from that month.

#### `POST /v1/admin/students` — Admit a student (with parent)

Who: Admin, staff with **Students & admissions: add** · Send as `multipart/form-data`

`parent_mode`: `existing` + `parent_id` (find it with *Search parents*), or `new` + the parent fields (father_name, parent_phone…). When `parent_phone` already belongs to a parent of the school, the student is added to that parent: no new login is made, `credentials` is empty and `message` names the parent. The answer carries `credentials`: the new student/parent login details. **Show them to the admin once**; they are not shown again. Photo: multipart `avatar`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `class_id` | body | integer | required | id from classes |
| `roll_no` | body | number | required | min 1 · also checked by the server |
| `academic_session_id` | body | integer | required | id from academic sessions |
| `avatar` | body | image | optional | jpg / png / webp · also checked by the server |
| `gender` | body | string | optional | one of: male, female, other |
| `date_of_birth` | body | date | optional | YYYY-MM-DD · before today |
| `parent_mode` | body | string | required | one of: existing, new |
| `parent_id` | body | integer | optional | id from parents |
| `father_name` | body | string | optional | max 255 chars |
| `mother_name` | body | string | optional | max 255 chars |
| `father_job` | body | string | optional | max 255 chars |
| `mother_job` | body | string | optional | max 255 chars |
| `parent_phone` | body | string | optional | max 20 chars |
| `address` | body | string | optional |  |

```json
{
    "name": "Ayesha Rahman",
    "class_id": 1,
    "roll_no": 12,
    "academic_session_id": 1,
    "gender": "female",
    "date_of_birth": "2013-05-10",
    "parent_mode": "new",
    "father_name": "Karim Rahman",
    "mother_name": "Salma Begum",
    "parent_phone": "01711000000",
    "address": "Mirpur, Dhaka"
}
```

#### `GET /v1/admin/students/create` — New student: form options

Who: Admin, staff with **Students & admissions: add**

#### `GET /v1/admin/students/{student}` — Get one student

Who: Admin, staff with **Students & admissions: view**

`student.admission_date` is the earliest admission record (d M Y), or `null` when the student has none. `student.joined_on` (Y-m-d) is always set: the admission date, or the day the student was added (`joined_from` = `admission` | `added`). Monthly fees are owed from that month.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |

#### `PUT /v1/admin/students/{student}` — Update a student

Who: Admin, staff with **Students & admissions: edit** · Send as `multipart/form-data`

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `class_id` | body | integer | required | id from classes |
| `roll_no` | body | number | required | min 1 · also checked by the server |
| `academic_session_id` | body | integer | required | id from academic sessions |
| `avatar` | body | image | optional | jpg / png / webp · also checked by the server |
| `gender` | body | string | optional | one of: male, female, other |
| `date_of_birth` | body | date | optional | YYYY-MM-DD · before today |

```json
{
    "name": "Ayesha Rahman",
    "class_id": 1,
    "roll_no": 12,
    "academic_session_id": 1,
    "gender": "female"
}
```

#### `DELETE /v1/admin/students/{student}` — Delete a student

Who: Admin, staff with **Students & admissions: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |

#### `GET /v1/admin/students/{student}/edit` — Edit student: current values and form options

Who: Admin, staff with **Students & admissions: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |

#### `GET /v1/admin/students/import` — Bulk import: current state

Who: Admin, staff with **Students & admissions: add**

Bulk import is 2 steps, like the website. **1.** `POST students/import/preview` with the CSV (or `students/import/grid` with rows typed in the app). **2.** This call now returns `preview.rows` with each row checked; `POST students/import` with the row numbers to import. The preview is kept on the server **for the same token** (2 hours).

#### `POST /v1/admin/students/import` — Bulk import step 2: import the checked rows

Who: Admin, staff with **Students & admissions: add**

```json
{
    "rows": [
        0,
        1,
        2
    ]
}
```

#### `DELETE /v1/admin/students/import` — Bulk import: discard the preview

Who: Admin, staff with **Students & admissions: add**

#### `POST /v1/admin/students/import/grid` — Bulk import step 1 (alternative): rows typed in the app

Who: Admin, staff with **Students & admissions: add**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `academic_session_id` | body | integer | required | id from academic sessions |
| `class_id` | body | integer | required | id from classes |
| `rows` | body | array | required | min 1 · max 200 items |
| `rows[]` | body | array | optional |  |

```json
{
    "academic_session_id": 1,
    "class_id": 1,
    "rows": [
        {
            "name": "Rakib Hossain",
            "roll_no": 31,
            "gender": "male",
            "father_name": "Abdul Hossain",
            "parent_phone": "01711000001"
        }
    ]
}
```

#### `POST /v1/admin/students/import/preview` — Bulk import step 1: upload CSV

Who: Admin, staff with **Students & admissions: add** · Answer: a printable HTML page · Send as `multipart/form-data`

multipart/form-data with `file` (CSV), `academic_session_id`, optional `class_id`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `file` | body | file | required | max 2048 KB |
| `academic_session_id` | body | integer | required | id from academic sessions |
| `class_id` | body | integer | optional | id from classes |

```json
{
    "academic_session_id": 1
}
```

#### `GET /v1/admin/students/import/template` — Bulk import: CSV template

Who: Admin, staff with **Students & admissions: add** · Answer: a file download

Returns a CSV file.

#### `GET /v1/admin/students/search-parents` — Search parents

Who: Admin, staff with **Students & admissions: view**

Query: `search` (name or phone). Use the id as `parent_id` when admitting a sibling.

#### `GET /v1/admin/transfer-certificates` — List transfer certificates

Who: Admin, staff with **Transfer certificate: view** · Plan feature: **Transfer certificate**

#### `POST /v1/admin/transfer-certificates` — Issue a transfer certificate

Who: Admin, staff with **Transfer certificate: add** · Plan feature: **Transfer certificate**

The student is marked as left on `leaving_date`. If the student still owes fees the call is refused unless `accept_dues` is true.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student_id` | body | integer | required |  |
| `accept_dues` | body | boolean | optional |  |

```json
{
    "student_id": 25,
    "accept_dues": false,
    "student_name": "Ayesha Rahman",
    "father_name": "Karim Rahman",
    "class_name": "Class Seven",
    "roll_no": "12",
    "conduct": "Good",
    "reason": "Family moved",
    "leaving_date": "2026-12-20",
    "issue_date": "2026-12-20"
}
```

#### `GET /v1/admin/transfer-certificates/create` — New transfer certificate: form options

Who: Admin, staff with **Transfer certificate: add** · Plan feature: **Transfer certificate**

Query `student_id` to get the certificate pre-filled from the student's record.

#### `GET /v1/admin/transfer-certificates/{certificate}` — Transfer certificate (print data)

Who: Admin, staff with **Transfer certificate: view** · Plan feature: **Transfer certificate**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `certificate` | path | integer | required | id |

#### `PUT /v1/admin/transfer-certificates/{certificate}` — Update a transfer certificate

Who: Admin, staff with **Transfer certificate: edit** · Plan feature: **Transfer certificate**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `certificate` | path | integer | required | id |
| `student_name` | body | string | required | max 255 chars |
| `father_name` | body | string | optional | max 255 chars |
| `mother_name` | body | string | optional | max 255 chars |
| `address` | body | string | optional | max 500 chars |
| `date_of_birth` | body | date | optional | YYYY-MM-DD · before today |
| `admission_date` | body | date | optional | YYYY-MM-DD |
| `class_name` | body | string | required | max 255 chars |
| `roll_no` | body | string | optional | max 255 chars |
| `session_title` | body | string | optional | max 255 chars |
| `last_exam` | body | string | optional | max 255 chars |
| `conduct` | body | string | required | max 100 chars |
| `reason` | body | string | required | max 500 chars |
| `remarks` | body | string | optional | max 500 chars |
| `leaving_date` | body | date | required | YYYY-MM-DD |
| `issue_date` | body | date | required | YYYY-MM-DD |

```json
{
    "student_name": "Student name",
    "class_name": "Class name",
    "conduct": "Conduct",
    "reason": "Reason",
    "leaving_date": "2026-12-20",
    "issue_date": "2026-12-20"
}
```

#### `GET /v1/admin/transfer-certificates/{certificate}/edit` — Edit transfer certificate: current values and form options

Who: Admin, staff with **Transfer certificate: edit** · Plan feature: **Transfer certificate**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `certificate` | path | integer | required | id |

#### `POST /v1/admin/transfer-certificates/{certificate}/cancel` — Cancel a transfer certificate

Who: Admin, staff with **Transfer certificate: edit** · Plan feature: **Transfer certificate**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `certificate` | path | integer | required | id |
| `reason` | body | string | required | max 500 chars |

```json
{
    "reason": "Issued by mistake"
}
```

#### `GET /v1/admin/transfer-certificates/settings` — Transfer certificates settings

Who: Admin, staff with **Transfer certificate: view** · Plan feature: **Transfer certificate**

#### `PUT /v1/admin/transfer-certificates/settings` — Update a setting

Who: Admin, staff with **Transfer certificate: edit** · Plan feature: **Transfer certificate**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `language` | body | string | required | one of: bn, en |
| `texts` | body | array | optional |  |
| `texts.school_name` | body | string | optional | max 150 chars |
| `texts.school_address` | body | string | optional | max 200 chars |
| `texts.title` | body | string | optional | max 60 chars |
| `texts.intro` | body | string | optional | max 500 chars |
| `texts.closing` | body | string | optional | max 300 chars |
| `texts.sign_1` | body | string | optional | max 60 chars |
| `texts.sign_2` | body | string | optional | max 60 chars |
| `texts.sign_3` | body | string | optional | max 60 chars |

```json
{
    "language": "bn"
}
```

### 5.6 Teachers & staff

#### `GET /v1/admin/employees` — List staff members

Who: Admin, staff with **Employees: view** · Plan feature: **Employees**

#### `POST /v1/admin/employees` — Add a staff member

Who: Admin, staff with **Employees: add** · Plan feature: **Employees** · Send as `multipart/form-data`

Office and support staff (not teachers). Staff salaries are paid with an expense of type `Staff Salary` and `employee_id`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `employee_code` | body | string | optional | max 20 chars · must be unique |
| `name` | body | string | required | max 255 chars |
| `designation` | body | string | required | max 100 chars |
| `phone` | body | string | optional | max 20 chars |
| `email` | body | email | optional | max 255 chars |
| `gender` | body | string | optional | one of: male, female, other |
| `date_of_birth` | body | date | optional | YYYY-MM-DD · before today |
| `nid` | body | string | optional | max 30 chars |
| `address` | body | string | optional | max 1000 chars |
| `joining_date` | body | date | optional | YYYY-MM-DD |
| `salary` | body | number | optional | min 0 · max 99999999 |
| `left_on` | body | date | optional | YYYY-MM-DD · on or after joining_date |
| `notes` | body | string | optional | max 2000 chars |
| `photo` | body | image | optional | jpg / png / webp · also checked by the server |

```json
{
    "name": "Abdul Malek",
    "designation": "Office Assistant",
    "phone": "01711000000",
    "gender": "male",
    "joining_date": "2024-01-01",
    "salary": 12000
}
```

#### `GET /v1/admin/employees/create` — New staff member: form options

Who: Admin, staff with **Employees: add** · Plan feature: **Employees**

#### `GET /v1/admin/employees/{employee}` — Get one staff member

Who: Admin, staff with **Employees: view** · Plan feature: **Employees**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `employee` | path | integer | required | id |

#### `PUT /v1/admin/employees/{employee}` — Update a staff member

Who: Admin, staff with **Employees: edit** · Plan feature: **Employees** · Send as `multipart/form-data`

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `employee` | path | integer | required | id |
| `employee_code` | body | string | optional | max 20 chars · must be unique |
| `name` | body | string | required | max 255 chars |
| `designation` | body | string | required | max 100 chars |
| `phone` | body | string | optional | max 20 chars |
| `email` | body | email | optional | max 255 chars |
| `gender` | body | string | optional | one of: male, female, other |
| `date_of_birth` | body | date | optional | YYYY-MM-DD · before today |
| `nid` | body | string | optional | max 30 chars |
| `address` | body | string | optional | max 1000 chars |
| `joining_date` | body | date | optional | YYYY-MM-DD |
| `salary` | body | number | optional | min 0 · max 99999999 |
| `left_on` | body | date | optional | YYYY-MM-DD · on or after joining_date |
| `notes` | body | string | optional | max 2000 chars |
| `photo` | body | image | optional | jpg / png / webp · also checked by the server |

```json
{
    "name": "Name",
    "designation": "Designation"
}
```

#### `DELETE /v1/admin/employees/{employee}` — Delete a staff member

Who: Admin, staff with **Employees: delete** · Plan feature: **Employees**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `employee` | path | integer | required | id |

#### `GET /v1/admin/employees/{employee}/edit` — Edit staff member: current values and form options

Who: Admin, staff with **Employees: edit** · Plan feature: **Employees**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `employee` | path | integer | required | id |

#### `GET /v1/admin/teachers` — List teachers

Who: Admin, staff with **Teachers: view**

#### `POST /v1/admin/teachers` — Create a teacher

Who: Admin, staff with **Teachers: add** · Send as `multipart/form-data`

Creates the teacher's login for the teacher app. The answer carries `credentials` (show once). Photo: multipart `avatar`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `email` | body | email | required | max 255 chars · must be unique |
| `password` | body | string | required | min 6 |
| `avatar` | body | image | optional | jpg / png / webp · also checked by the server |
| `department` | body | string | optional | max 255 chars |
| `specialization` | body | string | optional | max 255 chars |
| `hire_date` | body | date | optional | YYYY-MM-DD |
| `bio` | body | string | optional |  |

```json
{
    "name": "Nasrin Akter",
    "email": "nasrin@school.com",
    "password": "123456",
    "department": "Science",
    "specialization": "Physics",
    "hire_date": "2024-01-01"
}
```

#### `GET /v1/admin/teachers/create` — New teacher: form options

Who: Admin, staff with **Teachers: add**

#### `GET /v1/admin/teachers/{teacher}` — Get one teacher

Who: Admin, staff with **Teachers: view**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `teacher` | path | integer | required | id |

#### `PUT /v1/admin/teachers/{teacher}` — Update a teacher

Who: Admin, staff with **Teachers: edit** · Send as `multipart/form-data`

Leave `password` out to keep it. A new password must be digits only (website rule).

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `teacher` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `email` | body | email | required | max 255 chars · must be unique |
| `password` | body | string | optional | min 6 · digits only |
| `avatar` | body | image | optional | jpg / png / webp · also checked by the server |
| `department` | body | string | optional | max 255 chars |
| `specialization` | body | string | optional | max 255 chars |
| `hire_date` | body | date | optional | YYYY-MM-DD |
| `bio` | body | string | optional |  |

```json
{
    "name": "Nasrin Akter",
    "email": "nasrin@school.com",
    "department": "Science"
}
```

#### `DELETE /v1/admin/teachers/{teacher}` — Delete a teacher

Who: Admin, staff with **Teachers: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `teacher` | path | integer | required | id |

#### `GET /v1/admin/teachers/{teacher}/edit` — Edit teacher: current values and form options

Who: Admin, staff with **Teachers: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `teacher` | path | integer | required | id |

### 5.7 Staff access

#### `GET /v1/admin/staff-accounts` — List staff with access

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

Employees and teachers who can sign in to the website and this app, with their role.

#### `POST /v1/admin/staff-accounts` — Give an employee or a teacher staff access

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

`kind` is `employee` or `teacher`; `person_id` is the employee id or the teacher's user id. An employee gets a new login: `email` is required, `password` is optional (made up when empty) and comes back once in `credentials`. A teacher keeps their teacher-app login.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `kind` | body | string | required | one of: employee, teacher |
| `person_id` | body | integer | required |  |
| `staff_role_id` | body | integer | required | id from staff roles |
| `email` | body | email | if kind = employee | max 255 chars · must be unique |
| `password` | body | string | optional | min 8 · max 100 chars |

```json
{
    "kind": "employee",
    "person_id": 3,
    "staff_role_id": 1,
    "email": "office@school.com",
    "password": "secret123"
}
```

#### `GET /v1/admin/staff-accounts/create` — Give-access form data

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

`roles`, working `employees` without a login and `teachers` without staff access (their `id` is the teacher's user id).

#### `PUT /v1/admin/staff-accounts/{staff_account}` — Change a staff member's role or login

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

For employee logins also `email` and an optional new `password` (which signs them out everywhere).

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `staff_account` | path | integer | required | id |

```json
{
    "staff_role_id": 2,
    "email": "office@school.com",
    "password": ""
}
```

#### `DELETE /v1/admin/staff-accounts/{staff_account}` — Remove staff access

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

Signs the person out of the website and this app at once. Their records stay.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `staff_account` | path | integer | required | id |

#### `GET /v1/admin/staff-accounts/{staff_account}/edit` — A staff member's access, for editing

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

The id is the staff member's user id.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `staff_account` | path | integer | required | id |

#### `GET /v1/admin/staff-roles` — List staff roles

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

The school's own roles (Principal, Office assistant…), each with the modules it opens. Admin only.

#### `POST /v1/admin/staff-roles` — Create a staff role

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

`permissions` maps a module key to the actions allowed: `view`, `create`, `edit`, `delete` (any action implies `view`). Modules outside the plan are dropped. `see_finance` shows money figures (salaries, income) outside the finance modules; it is always on when `fees` or `expenses` are allowed.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 100 chars · must be unique |
| `description` | body | string | optional | max 500 chars |
| `permissions` | body | array | optional |  |
| `permissions[]` | body | array | optional |  |
| `permissions[][]` | body | string | optional | one of: view, create, edit, delete |
| `see_finance` | body | boolean | optional |  |

```json
{
    "name": "Office assistant",
    "description": "Admissions and student records",
    "see_finance": false,
    "permissions": {
        "students": [
            "view",
            "create",
            "edit"
        ],
        "parents": [
            "view",
            "create"
        ],
        "sms": [
            "view",
            "create"
        ]
    }
}
```

#### `GET /v1/admin/staff-roles/create` — Staff role form data

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

`modules` the school may hand out (core ones plus its plan's features), the four `actions`, and ready-made `presets` to start from.

#### `PUT /v1/admin/staff-roles/{staff_role}` — Change a staff role

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

Staff with this role get the change on their next call.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `staff_role` | path | integer | required | id |

```json
{
    "name": "Office assistant",
    "see_finance": false,
    "permissions": {
        "students": [
            "view",
            "create",
            "edit",
            "delete"
        ]
    }
}
```

#### `DELETE /v1/admin/staff-roles/{staff_role}` — Delete a staff role

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

Refused (422) while staff have the role.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `staff_role` | path | integer | required | id |

#### `GET /v1/admin/staff-roles/{staff_role}/edit` — A staff role, for editing

Who: Admin, staff with **Admin only** · Plan feature: **Staff access control**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `staff_role` | path | integer | required | id |

### 5.8 Parents

#### `GET /v1/admin/parents` — List parents

Who: Admin, staff with **Parent management: view** · Plan feature: **Parent management**

#### `POST /v1/admin/parents` — Create a parent

Who: Admin, staff with **Parent management: add** · Plan feature: **Parent management**

Creates the parent's login for the parent app.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `father_name` | body | string | optional | max 255 chars |
| `mother_name` | body | string | optional | max 255 chars |
| `father_job` | body | string | optional | max 255 chars |
| `mother_job` | body | string | optional | max 255 chars |
| `parent_phone` | body | string | required | max 20 chars |
| `address` | body | string | optional |  |
| `email` | body | email | optional | max 255 chars · must be unique |
| `password` | body | string | required | min 6 |

```json
{
    "father_name": "Karim Rahman",
    "mother_name": "Salma Begum",
    "parent_phone": "01711000000",
    "address": "Mirpur, Dhaka",
    "password": "secret12"
}
```

#### `GET /v1/admin/parents/create` — New parent: form options

Who: Admin, staff with **Parent management: add** · Plan feature: **Parent management**

#### `GET /v1/admin/parents/{parent}` — Get one parent

Who: Admin, staff with **Parent management: view** · Plan feature: **Parent management**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `parent` | path | integer | required | id |

#### `PUT /v1/admin/parents/{parent}` — Update a parent

Who: Admin, staff with **Parent management: edit** · Plan feature: **Parent management**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `parent` | path | integer | required | id |
| `father_name` | body | string | optional | max 255 chars |
| `mother_name` | body | string | optional | max 255 chars |
| `father_job` | body | string | optional | max 255 chars |
| `mother_job` | body | string | optional | max 255 chars |
| `parent_phone` | body | string | required | max 20 chars |
| `address` | body | string | optional |  |
| `password` | body | string | optional | min 6 |

```json
{
    "parent_phone": "Parent phone"
}
```

#### `DELETE /v1/admin/parents/{parent}` — Delete a parent

Who: Admin, staff with **Parent management: delete** · Plan feature: **Parent management**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `parent` | path | integer | required | id |

#### `GET /v1/admin/parents/{parent}/edit` — Edit parent: current values and form options

Who: Admin, staff with **Parent management: edit** · Plan feature: **Parent management**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `parent` | path | integer | required | id |

### 5.9 Attendance

#### `GET /v1/admin/leaves` — Leave applications

Who: Admin, staff with **Leave management: view** · Plan feature: **Leave management**

Applications from the teacher and parent apps, and ones entered here. Query (optional): `status`, `who`.

#### `POST /v1/admin/leaves` — Enter a leave for a teacher or student

Who: Admin, staff with **Leave management: add** · Plan feature: **Leave management**

`who`: `teacher` + `teacher_id`, or `student` + `student_id`. `approve: true` approves it at once.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `who` | body | string | required | one of: teacher, student |
| `teacher_id` | body | integer | if who = teacher |  |
| `student_id` | body | integer | if who = student |  |
| `leave_type_id` | body | integer | optional |  |
| `start_date` | body | date | required | YYYY-MM-DD |
| `end_date` | body | date | required | YYYY-MM-DD · on or after start_date |
| `reason` | body | string | required | max 1000 chars |
| `approve` | body | boolean | optional |  |

```json
{
    "who": "teacher",
    "teacher_id": 1,
    "leave_type_id": 1,
    "start_date": "2026-12-21",
    "end_date": "2026-12-22",
    "reason": "Fever",
    "approve": false
}
```

#### `GET /v1/admin/leaves/create` — New leave: form options

Who: Admin, staff with **Leave management: add** · Plan feature: **Leave management**

#### `POST /v1/admin/leaves/{leave}/decide` — Approve, reject or cancel a leave

Who: Admin, staff with **Leave management: edit** · Plan feature: **Leave management**

Approved leave fills in attendance as `leave`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `leave` | path | integer | required | id |
| `action` | body | string | required | one of: approve, reject, cancel |
| `note` | body | string | optional | max 500 chars |

```json
{
    "action": "approve",
    "note": "Get well soon"
}
```

#### `GET /v1/admin/leaves/balances` — Leave balances

Who: Admin, staff with **Leave management: view** · Plan feature: **Leave management**

#### `GET /v1/admin/leaves/types` — Leave types

Who: Admin, staff with **Leave management: view** · Plan feature: **Leave management**

#### `POST /v1/admin/leaves/types` — Add a leave type

Who: Admin, staff with **Leave management: add** · Plan feature: **Leave management**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 100 chars · must be unique |
| `applies_to` | body | string | required | one of: teacher, student, both |
| `days_per_year` | body | integer | optional | min 1 · max 366 |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Sick Leave",
    "applies_to": "both",
    "days_per_year": 10,
    "is_active": true
}
```

#### `PUT /v1/admin/leaves/types/{type}` — Update a leave type

Who: Admin, staff with **Leave management: edit** · Plan feature: **Leave management**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `type` | path | integer | required | id |
| `name` | body | string | required | max 100 chars · must be unique |
| `applies_to` | body | string | required | one of: teacher, student, both |
| `days_per_year` | body | integer | optional | min 1 · max 366 |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Sick Leave",
    "applies_to": "both",
    "days_per_year": 12,
    "is_active": true
}
```

#### `DELETE /v1/admin/leaves/types/{type}` — Delete a leave type

Who: Admin, staff with **Leave management: delete** · Plan feature: **Leave management**

A type already used is refused (422): turn it off with `is_active: false` instead.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `type` | path | integer | required | id |

#### `GET /v1/admin/smart-attendance/cards` — QR ID cards of a class

Who: Admin, staff with **Smart attendance: view** · Plan feature: **Smart attendance**

Query: `class_id`.

#### `GET /v1/admin/smart-attendance/cards/print` — Print QR ID cards (printable)

Who: Admin, staff with **Smart attendance: view** · Plan feature: **Smart attendance** · Answer: a printable HTML page

Query: `class_id`.

#### `POST /v1/admin/smart-attendance/cards/{student}/reset-qr` — Reset a student's QR code

Who: Admin, staff with **Smart attendance: edit** · Plan feature: **Smart attendance**

The old card stops working (lost card).

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |

#### `GET /v1/admin/smart-attendance/design` — ID card design

Who: Admin, staff with **Smart attendance: view** · Plan feature: **Smart attendance**

#### `POST /v1/admin/smart-attendance/design` — Save ID card design

Who: Admin, staff with **Smart attendance: edit** · Plan feature: **Smart attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `style` | body | string | required | one of: classic, modern, minimal, badge, gradient, elegant, wave, photo, diagonal, frame |
| `orientation` | body | string | required | one of: landscape, vertical |
| `primary_color` | body | string | required | hex colour like #1E40AF |

```json
{
    "style": "modern",
    "orientation": "vertical",
    "primary_color": "#1E40AF"
}
```

#### `POST /v1/admin/smart-attendance/scan` — Scan a QR card (mark present)

Who: Admin, staff with **Smart attendance: add** · Plan feature: **Smart attendance**

Send the scanned text as `qr`. **201** = marked present now, **200** = already marked today (see `result`), **404** = not a card of this school.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `qr` | body | string | required | max 500 chars |

```json
{
    "qr": "text-read-from-the-qr-code"
}
```

#### `GET /v1/admin/student-attendance` — List student attendance records

Who: Admin, staff with **Student attendance: view** · Plan feature: **Student attendance**

#### `POST /v1/admin/student-attendance` — Save a class's attendance for a day

Who: Admin, staff with **Student attendance: add** · Plan feature: **Student attendance**

Saves the whole sheet. Status: `present`, `absent`, `late`, `leave` or `none` (clears it). Future dates are refused.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `section_id` | body | integer | optional | id from sections |
| `date` | body | date | required | YYYY-MM-DD · not after today |
| `attendances` | body | array | required | min 1 |
| `attendances[].student_id` | body | integer | required | id from students |
| `attendances[].status` | body | string | required | one of: present, absent, late, leave, none |
| `attendances[].remarks` | body | string | optional | max 500 chars |

```json
{
    "class_id": 1,
    "date": "2026-12-20",
    "attendances": [
        {
            "student_id": 1,
            "status": "present"
        },
        {
            "student_id": 2,
            "status": "absent",
            "remarks": "Sick"
        }
    ]
}
```

#### `GET /v1/admin/student-attendance/create` — Attendance sheet of a class for a day

Who: Admin, staff with **Student attendance: add** · Plan feature: **Student attendance**

Query: `class_id`, `date` (YYYY-MM-DD). Returns the students with any status already saved.

#### `PUT /v1/admin/student-attendance/{attendance}` — Update a student attendance record

Who: Admin, staff with **Student attendance: edit** · Plan feature: **Student attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `attendance` | path | integer | required | id |
| `status` | body | string | required | one of: present, absent, late, leave |
| `remarks` | body | string | optional | max 500 chars |

```json
{
    "status": "late",
    "remarks": "Bus late"
}
```

#### `DELETE /v1/admin/student-attendance/{attendance}` — Delete a student attendance record

Who: Admin, staff with **Student attendance: delete** · Plan feature: **Student attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `attendance` | path | integer | required | id |

#### `GET /v1/admin/student-attendance/{attendance}/edit` — Edit student attendance record: current values and form options

Who: Admin, staff with **Student attendance: edit** · Plan feature: **Student attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `attendance` | path | integer | required | id |

#### `GET /v1/admin/student-attendance/report/monthly` — Student attendance: monthly report

Who: Admin, staff with **Student attendance: view** · Plan feature: **Student attendance**

Query: `class_id`, `month` (1-12), `year`.

#### `GET /v1/admin/teacher-attendance` — List teacher attendance records

Who: Admin, staff with **Teacher attendance: view** · Plan feature: **Teacher attendance**

#### `POST /v1/admin/teacher-attendance` — Save teachers' attendance for a day

Who: Admin, staff with **Teacher attendance: add** · Plan feature: **Teacher attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `date` | body | date | required | YYYY-MM-DD · not after today |
| `attendances` | body | array | required | min 1 |
| `attendances[].teacher_id` | body | integer | required | id from teachers |
| `attendances[].status` | body | string | optional | one of: present, late, absent, leave |
| `attendances[].check_in_time` | body | time | optional | HH:MM (24h) |
| `attendances[].check_out_time` | body | time | optional | HH:MM (24h) |
| `attendances[].remarks` | body | string | optional | max 500 chars |

```json
{
    "date": "2026-12-20",
    "attendances": [
        {
            "teacher_id": 1,
            "status": "present",
            "check_in_time": "08:00",
            "check_out_time": "14:00"
        }
    ]
}
```

#### `GET /v1/admin/teacher-attendance/create` — New teacher attendance record: form options

Who: Admin, staff with **Teacher attendance: add** · Plan feature: **Teacher attendance**

#### `PUT /v1/admin/teacher-attendance/{attendance}` — Update a teacher attendance record

Who: Admin, staff with **Teacher attendance: edit** · Plan feature: **Teacher attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `attendance` | path | integer | required | id |
| `status` | body | string | optional | one of: present, late, absent, leave |
| `check_in_time` | body | time | if status = present / late | HH:MM (24h) |
| `check_out_time` | body | time | optional | HH:MM (24h) · after check_in_time |
| `remarks` | body | string | optional | max 500 chars |

```json
{
    "status": "late",
    "check_in_time": "08:40",
    "remarks": ""
}
```

#### `DELETE /v1/admin/teacher-attendance/{attendance}` — Delete a teacher attendance record

Who: Admin, staff with **Teacher attendance: delete** · Plan feature: **Teacher attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `attendance` | path | integer | required | id |

#### `GET /v1/admin/teacher-attendance/{attendance}/edit` — Edit teacher attendance record: current values and form options

Who: Admin, staff with **Teacher attendance: edit** · Plan feature: **Teacher attendance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `attendance` | path | integer | required | id |

#### `GET /v1/admin/teacher-attendance/report/monthly` — Teacher attendance: monthly report

Who: Admin, staff with **Teacher attendance: view** · Plan feature: **Teacher attendance**

Query: `month` (1-12), `year`.

### 5.10 Exams & results

#### `GET /v1/admin/academic/exams` — List exam (with semester)s

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading**

#### `POST /v1/admin/academic/exams` — Create an exam (with semester)

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `semester_id` | body | integer | optional | id from semesters |

```json
{
    "name": "Half Yearly Exam",
    "semester_id": 2
}
```

#### `GET /v1/admin/academic/exams/create` — New exam (with semester): form options

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

#### `PUT /v1/admin/academic/exams/{exam}` — Update an exam (with semester)

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `is_active` | body | boolean | optional |  |
| `semester_id` | body | integer | optional | id from semesters |

```json
{
    "name": "Name"
}
```

#### `DELETE /v1/admin/academic/exams/{exam}` — Delete an exam (with semester)

Who: Admin, staff with **Exams & grading: delete** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam` | path | integer | required | id |

#### `GET /v1/admin/academic/exams/{exam}/edit` — Edit exam (with semester): current values and form options

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam` | path | integer | required | id |

#### `GET /v1/admin/academic/semesters` — List semesters

Who: Admin, staff with **Sessions & semesters: view**

The annual result combines the semesters by `weight` (total should be 100).

#### `POST /v1/admin/academic/semesters` — Create a semester

Who: Admin, staff with **Sessions & semesters: add**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 100 chars |
| `weight` | body | number | required | min 0 · max 100 · up to 2 decimals |

```json
{
    "name": "1st Semester",
    "weight": 40
}
```

#### `PUT /v1/admin/academic/semesters/{semester}` — Update a semester

Who: Admin, staff with **Sessions & semesters: edit**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `semester` | path | integer | required | id |
| `name` | body | string | required | max 100 chars |
| `weight` | body | number | required | min 0 · max 100 · up to 2 decimals |
| `sort_order` | body | integer | required | min 0 · max 1000 |

```json
{
    "name": "1st Semester",
    "weight": 40,
    "sort_order": 1
}
```

#### `DELETE /v1/admin/academic/semesters/{semester}` — Delete a semester

Who: Admin, staff with **Sessions & semesters: delete**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `semester` | path | integer | required | id |

#### `GET /v1/admin/admit-cards` — Admit cards: options and settings

Who: Admin, staff with **Admit cards: view** · Plan feature: **Admit cards**

#### `GET /v1/admin/admit-cards/print` — Admit cards (printable)

Who: Admin, staff with **Admit cards: view** · Plan feature: **Admit cards** · Answer: a printable HTML page

Query: `exam_id`, `class_id`; optional `ids[]` (student ids), `schedule=1` to print the exam routine on the card.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam_id` | query | integer | required | id from exams |
| `class_id` | query | integer | required | id from classes |
| `academic_session_id` | query | integer | optional | id from academic sessions |
| `ids` | query | array | optional | max 500 items |
| `ids[]` | query | integer | optional |  |
| `schedule` | query | boolean | optional |  |

#### `PUT /v1/admin/admit-cards/settings` — Save admit card texts

Who: Admin, staff with **Admit cards: edit** · Plan feature: **Admit cards**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `language` | body | string | required | one of: bn, en |
| `texts` | body | array | optional |  |
| `texts.school_name` | body | string | optional | max 150 chars |
| `texts.school_address` | body | string | optional | max 200 chars |
| `texts.title` | body | string | optional | max 60 chars |
| `texts.instructions` | body | string | optional | max 1500 chars |
| `texts.note` | body | string | optional | max 300 chars |
| `texts.sign_1` | body | string | optional | max 60 chars |
| `texts.sign_2` | body | string | optional | max 60 chars |

```json
{
    "language": "bn",
    "texts": {
        "title": "প্রবেশপত্র",
        "instructions": "Bring this card to every exam."
    }
}
```

#### `GET /v1/admin/exams` — List exams

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading**

#### `POST /v1/admin/exams` — Create an exam

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |

```json
{
    "name": "Name"
}
```

#### `GET /v1/admin/exams/create` — New exam: form options

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

#### `PUT /v1/admin/exams/{exam}` — Update an exam

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Name"
}
```

#### `DELETE /v1/admin/exams/{exam}` — Delete an exam

Who: Admin, staff with **Exams & grading: delete** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam` | path | integer | required | id |

#### `GET /v1/admin/exams/{exam}/edit` — Edit exam: current values and form options

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam` | path | integer | required | id |

#### `GET /v1/admin/grade-systems` — List grade systems

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading**

#### `POST /v1/admin/grade-systems` — Create a grade system

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `max_marks` | body | integer | required | min 1 · max 1000 |
| `min_passing_marks` | body | integer | required | min 0 |
| `description` | body | string | optional |  |
| `is_custom` | body | boolean | optional |  |

```json
{
    "name": "Hundred Marks",
    "max_marks": 100,
    "min_passing_marks": 33,
    "is_custom": true
}
```

#### `GET /v1/admin/grade-systems/create` — New grade system: form options

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

#### `GET /v1/admin/grade-systems/{grade_system}` — Get one grade system

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade_system` | path | integer | required | id |

#### `PUT /v1/admin/grade-systems/{grade_system}` — Update a grade system

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade_system` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `max_marks` | body | integer | required | min 1 · max 1000 |
| `min_passing_marks` | body | integer | required | min 0 |
| `description` | body | string | optional |  |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Name",
    "max_marks": 1,
    "min_passing_marks": 1
}
```

#### `DELETE /v1/admin/grade-systems/{grade_system}` — Delete a grade system

Who: Admin, staff with **Exams & grading: delete** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade_system` | path | integer | required | id |

#### `GET /v1/admin/grade-systems/{grade_system}/edit` — Edit grade system: current values and form options

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade_system` | path | integer | required | id |

#### `GET /v1/admin/grades` — List grades

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading**

#### `POST /v1/admin/grades` — Create a grade

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 10 chars |
| `point` | body | number | required | min 0 · max 5 |
| `mark_min` | body | integer | required | min 0 · max 100 |
| `mark_max` | body | integer | required | min 0 · max 100 · ≥ mark_min |

```json
{
    "name": "A+",
    "point": 5,
    "mark_min": 80,
    "mark_max": 100
}
```

#### `GET /v1/admin/grades/create` — New grade: form options

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

#### `PUT /v1/admin/grades/{grade}` — Update a grade

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade` | path | integer | required | id |
| `name` | body | string | required | max 10 chars |
| `point` | body | number | required | min 0 · max 5 |
| `mark_min` | body | integer | required | min 0 · max 100 |
| `mark_max` | body | integer | required | min 0 · max 100 · ≥ mark_min |

```json
{
    "name": "Name",
    "point": 100,
    "mark_min": 1,
    "mark_max": 1
}
```

#### `DELETE /v1/admin/grades/{grade}` — Delete a grade

Who: Admin, staff with **Exams & grading: delete** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade` | path | integer | required | id |

#### `GET /v1/admin/grades/{grade}/edit` — Edit grade: current values and form options

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `grade` | path | integer | required | id |

#### `GET /v1/admin/online-exams` — List online exams

Who: Admin, staff with **Online exam: view** · Plan feature: **Online exam**

#### `POST /v1/admin/online-exams` — Create an online (MCQ) exam

Who: Admin, staff with **Online exam: add** · Plan feature: **Online exam**

Created as a draft; publish it to let students take it in the parent app.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `title` | body | string | required | max 255 chars |
| `instructions` | body | string | optional | max 5000 chars |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | optional | id from subjects |
| `academic_session_id` | body | integer | optional | id from academic sessions |
| `starts_at` | body | date | required | YYYY-MM-DD |
| `ends_at` | body | date | required | YYYY-MM-DD · after starts_at |
| `duration_minutes` | body | integer | required | min 1 · max 600 |
| `pass_marks` | body | number | optional | min 0 |
| `negative_marks` | body | number | optional | min 0 · max 100 |
| `result_visibility` | body | string | required | one of: immediate, after_end |
| `questions` | body | array | optional |  |
| `questions[].id` | body | integer | required | no repeats |
| `questions[].marks` | body | number | optional | min 0 |

```json
{
    "title": "Weekly MCQ",
    "class_id": 1,
    "subject_id": 3,
    "starts_at": "2026-12-21 10:00",
    "ends_at": "2026-12-21 18:00",
    "duration_minutes": 20,
    "pass_marks": 10,
    "negative_marks": 0,
    "result_visibility": "immediate",
    "questions": [
        {
            "id": 10,
            "marks": 1
        },
        {
            "id": 11,
            "marks": 1
        }
    ]
}
```

#### `GET /v1/admin/online-exams/create` — New online exam: form options

Who: Admin, staff with **Online exam: add** · Plan feature: **Online exam**

#### `GET /v1/admin/online-exams/{onlineExam}` — Get one online exam

Who: Admin, staff with **Online exam: view** · Plan feature: **Online exam**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |

#### `PUT /v1/admin/online-exams/{onlineExam}` — Update an online exam

Who: Admin, staff with **Online exam: edit** · Plan feature: **Online exam**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |
| `title` | body | string | required | max 255 chars |
| `instructions` | body | string | optional | max 5000 chars |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | optional | id from subjects |
| `academic_session_id` | body | integer | optional | id from academic sessions |
| `starts_at` | body | date | required | YYYY-MM-DD |
| `ends_at` | body | date | required | YYYY-MM-DD · after starts_at |
| `duration_minutes` | body | integer | required | min 1 · max 600 |
| `pass_marks` | body | number | optional | min 0 |
| `negative_marks` | body | number | optional | min 0 · max 100 |
| `result_visibility` | body | string | required | one of: immediate, after_end |
| `questions` | body | array | optional |  |
| `questions[].id` | body | integer | required | no repeats |
| `questions[].marks` | body | number | optional | min 0 |

```json
{
    "title": "Title",
    "class_id": 1,
    "starts_at": "2026-12-20",
    "ends_at": "2026-12-20",
    "duration_minutes": 1,
    "result_visibility": "immediate"
}
```

#### `DELETE /v1/admin/online-exams/{onlineExam}` — Delete an online exam

Who: Admin, staff with **Online exam: delete** · Plan feature: **Online exam**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |

#### `GET /v1/admin/online-exams/{onlineExam}/edit` — Edit online exam: current values and form options

Who: Admin, staff with **Online exam: edit** · Plan feature: **Online exam**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |

#### `POST /v1/admin/online-exams/{onlineExam}/publish` — Publish / unpublish an online exam

Who: Admin, staff with **Online exam: edit** · Plan feature: **Online exam**

Toggles: call again to unpublish.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |

#### `GET /v1/admin/online-exams/{onlineExam}/attempts/{attempt}` — One student's attempt (answers)

Who: Admin, staff with **Online exam: view** · Plan feature: **Online exam**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |
| `attempt` | path | integer | required | id |

#### `DELETE /v1/admin/online-exams/{onlineExam}/attempts/{attempt}` — Reset a student's attempt

Who: Admin, staff with **Online exam: edit** · Plan feature: **Online exam**

Lets the student take the exam again.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `onlineExam` | path | integer | required | id |
| `attempt` | path | integer | required | id |

#### `GET /v1/admin/online-exams/question-options` — Questions that can go into an online exam

Who: Admin, staff with **Online exam: view** · Plan feature: **Online exam**

Query: `class_id`, optional `subject_id`. Only questions with a correct answer.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | query | integer | required | id from classes |
| `subject_id` | query | integer | optional | id from subjects |

#### `GET /v1/admin/question-papers` — List question papers

Who: Admin, staff with **Question bank: view** · Plan feature: **Question bank**

#### `POST /v1/admin/question-papers` — Create a question paper

Who: Admin, staff with **Question bank: add** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `title` | body | string | required | max 255 chars |
| `questions` | body | array | required | min 1 |
| `questions[]` | body | integer | optional | id from questions |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `exam_id` | body | integer | optional | id from exams |

```json
{
    "title": "Mathematics Model Test",
    "class_id": 1,
    "subject_id": 3,
    "exam_id": 2,
    "questions": [
        10,
        11,
        12
    ]
}
```

#### `GET /v1/admin/question-papers/{id}` — Question paper (printable)

Who: Admin, staff with **Question bank: view** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `id` | path | integer | required | id |

#### `PUT /v1/admin/question-papers/{id}` — Update a question paper

Who: Admin, staff with **Question bank: edit** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `id` | path | integer | required | id |
| `title` | body | string | required | max 255 chars |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `exam_id` | body | integer | optional | id from exams |

```json
{
    "title": "Title",
    "class_id": 1,
    "subject_id": 1
}
```

#### `DELETE /v1/admin/question-papers/{id}` — Delete a question paper

Who: Admin, staff with **Question bank: delete** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `id` | path | integer | required | id |

#### `GET /v1/admin/question-papers/{id}/edit` — Edit question paper: current values and form options

Who: Admin, staff with **Question bank: edit** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `id` | path | integer | required | id |

#### `GET /v1/admin/question-papers/list` — Question papers (short list)

Who: Admin, staff with **Question bank: view** · Plan feature: **Question bank**

#### `GET /v1/admin/questions` — List questions

Who: Admin, staff with **Question bank: view** · Plan feature: **Question bank**

#### `POST /v1/admin/questions` — Add a question to the question bank

Who: Admin, staff with **Question bank: add** · Plan feature: **Question bank**

For `mcq` send `options` and mark the right one with `is_correct: true`. For `true_false` send `correct_answer` ("true"/"false").

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `exam_id` | body | integer | optional | id from exams |
| `question_type` | body | string | required | one of: mcq, true_false, matching, fill_blank, short_answer, math_problem, creative, essay |
| `question_text` | body | string | required |  |
| `marks` | body | number | required | min 0.5 |
| `academic_year` | body | string | optional | max 9 chars |
| `difficulty_level` | body | string | optional | one of: easy, medium, hard |
| `explanation` | body | string | optional |  |
| `teacher_id` | body | integer | optional | id from users |
| `time_limit` | body | integer | optional | min 1 |
| `options` | body | array | optional |  |
| `options[].text` | body | string | if question_type = mcq / matching |  |
| `correct_answer` | body | string | optional |  |

```json
{
    "class_id": 1,
    "subject_id": 3,
    "question_type": "mcq",
    "question_text": "What is 2 + 2?",
    "marks": 1,
    "difficulty_level": "easy",
    "options": [
        {
            "text": "3"
        },
        {
            "text": "4",
            "is_correct": true
        },
        {
            "text": "5"
        }
    ]
}
```

#### `GET /v1/admin/questions/pdf` — Questions (printable)

Who: Admin, staff with **Question bank: view** · Plan feature: **Question bank** · Answer: a printable HTML page

Query: `questions[]` (question ids).

#### `GET /v1/admin/questions/create` — New question: form options

Who: Admin, staff with **Question bank: add** · Plan feature: **Question bank**

#### `PUT /v1/admin/questions/{question}` — Update a question

Who: Admin, staff with **Question bank: edit** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `question` | path | integer | required | id |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `exam_id` | body | integer | optional | id from exams |
| `question_type` | body | string | required | one of: mcq, true_false, matching, fill_blank, short_answer, math_problem, creative, essay |
| `question_text` | body | string | required |  |
| `marks` | body | number | required | min 0.5 |
| `academic_year` | body | string | optional | max 9 chars |
| `difficulty_level` | body | string | optional | one of: easy, medium, hard |
| `explanation` | body | string | optional |  |
| `teacher_id` | body | integer | optional | id from users |
| `time_limit` | body | integer | optional | min 1 |
| `options` | body | array | optional |  |
| `options[].text` | body | string | if question_type = mcq / matching |  |
| `correct_answer` | body | string | optional |  |

```json
{
    "class_id": 1,
    "subject_id": 1,
    "question_type": "mcq",
    "question_text": "Question text",
    "marks": 100
}
```

#### `DELETE /v1/admin/questions/{question}` — Delete a question

Who: Admin, staff with **Question bank: delete** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `question` | path | integer | required | id |

#### `GET /v1/admin/questions/{question}/edit` — Edit question: current values and form options

Who: Admin, staff with **Question bank: edit** · Plan feature: **Question bank**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `question` | path | integer | required | id |

#### `GET /v1/admin/questions/exam-details` — Questions of an exam

Who: Admin, staff with **Question bank: view** · Plan feature: **Question bank**

Query: `exam_id`.

#### `GET /v1/admin/results` — Results (ranked by total marks)

Who: Admin, staff with **Results: view** · Plan feature: **Results**

Query (optional): `class_id`, `exam_id`, `year`.

#### `POST /v1/admin/results` — Save marks of one subject for a class

Who: Admin, staff with **Results: add** · Plan feature: **Results**

`marks` is an object **student_id → mark**. A null mark is skipped. Grade and GPA are worked out on the server.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `exam_id` | body | integer | required | id from exams |
| `marks` | body | array | required |  |

```json
{
    "class_id": 1,
    "subject_id": 3,
    "exam_id": 2,
    "marks": {
        "11": 78,
        "12": 91.5,
        "13": null
    }
}
```

#### `GET /v1/admin/results/create` — Marks entry sheet

Who: Admin, staff with **Results: add** · Plan feature: **Results**

Query: `class_id`, `exam_id`. Returns the class's students and subjects with marks already entered.

#### `PUT /v1/admin/results/{result}` — Change one mark

Who: Admin, staff with **Results: edit** · Plan feature: **Results**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `result` | path | integer | required | id |
| `marks` | body | number | required | up to 2 decimals · min 0 · max 100 |

```json
{
    "marks": 82
}
```

#### `DELETE /v1/admin/results/{result}` — Delete a result

Who: Admin, staff with **Results: delete** · Plan feature: **Results**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `result` | path | integer | required | id |

#### `GET /v1/admin/results/{result}/edit` — Edit result: current values and form options

Who: Admin, staff with **Results: edit** · Plan feature: **Results**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `result` | path | integer | required | id |

#### `GET /v1/admin/results/details/{student_id}/{exam_id}` — A student's result in an exam (subject-wise)

Who: Admin, staff with **Results: view** · Plan feature: **Results**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student_id` | path | integer | required | id |
| `exam_id` | path | integer | required | id |

#### `GET /v1/admin/results/marksheet/{student_id}/{exam_id}` — Marksheet (printable)

Who: Admin, staff with **Results: view** · Plan feature: **Results** · Answer: a printable HTML page

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student_id` | path | integer | required | id |
| `exam_id` | path | integer | required | id |

#### `POST /v1/admin/results/publish` — Publish or unpublish results

Who: Admin, staff with **Results: edit** · Plan feature: **Results**

Published results are visible in the parent app. Each item is the text `"<class_id>|<exam_id>"` (scope `class`) or `"<student_id>|<exam_id>"` (scope `student`).

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `items` | body | array | required |  |
| `action` | body | string | required | one of: publish, unpublish |
| `scope` | body | string | optional | one of: class, student |

```json
{
    "items": [
        "1|2",
        "2|2"
    ],
    "action": "publish",
    "scope": "class"
}
```

#### `GET /v1/admin/results/publish-details/{class_id}/{exam_id}` — Publishing: students of a class in an exam

Who: Admin, staff with **Results: view** · Plan feature: **Results**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | path | integer | required | id |
| `exam_id` | path | integer | required | id |

#### `GET /v1/admin/results/publish-list` — Publishing: classes and exams with results

Who: Admin, staff with **Results: view** · Plan feature: **Results**

#### `GET /v1/admin/results/semesters` — Semester & annual results of a class

Who: Admin, staff with **Results: view** · Plan feature: **Results**

Query: `class_id`.

#### `GET /v1/admin/results/semesters/marksheet/{student}` — Annual marksheet of a student (printable)

Who: Admin, staff with **Results: view** · Plan feature: **Results** · Answer: a printable HTML page

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student` | path | integer | required | id |

#### `POST /v1/admin/results/store-student` — Save all subject marks of one student

Who: Admin, staff with **Results: add** · Plan feature: **Results**

`marks` is an object **subject_id → mark**.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student_id` | body | integer | required | id from students |
| `class_id` | body | integer | required | id from classes |
| `exam_id` | body | integer | required | id from exams |
| `marks` | body | array | required |  |

```json
{
    "student_id": 11,
    "class_id": 1,
    "exam_id": 2,
    "marks": {
        "3": 78,
        "4": 85
    }
}
```

#### `GET /v1/admin/routines/exam` — List exam routines

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading**

#### `POST /v1/admin/routines/exam` — Save an exam routine for a class

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `exam_id` | body | integer | required | id from exams |
| `class_id` | body | integer | required | id from classes |
| `routines` | body | array | required |  |
| `routines[].subject_id` | body | integer | required | id from subjects |
| `routines[].date` | body | date | optional | YYYY-MM-DD |
| `routines[].start_time` | body | time | optional | HH:MM (24h) |
| `routines[].end_time` | body | time | optional | HH:MM (24h) · after routines.*.start_time |
| `routines[].room_number` | body | string | optional | max 50 chars |

```json
{
    "exam_id": 2,
    "class_id": 1,
    "routines": [
        {
            "subject_id": 3,
            "date": "2027-01-10",
            "start_time": "10:00",
            "end_time": "13:00",
            "room_number": "101"
        }
    ]
}
```

#### `GET /v1/admin/routines/exam/pdf` — Exam routine (printable)

Who: Admin, staff with **Exams & grading: view** · Plan feature: **Exams & grading** · Answer: a printable HTML page

Query: `exam_id`, `class_id`.

#### `GET /v1/admin/routines/exam/create` — New exam routine: form options

Who: Admin, staff with **Exams & grading: add** · Plan feature: **Exams & grading**

#### `PUT /v1/admin/routines/exam/{routine}` — Update an exam routine

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `routine` | path | integer | required | id |
| `exam_id` | body | integer | required | id from exams |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `date` | body | date | required | YYYY-MM-DD |
| `start_time` | body | time | required | HH:MM (24h) |
| `end_time` | body | time | required | HH:MM (24h) · after start_time |
| `room_number` | body | string | optional | max 50 chars |

```json
{
    "exam_id": 1,
    "class_id": 1,
    "subject_id": 1,
    "date": "2026-12-20",
    "start_time": "09:00",
    "end_time": "09:00"
}
```

#### `DELETE /v1/admin/routines/exam/{routine}` — Delete an exam routine

Who: Admin, staff with **Exams & grading: delete** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `routine` | path | integer | required | id |

#### `GET /v1/admin/routines/exam/{routine}/edit` — Edit exam routine: current values and form options

Who: Admin, staff with **Exams & grading: edit** · Plan feature: **Exams & grading**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `routine` | path | integer | required | id |

### 5.11 Classroom

#### `GET /v1/admin/book-lists` — List book list entries

Who: Admin, staff with **Book list: view** · Plan feature: **Book list**

#### `POST /v1/admin/book-lists` — Add a book to a class's book list

Who: Admin, staff with **Book list: add** · Plan feature: **Book list**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `book_name` | body | string | required | max 255 chars |
| `author` | body | string | optional | max 255 chars |
| `publisher` | body | string | optional | max 255 chars |
| `edition` | body | string | optional | max 255 chars |
| `academic_year` | body | string | required | max 9 chars |
| `is_mandatory` | body | boolean | optional |  |

```json
{
    "class_id": 1,
    "subject_id": 3,
    "book_name": "Mathematics",
    "author": "NCTB",
    "publisher": "NCTB",
    "academic_year": "2026",
    "is_mandatory": true
}
```

#### `GET /v1/admin/book-lists/pdf` — Book list (printable)

Who: Admin, staff with **Book list: view** · Plan feature: **Book list** · Answer: a printable HTML page

Query: `class_id`.

#### `GET /v1/admin/book-lists/create` — New book list entry: form options

Who: Admin, staff with **Book list: add** · Plan feature: **Book list**

#### `GET /v1/admin/diaries` — List diary entries

Who: Admin, staff with **Class diary: view** · Plan feature: **Class diary**

#### `POST /v1/admin/diaries` — Add a class diary / homework

Who: Admin, staff with **Class diary: add** · Plan feature: **Class diary** · Send as `multipart/form-data`

An admin must choose the `teacher_id` (teachers.id) the diary is from. Attachment (pdf/jpg/png): multipart `attachment`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `academic_session_id` | body | integer | required | id from academic sessions |
| `subject_id` | body | integer | required | id from subjects |
| `teacher_id` | body | integer | optional |  |
| `diary_date` | body | date | required | YYYY-MM-DD |
| `submission_date` | body | date | optional | YYYY-MM-DD |
| `title` | body | string | required | max 255 chars |
| `description` | body | string | required |  |
| `attachment` | body | file | optional | pdf, jpg, jpeg, png · also checked by the server |
| `status` | body | string | required | one of: active, inactive |

```json
{
    "class_id": 1,
    "academic_session_id": 1,
    "subject_id": 3,
    "teacher_id": 2,
    "diary_date": "2026-12-20",
    "submission_date": "2026-12-22",
    "title": "Homework: Chapter 3",
    "description": "Solve exercise 3.1",
    "status": "active"
}
```

#### `GET /v1/admin/diaries/create` — New diary entry: form options

Who: Admin, staff with **Class diary: add** · Plan feature: **Class diary**

#### `GET /v1/admin/diaries/{diary}` — Get one diary entry

Who: Admin, staff with **Class diary: view** · Plan feature: **Class diary**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `diary` | path | integer | required | id |

#### `PUT /v1/admin/diaries/{diary}` — Update a diary entry

Who: Admin, staff with **Class diary: edit** · Plan feature: **Class diary** · Send as `multipart/form-data`

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `diary` | path | integer | required | id |
| `class_id` | body | integer | required | id from classes |
| `academic_session_id` | body | integer | required | id from academic sessions |
| `subject_id` | body | integer | required | id from subjects |
| `teacher_id` | body | integer | optional |  |
| `diary_date` | body | date | required | YYYY-MM-DD |
| `submission_date` | body | date | optional | YYYY-MM-DD |
| `title` | body | string | required | max 255 chars |
| `description` | body | string | required |  |
| `attachment` | body | file | optional | pdf, jpg, jpeg, png · also checked by the server |
| `status` | body | string | required | one of: active, inactive |

```json
{
    "class_id": 1,
    "academic_session_id": 1,
    "subject_id": 1,
    "diary_date": "2026-12-20",
    "title": "Title",
    "description": "Description",
    "status": "active"
}
```

#### `DELETE /v1/admin/diaries/{diary}` — Delete a diary entry

Who: Admin, staff with **Class diary: delete** · Plan feature: **Class diary**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `diary` | path | integer | required | id |

#### `GET /v1/admin/diaries/{diary}/edit` — Edit diary entry: current values and form options

Who: Admin, staff with **Class diary: edit** · Plan feature: **Class diary**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `diary` | path | integer | required | id |

#### `GET /v1/admin/routines/class` — Class routines (timetable)

Who: Admin, staff with **Class routine: view** · Plan feature: **Class routine**

Query (optional): `class_id`.

#### `POST /v1/admin/routines/class` — Add a period to the class routine

Who: Admin, staff with **Class routine: add** · Plan feature: **Class routine**

`day` is a **list** of days: one period is created per day. Overlaps with the tiffin break, the teacher's or the class's other periods are refused (422).

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `teacher_id` | body | integer | required | id from teachers |
| `start_time` | body | time | required | HH:MM (24h) |
| `end_time` | body | time | required | HH:MM (24h) · after start_time |
| `room_number` | body | string | optional | max 50 chars |
| `day` | body | array | required | min 1 |
| `day[]` | body | string | required | one of: Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday |

```json
{
    "class_id": 1,
    "subject_id": 3,
    "teacher_id": 2,
    "start_time": "09:00",
    "end_time": "09:45",
    "room_number": "101",
    "day": [
        "Sunday",
        "Tuesday"
    ]
}
```

#### `GET /v1/admin/routines/class/pdf` — Class routine (printable)

Who: Admin, staff with **Class routine: view** · Plan feature: **Class routine** · Answer: a printable HTML page

Query: `class_id`.

#### `GET /v1/admin/routines/class/create` — New class routine period: form options

Who: Admin, staff with **Class routine: add** · Plan feature: **Class routine**

#### `PUT /v1/admin/routines/class/{routine}` — Change one period

Who: Admin, staff with **Class routine: edit** · Plan feature: **Class routine**

Here `day` is **one** day (text), not a list.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `routine` | path | integer | required | id |
| `class_id` | body | integer | required | id from classes |
| `subject_id` | body | integer | required | id from subjects |
| `teacher_id` | body | integer | required | id from teachers |
| `start_time` | body | time | required | HH:MM (24h) |
| `end_time` | body | time | required | HH:MM (24h) · after start_time |
| `room_number` | body | string | optional | max 50 chars |
| `day` | body | string | required | one of: Sunday, Monday, Tuesday, Wednesday, Thursday, Friday, Saturday |

```json
{
    "class_id": 1,
    "subject_id": 3,
    "teacher_id": 2,
    "start_time": "09:00",
    "end_time": "09:50",
    "room_number": "102",
    "day": "Sunday"
}
```

#### `DELETE /v1/admin/routines/class/{routine}` — Delete a class routine period

Who: Admin, staff with **Class routine: delete** · Plan feature: **Class routine**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `routine` | path | integer | required | id |

#### `GET /v1/admin/routines/class/{routine}/edit` — Edit class routine period: current values and form options

Who: Admin, staff with **Class routine: edit** · Plan feature: **Class routine**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `routine` | path | integer | required | id |

#### `GET /v1/admin/routines/settings` — School hours and tiffin break

Who: Admin, staff with **Class routine: view** · Plan feature: **Class routine**

#### `PUT /v1/admin/routines/settings` — Save school hours and tiffin break

Who: Admin, staff with **Class routine: edit** · Plan feature: **Class routine**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `school_start_time` | body | string | required |  |
| `school_end_time` | body | string | required |  |
| `working_days` | body | array | required |  |
| `tiffin_start_time` | body | string | required |  |
| `tiffin_end_time` | body | string | required |  |
| `tiffin_times` | body | array | optional |  |
| `tiffin_times[].start` | body | string | optional |  |
| `tiffin_times[].end` | body | string | optional |  |

```json
{
    "school_start_time": "08:00",
    "school_end_time": "14:00",
    "working_days": [
        "Saturday",
        "Sunday",
        "Monday",
        "Tuesday",
        "Wednesday",
        "Thursday"
    ],
    "tiffin_start_time": "11:00",
    "tiffin_end_time": "11:30"
}
```

### 5.12 Finance

#### `GET /v1/admin/expense-types` — List expense types

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance**

#### `POST /v1/admin/expense-types` — Create an expense type

Who: Admin, Accountant, staff with **Expenses & finance: add** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars · must be unique |
| `description` | body | string | optional | max 1000 chars |

```json
{
    "name": "Electricity",
    "description": "Monthly bill"
}
```

#### `GET /v1/admin/expense-types/create` — New expense type: form options

Who: Admin, Accountant, staff with **Expenses & finance: add** · Plan feature: **Expenses & finance**

#### `GET /v1/admin/expense-types/{expense_type}` — Get one expense type

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense_type` | path | integer | required | id |

#### `PUT /v1/admin/expense-types/{expense_type}` — Update an expense type

Who: Admin, Accountant, staff with **Expenses & finance: edit** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense_type` | path | integer | required | id |
| `name` | body | string | required | max 255 chars · must be unique |
| `description` | body | string | optional | max 1000 chars |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Name"
}
```

#### `DELETE /v1/admin/expense-types/{expense_type}` — Delete an expense type

Who: Admin, Accountant, staff with **Expenses & finance: delete** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense_type` | path | integer | required | id |

#### `GET /v1/admin/expense-types/{expense_type}/edit` — Edit expense type: current values and form options

Who: Admin, Accountant, staff with **Expenses & finance: edit** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense_type` | path | integer | required | id |

#### `GET /v1/admin/expenses` — List expenses

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance**

Query (optional): `month`, `year`, `expense_type`, `search`, `page`.

#### `POST /v1/admin/expenses` — Add an expense

Who: Admin, Accountant, staff with **Expenses & finance: add** · Plan feature: **Expenses & finance**

`expense_type` is the type's **name**. For `Teacher Salary` send `teacher_id` (the teacher's **user** id, as listed by the form options); for `Staff Salary` send `employee_id`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `amount` | body | number | required | min 0 |
| `date` | body | date | required | YYYY-MM-DD |
| `description` | body | string | optional |  |
| `expense_type` | body | string | required | name from expense types |
| `teacher_id` | body | integer | if expense_type = Teacher Salary | id from users |
| `employee_id` | body | integer | if expense_type = Staff Salary | id from employees |

```json
{
    "amount": 4500,
    "date": "2026-12-20",
    "expense_type": "Electricity",
    "description": "November bill"
}
```

#### `GET /v1/admin/expenses/pdf` — Expenses list (printable)

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance** · Answer: a printable HTML page

Same filters as the list.

#### `GET /v1/admin/expenses/create` — New expense: form options

Who: Admin, Accountant, staff with **Expenses & finance: add** · Plan feature: **Expenses & finance**

#### `PUT /v1/admin/expenses/{expense}` — Update an expense

Who: Admin, Accountant, staff with **Expenses & finance: edit** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense` | path | integer | required | id |
| `amount` | body | number | required | min 0 |
| `date` | body | date | required | YYYY-MM-DD |
| `description` | body | string | optional |  |
| `expense_type` | body | string | required | name from expense types |
| `teacher_id` | body | integer | if expense_type = Teacher Salary | id from users |
| `employee_id` | body | integer | if expense_type = Staff Salary | id from employees |

```json
{
    "amount": 100,
    "date": "2026-12-20",
    "expense_type": "Expense type"
}
```

#### `DELETE /v1/admin/expenses/{expense}` — Delete an expense

Who: Admin, Accountant, staff with **Expenses & finance: delete** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense` | path | integer | required | id |

#### `GET /v1/admin/expenses/{expense}/edit` — Edit expense: current values and form options

Who: Admin, Accountant, staff with **Expenses & finance: edit** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `expense` | path | integer | required | id |

#### `POST /v1/admin/fee-collections` — Collect other fees from a student

Who: Admin, Accountant, staff with **Fee collection: add** · Plan feature: **Fee collection**

Saves one income record per fee line; together they make one receipt (student + date). Print it with `finances/pdf?student_id=…&date=…`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes |
| `student_id` | body | integer | required | id from students |
| `date` | body | date | required | YYYY-MM-DD |
| `fees` | body | array | required | min 1 |
| `fees[].fee_type_id` | body | integer | required | id from fee types |
| `fees[].amount` | body | number | required | min 0 |

```json
{
    "class_id": 1,
    "student_id": 11,
    "date": "2026-12-20",
    "fees": [
        {
            "fee_type_id": 2,
            "amount": 500
        },
        {
            "fee_type_id": 3,
            "amount": 150
        }
    ]
}
```

#### `GET /v1/admin/fee-collections/create` — Collect fees: form options

Who: Admin, Accountant, staff with **Fee collection: add** · Plan feature: **Fee collection**

#### `GET /v1/admin/fee-collections/get-students` — Collect fees: students of a class

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

Query: `class_id`.

#### `GET /v1/admin/fee-types` — List fee types

Who: Admin, staff with **Fee collection: view** · Plan feature: **Fee collection**

#### `POST /v1/admin/fee-types` — Create a fee type

Who: Admin, staff with **Fee collection: add** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `name` | body | string | required | max 255 chars |
| `description` | body | string | optional |  |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Exam Fee",
    "description": "Charged each exam",
    "is_active": true
}
```

#### `GET /v1/admin/fee-types/create` — New fee type: form options

Who: Admin, staff with **Fee collection: add** · Plan feature: **Fee collection**

#### `PUT /v1/admin/fee-types/{fee_type}` — Update a fee type

Who: Admin, staff with **Fee collection: edit** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `fee_type` | path | integer | required | id |
| `name` | body | string | required | max 255 chars |
| `description` | body | string | optional |  |
| `is_active` | body | boolean | optional |  |

```json
{
    "name": "Name"
}
```

#### `DELETE /v1/admin/fee-types/{fee_type}` — Delete a fee type

Who: Admin, staff with **Fee collection: delete** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `fee_type` | path | integer | required | id |

#### `GET /v1/admin/fee-types/{fee_type}/edit` — Edit fee type: current values and form options

Who: Admin, staff with **Fee collection: edit** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `fee_type` | path | integer | required | id |

#### `GET /v1/admin/finances` — Income records (fees collected)

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance**

#### `GET /v1/admin/finances/pdf` — Fee receipt (printable)

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance** · Answer: a printable HTML page

Query: `student_id`, `date` (YYYY-MM-DD).

#### `GET /v1/admin/finances/{finance}` — Get one fee receipt

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `finance` | path | integer | required | id |

#### `PUT /v1/admin/finances/{finance}` — Change a fee receipt

Who: Admin, Accountant, staff with **Expenses & finance: edit** · Plan feature: **Expenses & finance**

Replaces the receipt's fee lines; the records get **new ids**.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `finance` | path | integer | required | id |
| `student_id` | body | integer | required | id from students |
| `date` | body | date | required | YYYY-MM-DD |
| `fees` | body | array | required | min 1 |
| `fees[].fee_type_id` | body | integer | required | id from fee types |
| `fees[].amount` | body | number | required | min 0 |

```json
{
    "student_id": 11,
    "date": "2026-12-20",
    "fees": [
        {
            "fee_type_id": 2,
            "amount": 550
        }
    ]
}
```

#### `DELETE /v1/admin/finances/{finance}` — Delete a fee receipt

Who: Admin, Accountant, staff with **Expenses & finance: delete** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `finance` | path | integer | required | id |

#### `GET /v1/admin/finances/{finance}/edit` — Edit fee receipt: current values and form options

Who: Admin, Accountant, staff with **Expenses & finance: edit** · Plan feature: **Expenses & finance**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `finance` | path | integer | required | id |

#### `GET /v1/admin/finances/preview` — Fee receipt preview (printable)

Who: Admin, Accountant, staff with **Expenses & finance: view** · Plan feature: **Expenses & finance** · Answer: a printable HTML page

Query: `student_id`, `date` (YYYY-MM-DD).

#### `GET /v1/admin/invoice-customizer` — Receipt templates

Who: Admin, staff with **Admin only** · Plan feature: **Invoice design**

#### `GET /v1/admin/invoice-customizer/preview/{style}` — Preview a receipt template (printable)

Who: Admin, staff with **Admin only** · Plan feature: **Invoice design** · Answer: a printable HTML page

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `style` | path | string | required | style1 … style10 |

#### `POST /v1/admin/invoice-customizer/select` — Choose the receipt template

Who: Admin, staff with **Admin only** · Plan feature: **Invoice design**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `template` | body | string | required |  |

```json
{
    "template": "style2"
}
```

#### `GET /v1/admin/monthly-fee-amounts` — Monthly (tuition) fee per class

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

#### `POST /v1/admin/monthly-fee-amounts` — Set a class's monthly fee

Who: Admin, Accountant, staff with **Fee collection: add** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `class_id` | body | integer | required | id from classes · also checked by the server |
| `amount` | body | number | required | min 0 |
| `status` | body | string | required | one of: active, inactive |

```json
{
    "class_id": 1,
    "amount": 1200,
    "status": "active"
}
```

#### `GET /v1/admin/monthly-fee-amounts/create` — New class monthly fee: form options

Who: Admin, Accountant, staff with **Fee collection: add** · Plan feature: **Fee collection**

#### `GET /v1/admin/monthly-fee-amounts/{monthly_fee_amount}` — Get one class monthly fee

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee_amount` | path | integer | required | id |

#### `PUT /v1/admin/monthly-fee-amounts/{monthly_fee_amount}` — Update a class monthly fee

Who: Admin, Accountant, staff with **Fee collection: edit** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee_amount` | path | integer | required | id |
| `class_id` | body | integer | required | id from classes · also checked by the server |
| `amount` | body | number | required | min 0 |
| `status` | body | string | required | one of: active, inactive |

```json
{
    "class_id": 1,
    "amount": 100,
    "status": "active"
}
```

#### `DELETE /v1/admin/monthly-fee-amounts/{monthly_fee_amount}` — Delete a class monthly fee

Who: Admin, Accountant, staff with **Fee collection: delete** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee_amount` | path | integer | required | id |

#### `GET /v1/admin/monthly-fee-amounts/{monthly_fee_amount}/edit` — Edit class monthly fee: current values and form options

Who: Admin, Accountant, staff with **Fee collection: edit** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee_amount` | path | integer | required | id |

#### `GET /v1/admin/monthly-fee-amounts/get-amount` — Monthly fee of a class

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

Query: `class_id`.

#### `GET /v1/admin/monthly-fees` — Monthly fee payments

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

Query (optional): `class_id`, `month` (English name), `year`, `status`, `search`, `page`. Lists **saved fee records only**: a student with no record for a month (not billed yet) is not here, so an empty list does not mean nothing is owed. For who owes a month's fee, use *Unpaid monthly fees (dues)*.

#### `POST /v1/admin/monthly-fees` — Record a monthly fee

Who: Admin, Accountant, staff with **Fee collection: add** · Plan feature: **Fee collection**

`month` is the English month name. One record per student, month and year. `paid_date` is required when `status` is `paid`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `student_id` | body | integer | required | id from students |
| `payment_year` | body | integer | required | min 2020 · max 2099 |
| `month` | body | string | required | one of: January, February, March, April, May, June, July, August, September, October, November, December · must be unique |
| `amount` | body | number | required | min 0 |
| `discount` | body | number | optional | min 0 · ≤ amount |
| `status` | body | string | required | one of: pending, paid, cancelled |
| `paid_date` | body | date | if status = paid | YYYY-MM-DD |
| `notes` | body | string | optional | max 500 chars |

```json
{
    "student_id": 11,
    "payment_year": 2026,
    "month": "December",
    "amount": 1200,
    "discount": 0,
    "status": "paid",
    "paid_date": "2026-12-20",
    "notes": "Cash"
}
```

#### `GET /v1/admin/monthly-fees/pdf` — Monthly fees list (printable)

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection** · Answer: a printable HTML page

Same filters as the list.

#### `GET /v1/admin/monthly-fees/create` — New monthly fee: form options

Who: Admin, Accountant, staff with **Fee collection: add** · Plan feature: **Fee collection**

#### `GET /v1/admin/monthly-fees/{monthly_fee}` — Get one monthly fee

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee` | path | integer | required | id |

#### `PUT /v1/admin/monthly-fees/{monthly_fee}` — Update a monthly fee

Who: Admin, Accountant, staff with **Fee collection: edit** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee` | path | integer | required | id |
| `student_id` | body | integer | required | id from students |
| `payment_year` | body | integer | required | min 2020 · max 2099 |
| `month` | body | string | required | one of: January, February, March, April, May, June, July, August, September, October, November, December · must be unique |
| `amount` | body | number | required | min 0 |
| `discount` | body | number | optional | min 0 · ≤ amount |
| `status` | body | string | required | one of: pending, paid, cancelled |
| `paid_date` | body | date | if status = paid | YYYY-MM-DD |
| `notes` | body | string | optional | max 500 chars |

```json
{
    "student_id": 1,
    "payment_year": 1,
    "month": "January",
    "amount": 100,
    "status": "pending"
}
```

#### `DELETE /v1/admin/monthly-fees/{monthly_fee}` — Delete a monthly fee

Who: Admin, Accountant, staff with **Fee collection: delete** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee` | path | integer | required | id |

#### `GET /v1/admin/monthly-fees/{monthlyFee}/pdf` — Monthly fee receipt (printable)

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection** · Answer: a printable HTML page

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthlyFee` | path | integer | required | id |

#### `GET /v1/admin/monthly-fees/{monthly_fee}/edit` — Edit monthly fee: current values and form options

Who: Admin, Accountant, staff with **Fee collection: edit** · Plan feature: **Fee collection**

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `monthly_fee` | path | integer | required | id |

#### `GET /v1/admin/monthly-fees/class-report` — Monthly fees: class report

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

Query: `class_id`, `year`.

#### `GET /v1/admin/monthly-fees/student-report` — Monthly fees: student report

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

Query: `student_id`, `year`.

#### `GET /v1/admin/monthly-fees/unpaid` — Unpaid monthly fees (dues)

Who: Admin, Accountant, staff with **Fee collection: view** · Plan feature: **Fee collection**

The website's *Unpaid* screen: who owes the fee for one month, and how much. Query (all optional): `class_id`, `month`, `year`, `student_id`, `roll_no`, `page`. `month` may be the English name (`May`, any case), its first three letters, or its number (`5`); left out, it is the current month. An unreadable `month` or `year` is refused (422) rather than replaced by the current month, and `filters` in the answer shows the month and year actually used. A student is owed from the month of `joined_on` (earliest admission, or the day they were added: `joined_from` = `admission` | `added`), so students who joined after the chosen month are not listed. `status`: `pending` (billed, not paid; `monthly_fee_id` set) or `unbilled` (no fee record for the month: owed at the class's monthly fee). `totalDue` and `totalCount` cover every page; show them as the due figure rather than adding up rows. A future month has no dues.

#### `GET /v1/admin/students-by-class` — Students of a class (for fee screens)

Who: Admin, Accountant, staff with **Any staff**

Query: `class_id`.

### 5.13 Notifications

#### `GET /v1/admin/notifications` — Send notification: form options

Who: Admin, staff with **SMS & notifications: view** · Plan feature: **SMS & notifications**

#### `GET /v1/admin/notifications/get-students` — Students to notify

Who: Admin, staff with **SMS & notifications: view** · Plan feature: **SMS & notifications**

Query: `class_id`.

#### `GET /v1/admin/notifications/get-teachers` — Teachers to notify

Who: Admin, staff with **SMS & notifications: view** · Plan feature: **SMS & notifications**

#### `GET /v1/admin/notifications/history` — Sent notifications

Who: Admin, staff with **SMS & notifications: view** · Plan feature: **SMS & notifications**

#### `POST /v1/admin/notifications/send` — Send a notification (push / SMS)

Who: Admin, staff with **SMS & notifications: add** · Plan feature: **SMS & notifications**

`type`: `all`, `teachers`, `students` (their parents), `class` (+ `class_id`) or `individual` (+ `user_ids`). `delivery_channel`: `push`, `sms` or `both`.

| Field | In | Type | Required | Notes |
|---|---|---|---|---|
| `title` | body | string | required | max 255 chars |
| `message` | body | string | required |  |
| `type` | body | string | required | one of: all, teachers, students, class, individual |
| `notification_type` | body | string | optional |  |
| `delivery_channel` | body | string | required | one of: push, sms, both |
| `class_id` | body | integer | if type = class |  |
| `user_ids` | body | array | if type = individual |  |
| `user_ids[]` | body | integer | optional | id from users |

```json
{
    "title": "Holiday",
    "message": "School is closed tomorrow.",
    "type": "class",
    "class_id": 1,
    "delivery_channel": "push"
}
```

