# Pathshala Bondhu v1 Quick Test Checklist

Audit date: 21 December 2026  
Scope: `ADMIN_APP_IMPLEMENTATION_PLAN.md` (v1 scope) and `API.md`

**Audit result:** All v1 features listed in the plan are implemented in `lib/` (admin, teacher, and parent additions), with the six "hide for later" admin actions gated behind `AdminV1Flags` (`false`). Postponed and website-only features are not exposed in admin UI/menu.

**Code checks run:**
- `flutter test` — 199 tests passed.
- `flutter analyze lib test` — no errors; existing warning/info items only.

**Test prerequisites:** one admin account, one accountant account, one staff account with limited permissions, one tenant with plan features enabled, one teacher app account, one parent app account with at least two children, and sample students/classes/fees/exams/routines.

---

## 1. Access and account

- [ ] **Admin login**: sign in with email/password. App opens Admin Home and loads session from `/v1/admin/me`.
- [ ] **Accountant login**: sign in on Admin role. Dashboard and allowed finance modules load; disallowed modules remain hidden.
- [ ] **Staff login**: sign in with staff credentials. Only permitted modules/actions are visible; create/edit/delete buttons hidden when not permitted; finance amounts hidden when `see_finance` is false.
- [ ] **Staff without dashboard**: Home shows allowed shortcuts, and the navigation drawer shows allowed modules, instead of a 403 error screen.
- [ ] **Profile**: open Profile, view own details; edit name/email; save and reload.
- [ ] **Change password**: change password with valid confirmation; reject wrong current password/short mismatch.
- [ ] **Push token**: fresh login attempts device-token registration; 403 failure shows a non-blocking warning and app continues.
- [ ] **Sign out**: confirm sign out calls server logout, clears local session, and returns to login.
- [ ] **Received notifications**: notification bell opens inbox; unread count, mark read, delete, and load more work.
- [ ] **Inbox fallback**: when shared notification endpoints return 403, sent history opens instead when allowed; otherwise an unavailable state is shown.
- [ ] **Plan/feature visibility**: disable a plan feature or staff permission and confirm the matching menu/tab/shortcut is hidden and calls show the server 403 message where applicable.

## 2. Admin Home and dashboard

- [ ] **Dashboard metrics**: active students, active teachers, today's student attendance, today's teacher attendance, today's/monthly fee collection, unpaid dues, month income, month expense, and pending leave show correct values.
- [ ] **Dashboard fallbacks**: when dashboard omits attendance/leave/dues, figures still load from the documented fallback endpoints.
- [ ] **Recent admissions**: recent admission rows show and open the matching admission/student.
- [ ] **Shortcuts**: Attendance, Scan QR, Collect fee, Dues, Admit student, Approve leave, and Send notice open the correct screens and respect permissions.
- [ ] **Navigation drawer**: the hamburger button opens the drawer from Home, Students, Fees, and Profile. Drawer groups expand and collapse. Entries follow the allowed `/v1/admin/me` menu, hide website/postponed entries, and show **Attendance** first in Daily work. Home no longer lists modules at the bottom.
- [ ] **Tabs**: bottom tabs show Home, Students, Fees, Profile (hidden tabs disappear when disabled/unavailable).

## 3. Students, admission, and parents

### Students and admission

- [ ] **Student list**: search, class/batch filter, and Current/Left filter work; pagination/load more works.
- [ ] **Student profile**: photo, ID, class/batch, roll, session, gender, DOB, status, parent/guardian phone load; call guardian action works when phone exists.
- [ ] **Profile shortcuts**: fee history, results, attendance records, leave requests, and Student left open the correct screen/filter.
- [ ] **Admission (new, no fee lines)**: create a new student and parent with no fee lines; saved via student endpoint; credentials shown once with copy/share.
- [ ] **Admission (new, with fee lines)**: create a new student with fee lines; admission saves; credentials shown if returned; receipt can be viewed and shared.
- [ ] **Admission (existing student)**: add an admission with fee lines for an existing student; receipt view/share works.
- [ ] **Parent linking**: search/link an existing parent for a sibling; create a new parent when not found.
- [ ] **Admission list**: list admissions and open receipt; copy/share receipt works.
- [ ] **Edit student**: edit name, class/batch, roll, session, gender, DOB, photo; changing class moves student to another batch.
- [ ] **Student left**: mark a current student as left with leaving date; due-fees confirmation appears and requires `accept_dues` confirmation when fees are due; student appears under Left filter.
- [ ] **Hidden admission edit**: no **Edit admission** button is shown on admission receipt.
- [ ] **Parent directory**: parent list loads, searches/filters locally, and paginates.
- [ ] **Parent profile**: contact details, parent ID, linked children, and call action work.
- [ ] **Add/edit parent**: create a parent login; edit contact details/password; validate required fields.
- [ ] **No destructive actions**: student/admission/parent delete actions are not present.

### Teachers and staff

- [ ] **Teacher list**: list, search, open teacher detail/contact; call action works.
- [ ] **Employee list**: list, search, open employee detail/contact with designation, phone, joining date, salary; call action works.
- [ ] **Salary expense**: add an expense with Teacher Salary (teacher required) and Staff Salary (employee required); linked teacher/employee is saved.
- [ ] **No add/edit**: teacher/employee add/edit entry points are not shown.

## 4. Attendance and QR

### Student attendance

- [ ] **Student sheet**: choose class/batch and date; section selector appears when sections exist; default status is Present; mark Present/Absent/Late/Leave; add remarks; save.
- [ ] **Correct saved day**: reopen same class/batch/date; existing statuses load; change a status and save again successfully.
- [ ] **Absence message offer**: after saving with absent students, offer appears; opening notice prefills absent-student recipients/message (or class fallback); send works.
- [ ] **Student attendance records**: list, class/date/student filters, pagination; open one record, correct status/remarks, save.
- [ ] **Records from profile**: opening Attendance records from student profile is prefilled for that student.
- [ ] **Student monthly report**: select class, month, year; report rows load and show status/percentage values.
- [ ] **No delete action**: attendance record delete is not present.

### Teacher attendance and QR

- [ ] **Teacher attendance sheet**: choose date; load teachers; mark status, check-in/check-out, remarks; validation blocks missing/invalid check-in/out; save.
- [ ] **Teacher record correction**: records list opens one record; edit status/check-in/check-out/remarks and save.
- [ ] **Teacher monthly report**: select month and year; report loads.
- [ ] **QR scan**: enter valid card code/token → marked; scan again → already marked; invalid code → invalid; refused case shows server message.
- [ ] **QR camera scan**: **Scan with camera** opens the camera and asks for camera permission; scanning a student ID-card QR code marks the student and keeps the camera open for the next card; the result appears over the camera. Denying camera permission shows a message and allows returning to manual entry. The flashlight toggle works.
- [ ] **QR scan sounds**: a newly marked scan plays the success sound. Already marked, invalid, refused, failed requests, and an empty manual submission play the error sound. Holding one card in the camera view does not submit it repeatedly.
- [ ] **QR card view**: open a student card and view name, class, roll, token, and QR link.
- [ ] **Reset QR**: confirm reset for a student; new token/card appears/refreshes.
- [ ] **QR sheet hidden**: no printable QR card sheet sharing action is present.

## 5. Leave

- [ ] **Leave requests**: list loads; filter pending/approved/rejected and student/teacher; pagination works.
- [ ] **Decide leave**: approve, reject, or cancel with optional note; confirmation appears where required; status updates.
- [ ] **Enter leave for student**: open Enter leave, choose student/type/dates/reason, optionally approve immediately; saved.
- [ ] **Teacher option hidden**: Enter leave shows only Student option.
- [ ] **Balances hidden**: leave balances chip/section is not shown.

## 6. Fees, money, income, and expenses

### Monthly fees and dues

- [ ] **Collect monthly fee**: select student, year; choose one or several unpaid months; discount/amount, paid status/date, Cash/bKash/Nagad note work; save; View receipt and Share receipt shown.
- [ ] **Existing due correction**: editing an existing monthly payment loads current values and saves changes.
- [ ] **Monthly payments list**: search/filter by class, month, year; open detail/receipt; share/copy works.
- [ ] **Dues list**: unpaid fees load; filter locally by class/student/month/year; total updates; open collection from a due row; call guardian works.
- [ ] **Dues reminder**: Send reminder opens prefilled notice for selected class/guardians; send works.
- [ ] **Fee visibility**: when `see_finance` is false, money amounts are masked and finance actions are limited.

### Other fees, reports, and fee setup views

- [ ] **Collect other fees**: choose student and existing fee types; add one or more lines; save; receipt opens.
- [ ] **Other-fee receipts**: income/receipt list loads; open receipt; copy/share works.
- [ ] **Receipt edit hidden**: no receipt line **Edit** action is shown.
- [ ] **Fee reports**: class report and student report by year load; share report works.
- [ ] **Share monthly fee list**: share action works from monthly fees.
- [ ] **Fee types read-only**: fee types list loads; add/edit actions are hidden.
- [ ] **Class monthly fees read-only**: class fee amounts list loads; add/edit actions from this list are hidden.
- [ ] **Set fee for new class**: new class/batch flow offers setting its monthly fee amount.
- [ ] **Income & expenses**: switch between Income and Expense inside Fees; month/year filters and totals work.
- [ ] **Expenses**: add and edit expense; expense type list loads; salary flows work; delete is not present.
- [ ] **Payment/expense deletion**: no delete actions for monthly fees, finances, expenses, fee types, or monthly fee amounts.

## 7. Exams and results

- [ ] **Exams**: list loads; add an exam/model test name; edit/rename and toggle active.
- [ ] **Marks entry by subject**: choose class and exam; choose subject; enter marks for the class; validation rejects invalid marks; save; values reload.
- [ ] **Marks entry by student**: switch to by-student mode; enter all subject marks for one student; save.
- [ ] **Ranked results**: results tab loads ranked class list with merit position, totals, grade, GPA.
- [ ] **Student result**: tap a result row to see subject-wise marks; correct one mark and save.
- [ ] **Publish/unpublish**: publish and unpublish whole class and selected students; confirmation appears; list refreshes.
- [ ] **Exam/model-test routine**: exam routine tab loads by class, view-only; no add/edit controls.
- [ ] **Postponed outputs hidden**: no marksheet, admit card, semester/annual admin result, or result-publish message offer appears.

## 8. Classroom and academic basics

- [ ] **Class diary**: diary tab lists posted entries by class with pagination; open entry detail; read-only (no add/edit).
- [ ] **Class routine view**: class routine tab lists periods by class with day, time, subject, teacher, room.
- [ ] **Add routine period**: add period with class, subject, teacher, days, times, room; overlap/tiffin error message is shown when returned.
- [ ] **Edit routine period**: tap a period; edit and save; no delete control.
- [ ] **Classes/batches list**: list loads with assigned subjects.
- [ ] **Add class/batch**: create class with name/numeric value; immediately offers assigning existing subjects and setting monthly fee.
- [ ] **Assign subjects**: select existing subjects for the new class; save; list refreshes.
- [ ] **Postponed setup hidden**: no add/edit for subjects, sessions, existing class rename, or existing monthly fee amount.

## 9. Communication and question bank

- [ ] **Send notice**: enter title/message; choose audience (everyone/teachers/parents/class/selected people) and channel (push/SMS/both); validation works; send succeeds.
- [ ] **Sent history**: list loads sent notices with audience/channel and load more.
- [ ] **Received notifications**: covered in section 1; verify mark-read/delete/error handling.
- [ ] **Admin questions**: list loads, search/filter by class/subject/exam/type/difficulty, open detail; read-only (no create/edit/delete).
- [ ] **Question papers hidden**: no question paper create/view/share entries.

## 10. Teacher app additions

- [ ] **QR scan**: home shows QR attendance when Smart attendance plan is enabled; scan marks student; today's scans and My scans toggle work; 403 shows server message.
- [ ] **QR camera scan and sounds**: **Scan with camera** scans a student ID-card QR code and shows the result over the camera. Manual entry still works. A newly marked scan plays the success sound; already marked, invalid, refused, and failed scans, including 403, play the error sound.
- [ ] **My leave**: home shows My leave when Leave management plan is enabled; types with used/remaining days show; apply leave; pending status appears; cancel pending works.
- [ ] **Question bank with teacher session**: open Question bank from teacher home; it loads using existing teacher login without asking for a second `/teacher/auth` sign-in or 30-minute session modal.
- [ ] **Server sign out**: sign out calls teacher logout and clears local session.
- [ ] **Attendance statuses**: class attendance shows Present, Absent, Late, Leave, Excused; save and reload; history shows translated statuses.
- [ ] **Diary attachment**: teacher diary list/detail shows Open attachment when `attachment_url` is present; opens externally or shows a clear failure message.

## 11. Parent app additions

- [ ] **Child leave**: parent home shows Child leave when plan enabled; select child, dates, reason; apply; status shows; cancel pending works.
- [ ] **Semester/annual results**: when `/v1/student/result` returns semester and/or annual data, result screen shows those sections.
- [ ] **Server sign out**: sign out calls parent logout and clears local session.
- [ ] **Parent diary attachment**: diary entry shows Open attachment when `attachment_url` is present; opens externally or shows failure message.
- [ ] **Translated attendance statuses**: Present, Absent, Late, Leave, and Excused display translated labels (no raw status for Leave/Excused).
- [ ] **Teacher directory 403**: if `GET /v1/teachers` returns 403 for parent, teacher directory entries disappear from Home and Profile; when 200, they show.
- [ ] **Parent online exams absent**: no parent online exam entry points are present.

## 12. Hidden / postponed scope checks

- [ ] **AdminV1Flags off**: confirm the following are hidden in UI: fee type add/edit, class fee add/edit, other-fee receipt edit, admission edit, teacher leave entry, leave balances.
- [ ] **Website-only admin items absent**: staff access/roles, school profile edit/logo, subjects/sessions add/edit, bulk student import, admin book list, admin diary posting, QR sheet sharing, receipt designer, grade systems, promotion, expense/leave type setup, fee type deletion.
- [ ] **Postponed admin items absent**: online exams, question papers, marksheets/annual marksheets, admit cards, transfer certificate register/edit/cancel, teacher/employee add/edit, exam routine add/edit, admin semester/annual results, post-publish/post-routine message offers.
- [ ] **No permanent delete actions** for students, parents, teachers, employees, classes, subjects, sessions, fees, admissions, results, or certificates.
