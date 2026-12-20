# App implementation plan: admin, teacher, and parent

**Product:** Pathshala Bondhu  
**Date:** 20 December 2026  
**Sources:** `API.md` (teacher, parent, shared, and 289 admin endpoints), `FEATURE_GAP_COMPARISON.md`, the current Flutter app in `lib/`, screenshots of a similar competitor admin app, and public feature pages of Bangladesh school and coaching-center products.

The competitor screenshots are a reference for which admin features are useful. Navigation, colors, and layout follow the current Pathshala Bondhu app.

This file is the final scope. The admin app should let a school admin, an accountant, a staff member with access, and a coaching-center owner handle daily work from a phone. Setup screens that are used rarely, layout designers, and actions that can damage a whole class stay on the website.

Every feature in this plan uses an endpoint that already exists in `API.md`. Implementation does not depend on new backend endpoints.

Every screen added from this plan, for admin, teacher, and parent, must follow the current design pattern of the app: the color tokens in `lib/shared/utils/app_colors.dart`, the theme in `lib/app/theme/`, and the layout of the existing shared widgets and screens. The design guide is in [section 11](#11-design-guide-for-implementation).

The same app serves schools and coaching centers. A coaching center uses a class as a batch, so class labels in the admin app read **Class / Batch**.

---

## Recheck on 20 December 2026

The plan was checked again against `API.md`, the Flutter screens, and how Bangladesh coaching centers run batches, fees, attendance, and model tests.

### Corrections

| Earlier plan | Correction |
|---|---|
| Two admission actions, **Admit student** and **Admission with fees** | Use one **Admission** flow. Fee lines are optional. Save through `POST /students` when there is no admission fee, and through `POST /admissions` when fee lines are collected. `POST /admissions` requires at least one fee item. |
| Attendance was only inside **More** | Attendance is daily work. Keep a shortcut on Home and place **Attendance** first in the module list on Home. |
| Admin navigation used five bottom tabs: Home, Students, Fees, Notices, and More | Use four bottom tabs, matching the current parent and teacher shells: **Home**, **Students**, **Fees**, and **Profile**. Open notices from the notification button on Home and from the **Send notice** shortcut. |
| Parent teacher directory was kept despite the documented `403` | `API.md` says `GET /v1/teachers` is not for parent tokens and returns `403`. If a parent request receives `403`, hide the parent teacher directory entries. |
| Staff access was described as available only to the school admin | `API.md` allows the admin and staff with **Admin only**. |
| Teacher diary attachment was described as an image upload | The teacher diary attachment accepts `pdf`, `doc`, `docx`, `xls`, and `xlsx`, up to 5 MB. |
| `access` was described as empty for the admin and the accountant | `API.md` says `access` is `null` for the admin and the accountant. |
| Printable pages included transfer certificates and attendance lists as HTML | `GET /transfer-certificates/{certificate}` returns print data. Attendance reports have no printable endpoint. Show those records from the returned data. |
| Dues list described as filtered by the API on class, student, month, and year | `GET /monthly-fees/unpaid` documents no query parameters. Load the list and filter it in the app. |
| Printable HTML would open in an in-app preview | The app has no WebView or PDF package. `url_launcher` is available, but a page that requires the login token may fail in an external browser. In-app preview and sharing of the HTML page need an approved package. Until then, show the record on a normal app screen from the JSON data of the related detail endpoint, and show transfer-certificate print data directly. |
| Class routine and exam routine were view-only | Coaching centers change batch times often and schedule model tests. Allow adding and editing routine periods and model-test schedules on the phone. |
| Question papers and admin diary entries were view-only | Coaching centers prepare model-test papers and post homework or notes from the office. Allow creating a question paper from existing questions, and allow the admin to post or edit a diary entry. |
| QR card printing stayed on the website | Coaching centers issue QR ID cards. Allow viewing and sharing the printable card sheet of a class/batch. Card design stays on the website. |
| Fee-type setup stayed on the website | Coaching centers charge model-test, notes, and exam fees. Allow adding and editing a fee type. |

### Added for coaching centers, using existing endpoints

| Added feature | Existing endpoint |
|---|---|
| Move a student to another class/batch from the student profile | `PUT /v1/admin/students/{student}` accepts `class_id` |
| Collect several unpaid months for one student in one visit | `POST /v1/admin/monthly-fees`, one request for each month |
| Record cash, bKash, or Nagad with the payment | `POST /v1/admin/monthly-fees` accepts `notes` |
| After attendance is saved, offer to message guardians of absent students | `POST /v1/admin/notifications/send`, with `delivery_channel` of `push`, `sms`, or `both` |
| After results are published, offer to message the class/batch | `POST /v1/admin/notifications/send` |
| After a routine change, offer to message the class/batch | `POST /v1/admin/notifications/send` |
| Call or message the guardian from the student profile, when the student or parent response includes the guardian's phone | `GET /v1/admin/students/{student}` and `GET /v1/admin/parents/{parent}` |
| Share newly generated login details immediately after admission | `POST /v1/admin/students` returns `credentials` once |
| Share a student's monthly fee history | `GET /v1/admin/monthly-fees/student-report` |
| See which staff have app access, assign an existing role, and remove access | `/v1/admin/staff-accounts` and `GET /v1/admin/staff-roles` |
| Add and edit batch routine periods and model-test schedules | `/v1/admin/routines/class` and `/v1/admin/routines/exam` |
| Create a question paper from existing questions | `POST /v1/admin/question-papers` |
| Post or edit a diary entry as admin | `POST /v1/admin/diaries`, `PUT /v1/admin/diaries/{diary}` |
| Share the QR card sheet of a class/batch | `GET /v1/admin/smart-attendance/cards/print` |
| Add and edit fee types | `POST /v1/admin/fee-types`, `PUT /v1/admin/fee-types/{fee_type}` |

### Added for teachers and parents, using existing endpoints

| Added feature | Existing endpoint |
|---|---|
| Teacher attendance can use Late, Leave, and Excused. The current screen offers only Present and Absent. | `POST /v1/teacher/attendance` accepts `present`, `absent`, `late`, `leave`, and `excused` |
| Diary attachments can be opened, and a teacher can attach a supported document once document selection is available. The current diary screens do not upload or show attachments. | `POST /v1/teacher/diaries` and `PUT /v1/teacher/diaries/{id}` accept `attachment` as `pdf`, `doc`, `docx`, `xls`, or `xlsx`. The parent diary model reads `attachment_url` when `GET /v1/student/diaries` includes it. |
| Parent attendance can show Leave in the selected language. The current screen shows the raw value. | `GET /v1/student/attendance` |

Details are in the sections below.

---

## 1. Decision in short

### Admin: implement

| Group | Features |
|---|---|
| Access | Admin, accountant, and staff login; profile; password; push token; sign out; menus limited by plan and staff permissions |
| Home | Dashboard with students, attendance, fee collection, income, expense, dues, pending leave, and recent admissions |
| Students | Search and list; profile; one admission flow with optional fee lines and receipt; bulk add by typed rows; edit student; move student to another class/batch; call guardian; parent directory and contact |
| Teachers and staff | Teacher directory and accounts; employee directory; mark teacher attendance; salary as an expense; see staff with access and remove access |
| Attendance | Mark and correct student attendance; monthly student and teacher reports; absence message to guardians; QR scan; view a student's QR card; share the class/batch QR card sheet; reset a lost QR code |
| Leave | Pending requests; approve, reject, cancel; enter leave for a student or teacher; view balances |
| Fees and money | Collect monthly tuition, including several months; unpaid dues; collect other fees; fee types; receipts to view and share; payment history; class and student fee reports; class monthly fee amount; income list; expenses |
| Exams and results | Exam names; marks entry; ranked results and merit position; student result; publish and unpublish; result message to guardians; semester and annual results; marksheet to view and share; model-test and exam routine, including edits; admit cards to view and share |
| Coaching and teaching | Online exam list, create, publish, attempts, and reset; question bank; create, view, and share question papers; class diary overview and posting; class/batch routine, including edits |
| Communication | Send push, SMS, or both; sent history; received notifications |
| Documents | Transfer certificate list, issue, view and share, and cancel |
| Academic basics | View, add, and edit classes/batches, subjects, and academic sessions |
| Institution | View and edit school name, contact, address, and logo |

### Admin: keep on the website

Invoice and receipt designer, QR card design, transfer-certificate wording, admit-card wording, school media gallery, grade systems and grade ranges, semester weights, student promotion, staff-role creation and the permission matrix, leave-type setup, expense-type setup, routine hours and tiffin settings, book-list editing, question authoring with the rich editor, CSV file import, and permanent deletion of students, classes, teachers, and parents.

### Teacher: add

QR card scanning, leave applications, question-bank access with the existing teacher login, Late, Leave, and Excused on student attendance, and opening diary attachments.

### Parent: add

Leave application for a child, online exams, semester or annual results when the result response includes them, opening a diary attachment when the response includes one, and a translated Leave status on attendance.

---

## 2. Who signs in to the admin side

`POST /v1/admin/login` accepts the school admin, the accountant, and staff who were given access. Add **Admin** as a third choice on the existing login screen, next to Parent and Teacher. Accountants and staff use that same Admin choice with their email and password.

After login, call `GET /v1/admin/me`.

- `features` lists what the school's plan includes. Hide a module when its plan feature is absent. If a call returns `403` because of the plan, show the server message.
- `menu` is the website sidebar for this user, with `api_path` for each item. `API.md` says to build the app's home screen from it. Use it for the module list on Home, so the list matches what this user may open.
- `access` is `null` for the admin and the accountant. For staff it contains the role, module permissions for view, create, edit, and delete, `see_finance`, and denied routes.
- Hide create, edit, and delete buttons that the staff role does not allow.
- Hide money amounts when `see_finance` is false.
- An accountant sees the dashboard and the finance modules that the API allows for the accountant: expenses, income, fee collection, and monthly fees.

A teacher who has staff access can sign in through Admin login and see only the modules that role allows. A teacher without staff access stays in the teacher app.

Register the push token with `POST /v1/admin/device-token`. That endpoint lists Admin and Accountant as allowed callers. If a staff account receives `403`, continue without registering the token and report the limitation. On sign out, call `POST /v1/admin/logout`, then clear local session data.

---

## 3. What competitor admin apps offer

The attached screenshots are from a similar competitor admin app. Its side menu contains Students, Admission, Attendance, Fee Collection, Leave Application, Notice & Uploads, Study Activity, Academic Calendar, Discipline, Marks Entry, Accounting, Gate Pass, OMR Sheet Scanner, and HRM & Payroll. Its bottom tabs are Dashboard, Accounting, Notice, and Settings. Its dashboard shows income, expense, today's and monthly fee collection, SMS balance, today's student and employee attendance, leave applications, fundraising, and active students by gender. Its settings include attendance location, payslip, online admission, SMS, and school weekend. Its notice screen lists notices by audience and allows adding a notice.

Use those screenshots to check feature coverage. Keep Pathshala Bondhu's own four-tab navigation, ending with **Profile**, and the layout in section 11.

Public pages describe these admin mobile features:

| Product | Admin features advertised for mobile or daily use |
|---|---|
| [Edufy](https://edufy.com.bd/) | Fee collection and receipts, student and teacher attendance, leave approval, exam scheduling, student records, ID cards, transfer certificates, staff roles, income and expense, SMS and in-app alerts |
| [School Management BD](https://schoolmanagementbd.com/mobile-app) | Dashboard of students, staff, collection and dues; fee collection; income and expenses; class attendance; staff attendance; student directory; leave approval; notices; admissions; cash book and payroll |
| [Shikkhabari](https://shikkhabari.com/) | Students and batches, Excel upload, fees and defaulter list, QR attendance, absence SMS, bulk SMS by batch, exams, merit lists, marksheets |
| [Softech BD coaching software](https://www.softech.com.bd/software/coaching-centre) | Batch admission, monthly fees and dues, receipts, batch attendance, exams and results, SMS, teacher payments, batch schedules, income and dues reports |
| [Avigo Education](https://avigoeducation.com/) | Unpaid-fee list and reminders, QR or manual attendance, admissions, batches and routines, SMS, exams and results, notices by batch |
| [CampusQ](https://campusqbd.com/features) | Enrollment, collection, attendance, batches, fees, expenses, teacher attendance and payroll, SMS, results |
| [Batchly](https://getbatchly.com/) | Owner and office staff use the app for admissions, fees, expenses, staff, and reports |
| [Walletmix EduErp](https://eduerp.walletmix.com/) | Principal view of attendance, fee collection, expenses, result publication, and leave requests |
| [Biddyakosh](https://biddyakosh.com/) | Schools and coaching centers, QR attendance, fee collection, results, leave, and admin, teacher, and guardian apps |

The common mobile admin set is:

1. A dashboard of attendance, collection, and dues.
2. Student list and admission.
3. Fee collection, dues, and receipts.
4. Student and staff attendance.
5. Leave approval.
6. Notices and SMS.
7. Marks entry and result publication.
8. Income and expenses.
9. Staff records.

Coaching-center products put extra weight on batches, monthly fees, overdue lists, reminders, QR attendance, model tests, and teacher payments.

### How Bangladesh coaching centers work

Public descriptions from [Novoro](https://novorobd.com/solutions/coaching-centres), [Skolijo](https://skolijo.com/en/for/coaching-centers), [Scholina](https://scholina.com/solutions/coaching), [Edura](https://edurabd.com/for/coaching-centers), [BDEducationManager](https://bdeducationmanager.com/coaching-center-management-software), [LearnestBD](https://learnestbd.com/bn), [Hikmah Software](https://hikmahsoftware.com/coaching-management-software), and [Softech BD](https://www.softech.com.bd/software/coaching-centre) describe the same daily pattern:

- Students join a **batch** organized by course, subject, or target exam, such as SSC 2027, HSC Science, or university admission. Morning, afternoon, and evening batches of the same course run separately.
- The center is busiest in the evening. The front desk handles admission, fee payment, and guardian calls while batches change every hour.
- Students move from one batch to another during the year. The change updates the student's batch, and attendance, fees, and results continue.
- Attendance is taken by batch. Guardians expect to hear the same day when a student is absent.
- Fees are monthly tuition, often called বেতন, plus admission, model-test, and notes fees. Payment arrives as cash, bKash, or Nagad. The office needs the list of students who have not paid, receipts, discounts, and reminders.
- Weekly tests and model tests are frequent. Marks become a merit list, and guardians expect the result soon after.
- Batch routines change, and guardians and teachers need to hear about the change.
- Teachers are paid a monthly salary or an honorarium.
- Model-test admit cards and QR ID cards are used at the center.

Pathshala Bondhu represents a batch as a class. The API has no separate shift or section setup, although student attendance accepts an optional `section_id`. Name morning and evening batches as separate classes, for example "SSC 2027 Morning" and "SSC 2027 Evening".

Coaching-center work that the existing API supports is included above: batches as classes, monthly fees and dues, fee notes, other fee types, attendance, SMS and push notices, model tests, merit lists, admit cards, routines, teacher salary expenses, and QR cards.

Competitor features that are absent from `API.md` are outside this implementation: OMR scanning, study activity, discipline, gate pass, fundraising, branch reports, fee packages, and online fee payment by parents. The existing monthly fee request records payment status as `pending`, `paid`, or `cancelled`, and the payment method can be written in `notes`. Absence, result, and routine messages are sent with the existing notification endpoint. The admin app can list staff who have access, assign an existing role, and remove access. Creating roles and editing the permission matrix stay on the website. The app obeys those permissions for every staff user.

---

## 4. Admin navigation

Use four bottom tabs, the same number as the current parent and teacher shells, and end with **Profile** as those shells do:

| Current app | Bottom tabs |
|---|---|
| Parent | Home, Children, Notices, Profile |
| Teacher | Home, Class, Diary, Profile |
| Admin | Home, Students, Fees, Profile |

| Admin tab | Contents |
|---|---|
| Home | Dashboard, alerts for pending leave and unpaid fees, and shortcuts for **Attendance**, **Collect fee**, **Dues**, **Scan QR**, **Admit student**, **Approve leave**, and **Send notice**. Below the shortcuts, show the module list built from `menu` in `GET /v1/admin/me`. Put **Attendance** first in that list, followed by leave, teachers, employees, staff access, notices and SMS, exams and results, online exams, question papers, routines, diary, admit cards, classes and subjects, and sessions. |
| Students | Student list, admission, bulk add, parents, and transfer certificates |
| Fees | Monthly collection, dues, other fees, receipts, income, and expenses |
| Profile | Account, password, language, theme, settings, school profile, and sign out, arranged like the current profile screen |

The notification button in the Home header opens received notifications, as it does on the current teacher and parent home screens, when the admin token can use the shared notification endpoints. Section 5.1 describes the fallback when that request returns `403`. **Send notice** opens the form for sending a push notification, an SMS, or both, and sent history is available from that notices screen.

Use the existing `AppBottomNav`. Show a tab or a Home module only when the plan and the user's permissions allow it. If the Students or Fees tab is unavailable to a staff user or an accountant, hide that tab. Put search at the top of Students, Fees, and the teacher list.

The current app has no side drawer. Keep module navigation on Home instead of adding a drawer.

Actions that create login details, such as admitting a student or adding a teacher, show the returned credentials once, with a copy and share action.

`API.md` marks these endpoints as returning a printable HTML page: admission receipt, CSV import preview, QR ID cards, admit cards, questions, marksheet, annual marksheet, exam routine, book list, class routine, expenses list, fee receipt, receipt preview, receipt template preview, monthly fees list, and monthly fee receipt. The current dependencies do not include a WebView or PDF package. Until a viewer package is approved, show the same record on a normal app screen using the JSON from its detail or list endpoint. Add in-app preview, share, and print of the HTML page after that package is approved. Where this plan says to view or share a receipt, marksheet, card, or routine, follow this rule.

`GET /transfer-certificates/{certificate}` is documented as print data, so display the certificate from that data. `GET /question-papers/{id}` is called printable, and its response format is not stated; display the returned paper data unless the response is HTML. Student and teacher monthly attendance reports return report data for display in the app. The API has no printable endpoint for attendance lists.

---

## 5. Admin features to implement

Endpoints below are under `/v1/admin` unless written in full. The `.../create` and `.../{id}/edit` endpoints supply form options and current values. Use them inside the matching form. They are support calls, and they do not need their own screens.

### 5.1 Sign in, account, and school

| Screen | What the user can do | Endpoints |
|---|---|---|
| Login | Sign in with email and password | `POST /login`, `POST /device-token` |
| Session | Load profile, school, plan features, menu, and permissions | `GET /me` |
| My profile | View and edit name and email; change password | `GET /profile`, `PATCH /profile`, `PUT /password` |
| Sign out | Revoke the token | `POST /logout` |
| School profile | View and edit name, email, phone, address, district, upazila, and logo | `GET /school/profile`, `PUT /school/profile`, `GET /zilas`, `GET /upazilas-by-zila` |
| Notifications received | Inbox, unread count, mark read, delete, when the admin token can use these endpoints | Shared `/v1/notifications...` |

`API.md` lists `/v1/notifications...` under "Shared by every app". The login table also says the admin app uses "`/v1/admin/...` only". Use the shared inbox for the admin only if the admin token receives a successful response. If it returns `403`, hide the received-notification inbox, and let the Home notification button open sent history when the user may view `GET /notifications/history`. Sending notices and sent history use the admin endpoints in section 5.13.

Leave `plan_id` and `plan_expires_at` unchanged when saving the school profile. Plan changes belong to the platform. To change the logo, send `multipart/form-data` with `POST` and `_method=PUT`, as `API.md` describes for `PUT /school/profile`.

`GET /profile`, `PATCH /profile`, and `PUT /password` allow the admin, the accountant, and staff with **Admin only**. If another staff account receives `403`, keep those profile actions hidden and leave language, theme, and sign out available on Profile.

### 5.2 Dashboard

`GET /dashboard` supplies counts, the income and expense trend, the fee collection summary, and recent sign-ups. It allows the admin, the accountant, and staff with **Admin only**. If another staff account receives `403`, the Home tab shows that user's module list from `menu`, with shortcuts for the modules the user may open.

Show:

- Active students and teachers.
- Today's student attendance and teacher attendance, when the dashboard response includes them. Otherwise load them from `GET /student-attendance` and `GET /teacher-attendance` for today, when the user may view those records.
- Fees collected today and this month.
- Unpaid monthly fees, linked to the dues list.
- Income and expense for the month.
- Pending leave requests, linked to leave approval.
- Recent admissions.

Add shortcuts for **Collect fee**, **Dues**, **Attendance**, **Scan QR**, **Admit student**, **Approve leave**, and **Send notice**.

Load pending leave from `GET /leaves?status=pending` and dues from `GET /monthly-fees/unpaid` when the dashboard response does not include those counts.

### 5.3 Students and admission

| Screen | What the user can do | Endpoints |
|---|---|---|
| Student list | Search with the `search` query; filter by class/batch and by current or left | `GET /students` |
| Student profile | Show the student details returned by the API, including photo, ID, class/batch, roll, session, gender, and date of birth when present. Show the linked parent and phone when the response includes them, and offer a call action when a phone number is available. Open the student's fee history, and show shortcuts to attendance, fees, results, leave, and transfer certificate | `GET /students/{student}`, `GET /parents/{parent}` when a parent is linked, `GET /monthly-fees/student-report` |
| Admission | One form for a new or existing student, with an existing or new parent. Add admission fee lines only when money is collected. Show generated student and parent credentials once, with copy and share. View the admission list and share the admission receipt | `POST /students`, `GET /students/create`, `GET /students/search-parents`, `GET /admissions`, `POST /admissions`, `GET /admissions/create`, `GET /admissions/{admission}`, `GET /admissions/{admission}/print` |
| Edit student | Correct name, class/batch, roll, session, photo, gender, and date of birth. Changing the class/batch moves the student to another batch | `PUT /students/{student}`, `GET /students/{student}/edit` |
| Bulk add | Choose session and class/batch, type up to 200 rows with name, roll, gender, father name, and parent phone, review checked rows, then import selected rows | `POST /students/import/grid`, `GET /students/import`, `POST /students/import`, `DELETE /students/import` |
| Edit admission | Correct admission date, fee lines, and notes | `PUT /admissions/{admission}`, `GET /admissions/{admission}/edit` |

The admission form uses `POST /students` when no fee line is entered, because that call returns the new login credentials. It uses `POST /admissions` when at least one fee line is entered. The admission endpoint documentation does not say whether its response includes credentials for a newly created student. Check that response during implementation, and show the credentials when they are returned. For a sibling, search the existing parent by name or phone and link that parent.

Bulk add uses typed rows because that flow fits a phone and needs no file picker. The CSV upload, CSV template, and CSV preview stay on the website:

- `POST /students/import/preview`
- `GET /students/import/template`

The API documents the CSV preview response as a printable HTML page, which is awkward to review on a phone.

Student deletion (`DELETE /students/{student}`) and admission deletion (`DELETE /admissions/{admission}`) stay on the website.

### 5.4 Parents

| Screen | What the user can do | Endpoints |
|---|---|---|
| Parent list | List parents, and filter the loaded list in the app by name, parent ID, or phone | `GET /parents` |
| Parent profile | Contact details, linked children, call the parent, show parent ID | `GET /parents/{parent}` |
| Add or edit parent | Create a parent login or correct contact details and password | `POST /parents`, `GET /parents/create`, `PUT /parents/{parent}`, `GET /parents/{parent}/edit` |

Parent deletion stays on the website. Hide this module when the plan lacks Parent management.

### 5.5 Transfer certificates

| Screen | What the user can do | Endpoints |
|---|---|---|
| TC register | List issued and cancelled certificates | `GET /transfer-certificates` |
| Issue TC | Choose the student, fill the prefilled certificate, show the dues warning, and require confirmation before issuing when fees are due | `GET /transfer-certificates/create`, `POST /transfer-certificates` |
| View TC | View and share the certificate | `GET /transfer-certificates/{certificate}` |
| Correct or cancel | Edit certificate details, or cancel with a reason | `PUT /transfer-certificates/{certificate}`, `GET /transfer-certificates/{certificate}/edit`, `POST /transfer-certificates/{certificate}/cancel` |

Certificate wording and signatures stay on the website: `GET /transfer-certificates/settings` and `PUT /transfer-certificates/settings`.

Schools issue transfer certificates. Coaching centers can use the same action to record that a student has left, because `API.md` says issuing a transfer certificate marks the student as left on `leaving_date`. If the student still owes fees, the call is refused unless `accept_dues` is true, so require confirmation before sending `accept_dues: true`. Label the action **Student left / Transfer certificate**, so it is clear for both schools and coaching centers. The student list can show students who have left with the `status=left` filter.

### 5.6 Promotion

Keep promotion on the website. It moves a whole class into another class and session based on exam rank.

- `GET /classes/{class}/promote`
- `POST /classes/{class}/promote`

### 5.7 Teachers and employees

| Screen | What the user can do | Endpoints |
|---|---|---|
| Teachers | List, search, view profile and contact | `GET /teachers`, `GET /teachers/{teacher}` |
| Add or edit teacher | Create the teacher-app login, show credentials once, edit details and photo, reset password | `POST /teachers`, `GET /teachers/create`, `PUT /teachers/{teacher}`, `GET /teachers/{teacher}/edit` |
| Employees | List office and support staff with designation, phone, joining date, and salary | `GET /employees`, `GET /employees/{employee}` |
| Add or edit employee | Add staff, update details, record the date they left | `POST /employees`, `GET /employees/create`, `PUT /employees/{employee}`, `GET /employees/{employee}/edit` |
| Pay salary | Record Teacher Salary against a teacher or Staff Salary against an employee from the expense form | `POST /expenses` |

Teacher and employee deletion stays on the website.

### 5.8 Staff access

The app reads staff permissions from `GET /me` and limits the screens accordingly.

| Screen | What the user can do | Endpoints |
|---|---|---|
| Staff with access | See employees and teachers who can sign in to the admin app, and their role | `GET /staff-accounts` |
| Give access | Give an existing employee or teacher an existing role | `GET /staff-accounts/create`, `POST /staff-accounts` |
| Change or remove access | Change the assigned role, or remove access when the person leaves. Removal signs them out | `PUT /staff-accounts/{staff_account}`, `GET /staff-accounts/{staff_account}/edit`, `DELETE /staff-accounts/{staff_account}` |
| Roles | See the roles and the modules each role opens | `GET /staff-roles` |

`API.md` allows the school admin and staff with **Admin only** to manage staff access. Show this module to those users when the plan includes Staff access control. Creating roles and editing the permission matrix stay on the website: create, update, and delete under `/staff-roles`. Confirm before removing access.

### 5.9 Attendance

| Screen | What the user can do | Endpoints |
|---|---|---|
| Student attendance | Choose class/batch and date. Start with everyone present, then tap students who are absent, late, or on leave. Add remarks and save the sheet. After saving, offer **Notify absent students' guardians** | `GET /student-attendance/create`, `POST /student-attendance`, `POST /notifications/send` |
| Attendance records | See saved records and correct one student's status | `GET /student-attendance`, `PUT /student-attendance/{attendance}`, `GET /student-attendance/{attendance}/edit` |
| Student monthly report | Monthly attendance by class/batch | `GET /student-attendance/report/monthly` |
| Teacher attendance | Mark the day's teacher attendance with check-in, check-out, and status; correct a record | `GET /teacher-attendance`, `GET /teacher-attendance/create`, `POST /teacher-attendance`, `PUT /teacher-attendance/{attendance}`, `GET /teacher-attendance/{attendance}/edit` |
| Teacher monthly report | Monthly teacher attendance | `GET /teacher-attendance/report/monthly` |
| QR scan | Scan or enter a student card code and mark the student present; show marked, already marked, invalid, or refused | `POST /smart-attendance/scan` |
| QR cards | View the QR cards of a class/batch; view and share the printable card sheet; reset the code of a lost card after confirmation | `GET /smart-attendance/cards`, `GET /smart-attendance/cards/print`, `POST /smart-attendance/cards/{student}/reset-qr` |

The attendance request accepts an optional `section_id`. Send it when the attendance sheet returns sections.

A handheld scanner types the code into a text field, so QR entry works with the packages already in the app. Camera scanning needs a scanner package. Add that package only after approval, because the project rule says new libraries need permission.

Deleting individual attendance records stays on the website. Correcting the status covers the mobile need.

QR card design stays on the website:

- `GET /smart-attendance/design`
- `POST /smart-attendance/design`

The absence message opens the notice form with the absent students selected as individual recipients and a prepared message. Individual sending uses `user_ids`. Use the user IDs returned for those students. If the attendance response does not include a user ID that the notice API accepts, send the message to the class/batch and name the absent students in the text. The API does not send this message automatically.

### 5.10 Leave

| Screen | What the user can do | Endpoints |
|---|---|---|
| Leave requests | Filter by pending, approved, rejected, and by student or teacher | `GET /leaves` |
| Decision | Approve, reject, or cancel, with an optional note | `POST /leaves/{leave}/decide` |
| Enter leave | Record leave for a student or teacher, and approve it immediately when appropriate | `GET /leaves/create`, `POST /leaves` |
| Balances | See leave used and remaining | `GET /leaves/balances` |
| Leave types | Read the types for the leave form | `GET /leaves/types` |

Adding, editing, and deleting leave types stays on the website. Put the pending count on the Home tab, because approval is a daily task for both schools and coaching centers.

### 5.11 Fees

| Screen | What the user can do | Endpoints |
|---|---|---|
| Collect monthly fee | Choose student, month, and year; apply discount; mark paid; record paid date. Let the user select several unpaid months and save one monthly-fee record for each month. Record Cash, bKash, or Nagad in the note | `GET /monthly-fees/create`, `GET /monthly-fee-amounts/get-amount`, `GET /students-by-class`, `POST /monthly-fees` |
| Dues | List unpaid monthly fees and filter in the app by class/batch, student, month, and year; open collection from a due row; call the guardian | `GET /monthly-fees/unpaid` |
| Monthly payments | List, filter, view, and correct a payment | `GET /monthly-fees`, `GET /monthly-fees/{monthly_fee}`, `PUT /monthly-fees/{monthly_fee}`, `GET /monthly-fees/{monthly_fee}/edit` |
| Monthly receipt | View and share the receipt | `GET /monthly-fees/{monthlyFee}/pdf` |
| Fee reports | Class report and student report for a year; share the monthly fee list | `GET /monthly-fees/class-report`, `GET /monthly-fees/student-report`, `GET /monthly-fees/pdf` |
| Other fees | Collect one or more fee types from a student | `GET /fee-collections/create`, `GET /fee-collections/get-students`, `POST /fee-collections` |
| Other-fee receipts | List income records, view a receipt, correct its lines, and share it | `GET /finances`, `GET /finances/{finance}`, `PUT /finances/{finance}`, `GET /finances/{finance}/edit`, `GET /finances/pdf`, `GET /finances/preview` |
| Monthly fee per class | View and change the tuition amount of a class/batch | `GET /monthly-fee-amounts`, `POST /monthly-fee-amounts`, `GET /monthly-fee-amounts/{monthly_fee_amount}`, `PUT /monthly-fee-amounts/{monthly_fee_amount}`, `GET /monthly-fee-amounts/create`, `GET /monthly-fee-amounts/{monthly_fee_amount}/edit` |
| Fee types | List fee types, and add or edit a type such as Model Test Fee or Notes Fee | `GET /fee-types`, `POST /fee-types`, `GET /fee-types/create`, `PUT /fee-types/{fee_type}`, `GET /fee-types/{fee_type}/edit` |

From the dues list, offer **Send reminder**. It opens the notice form with the selected class or the guardians of the unpaid students, and with a prepared fee-reminder message. Sending uses `POST /notifications/send`.

After a payment is saved, show **View receipt** and **Share receipt**.

Deleting payments and receipts stays on the website:

- `DELETE /monthly-fees/{monthly_fee}`
- `DELETE /finances/{finance}`
- `DELETE /monthly-fee-amounts/{monthly_fee_amount}`

Fee-type deletion and receipt template selection stay on the website:

- `DELETE /fee-types/{fee_type}`
- `/invoice-customizer`
- `/invoice-customizer/preview/{style}`
- `/invoice-customizer/select`

### 5.12 Expenses and income

| Screen | What the user can do | Endpoints |
|---|---|---|
| Accounting | Switch between Income and Expense, with month and year filters and totals | `GET /finances`, `GET /expenses` |
| Expenses | Add, view, and edit an expense; record teacher salary and staff salary | `GET /expenses`, `POST /expenses`, `GET /expenses/create`, `PUT /expenses/{expense}`, `GET /expenses/{expense}/edit`, `GET /expenses/pdf` |
| Expense types | Read types for the expense form | `GET /expense-types` |

Place Accounting inside the Fees tab as **Income & expenses**, so money stays in one place.

Expense deletion and expense-type management stay on the website.

### 5.13 Notices and SMS

| Screen | What the user can do | Endpoints |
|---|---|---|
| Send | Write title and message; choose everyone, teachers, students' parents, one class/batch, or selected people; choose push, SMS, or both | `GET /notifications`, `GET /notifications/get-students`, `GET /notifications/get-teachers`, `POST /notifications/send` |
| Sent history | See previously sent notices and their audience and channel | `GET /notifications/history` |

This is the mobile way to announce holidays, class changes, fee reminders, absence, and results. Coaching centers rely on batch messages and due reminders.

### 5.14 Exams and results

The result-system upgrade added semester exams and annual results. Include those views.

| Screen | What the user can do | Endpoints |
|---|---|---|
| Exams | List exams and add or rename an exam, including its semester | `GET /exams`, `POST /exams`, `PUT /exams/{exam}`, `GET /academic/exams`, `POST /academic/exams`, `PUT /academic/exams/{exam}` |
| Marks entry | Choose class/batch and exam; enter one subject's marks for the class, or all subject marks for one student | `GET /results/create`, `POST /results`, `POST /results/store-student`, `PUT /results/{result}` |
| Results | Ranked class result; subject-wise result of one student | `GET /results`, `GET /results/details/{student_id}/{exam_id}` |
| Publish | Publish or unpublish a class, or selected students. After publishing, offer **Notify guardians** for that class/batch | `GET /results/publish-list`, `GET /results/publish-details/{class_id}/{exam_id}`, `POST /results/publish`, `POST /notifications/send` |
| Marksheet | View and share a student's marksheet | `GET /results/marksheet/{student_id}/{exam_id}` |
| Semester and annual results | View combined semester results of a class and share a student's annual marksheet | `GET /results/semesters`, `GET /results/semesters/marksheet/{student}`, `GET /academic/semesters` |
| Exam and model-test routine | View and share the routine of a class/batch. Add the schedule for an exam, and change a subject's date, time, or room | `GET /routines/exam`, `GET /routines/exam/pdf`, `GET /routines/exam/create`, `POST /routines/exam`, `PUT /routines/exam/{routine}`, `GET /routines/exam/{routine}/edit` |
| Admit cards | Choose exam and class/batch, optionally include the exam schedule, then view and share the cards | `GET /admit-cards`, `GET /admit-cards/print` |

Use one exam list in the interface. `/exams` and `/academic/exams` overlap; use `/academic/exams` when the exam needs a semester, and use `/exams` for the simple exam list that marks entry uses. Confirm which list the marks-entry form options return before choosing.

Publishing controls what parents see, so ask for confirmation before publishing or unpublishing.

Keep these on the website:

- Grade systems and grade ranges: `/grade-systems`, `/grades`
- Semester names and weights: create, update, and delete under `/academic/semesters`
- Exam deletion
- Result deletion
- Exam routine deletion: `DELETE /routines/exam/{routine}`
- Admit-card wording: `PUT /admit-cards/settings`

The ranked result list is the merit list. Show each student's position from that ranking. Coaching centers use model-test names such as "Model Test 1" as exam names.

### 5.15 Online exams

Online exams matter for coaching centers that run MCQ model tests, and for schools that use the same feature.

| Screen | What the user can do | Endpoints |
|---|---|---|
| Online exams | List drafts, upcoming, live, and ended exams | `GET /online-exams` |
| Create or edit | Title, class/batch, subject, start and end, duration, pass marks, negative marks, result visibility, and questions chosen from the bank | `GET /online-exams/create`, `GET /online-exams/question-options`, `POST /online-exams`, `GET /online-exams/{onlineExam}`, `PUT /online-exams/{onlineExam}`, `GET /online-exams/{onlineExam}/edit` |
| Publish | Publish or unpublish | `POST /online-exams/{onlineExam}/publish` |
| Attempts | See who submitted when the exam details include the attempts; view one student's answers; reset an attempt after confirmation | `GET /online-exams/{onlineExam}`, `GET /online-exams/{onlineExam}/attempts/{attempt}`, `DELETE /online-exams/{onlineExam}/attempts/{attempt}` |
| Share | Share the exam link when the exam details include it | `GET /online-exams/{onlineExam}` |

Online exam deletion stays on the website.

### 5.16 Question bank and question papers

| Screen | What the user can do | Endpoints |
|---|---|---|
| Questions | Browse and filter questions; open one question | `GET /questions`, `GET /questions/exam-details` |
| Question papers | List saved papers; create a paper by choosing existing questions, with title, class/batch, subject, and optional exam; change the title, class/batch, subject, or exam of a saved paper; view and share it. The update request does not list the questions, so changing which questions are in a saved paper stays on the website unless the update accepts them | `GET /question-papers`, `GET /question-papers/list`, `POST /question-papers`, `PUT /question-papers/{id}`, `GET /question-papers/{id}/edit`, `GET /question-papers/{id}` |
| Selected questions | Share selected questions as a printable page | `GET /questions/pdf` |

Teachers already create questions in the teacher app. Writing questions with the rich editor stays on the website for the admin. Question-paper deletion stays on the website.

### 5.17 Classroom

| Screen | What the user can do | Endpoints |
|---|---|---|
| Class diary | See homework and notes posted for each class/batch. Post an entry on behalf of a teacher, edit it, and attach an image with the existing image picker | `GET /diaries`, `GET /diaries/{diary}`, `GET /diaries/create`, `POST /diaries`, `PUT /diaries/{diary}`, `GET /diaries/{diary}/edit` |
| Class / batch routine | View and share the weekly routine. Add a period with subject, teacher, days, time, and room. Change one period. After a change, offer to notify the class/batch | `GET /routines/class`, `GET /routines/class/pdf`, `GET /routines/class/create`, `POST /routines/class`, `PUT /routines/class/{routine}`, `GET /routines/class/{routine}/edit`, `POST /notifications/send` |
| Book list | View a class book list and share it | `GET /book-lists`, `GET /book-lists/pdf` |

The routine API refuses a period that overlaps the tiffin break or another period of the same teacher or class. Show that message.

Diary deletion, routine-period deletion, school hours, tiffin settings, and book-list editing stay on the website.

### 5.18 Classes, subjects, and sessions

Coaching centers open new batches during the year, so basic academic setup belongs in the app.

| Screen | What the user can do | Endpoints |
|---|---|---|
| Classes / batches | List, add, rename, and assign subjects | `GET /classes`, `POST /classes`, `GET /classes/{class}`, `PUT /classes/{class}`, `GET /classes/create`, `GET /classes/{class}/edit` |
| Subjects | List, add, and edit name, code, maximum marks, grade system, and classes | `GET /subjects`, `POST /subjects`, `GET /subjects/{subject}`, `PUT /subjects/{subject}`, `GET /subjects/create`, `GET /subjects/{subject}/edit`, `GET /grade-systems` |
| Sessions | List, add, rename, and mark the current session | `GET /academic-sessions`, `POST /academic-sessions`, `PUT /academic-sessions/{academic_session}`, `GET /academic-sessions/create`, `GET /academic-sessions/{academic_session}/edit` |

Deletion of classes, subjects, and sessions stays on the website.

---

## 6. Admin features kept on the website

| Feature | Reason | Endpoints |
|---|---|---|
| Receipt designer | Layout editing needs a large screen and is done once | `/invoice-customizer...` |
| QR card design | Card style and color are chosen once | `/smart-attendance/design` |
| TC wording and signatures | One-time document setup | `/transfer-certificates/settings` |
| Admit-card wording | One-time document setup | `PUT /admit-cards/settings` |
| School media gallery | Website content | `/school-media...` |
| Grade systems and grades | Grading rules affect every result and change rarely | `/grade-systems...`, `/grades...` |
| Semester weights | Annual-result configuration | create, update, delete `/academic/semesters...` |
| Student promotion | Moves an entire class and is done once a year | `/classes/{class}/promote` |
| Staff-role creation and permission matrix | Permission rules are easier to review on a larger screen | create, update, delete `/staff-roles...` |
| Leave types | Occasional setup | create, update, delete `/leaves/types...` |
| Expense types and fee-type deletion | Occasional setup | create, update, delete `/expense-types...`; `DELETE /fee-types/{fee_type}` |
| School hours and tiffin settings | Occasional setup | `/routines/settings` |
| Book-list editing | Yearly setup | `POST /book-lists` |
| Question writing | Rich editor | write endpoints under `/questions` |
| CSV import | Spreadsheet preparation belongs on a computer; typed bulk add covers the phone | `/students/import/preview`, `/students/import/template` |
| Permanent deletion | Prevents accidental loss of student, parent, teacher, employee, class, payment, and result records | `DELETE` endpoints for those records |

---

## 7. Teacher app

### 7.1 Already implemented

| Feature | Where it appears |
|---|---|
| Login, profile, password | Login and profile screens |
| Home with next class, today's classes, and diary count | Teacher home |
| Student attendance by class and date, with history | Class attendance |
| Own attendance history | My attendance |
| Class routine | My routine |
| Class diary: list, create, view, edit, delete | Diary tab |
| Question bank: list, create, edit, view, duplicate | Question bank, with its own sign-in |
| Parent directory | Teaching tools and profile |
| Teacher directory | Profile |
| Notifications | Notice button |
| Language, theme, settings | Profile |

### 7.2 Missing, and included in this plan

| Feature | Why it belongs in the teacher app | Endpoints |
|---|---|---|
| QR attendance scan | The API allows every teacher to scan any student card of the school. Coaching centers and schools use QR check-in at the door. Show the result, the student, and today's scans. | `POST /v1/teacher/smart-attendance/scan`, `GET /v1/teacher/smart-attendance/today` |
| My leave | Teachers can apply for leave and cancel a pending request. Admins approve these requests, so the request must be possible from the teacher app. Show leave types, used days, remaining days, and application status. | `GET /v1/teacher/leaves`, `POST /v1/teacher/leaves`, `POST /v1/teacher/leaves/{leave}/cancel` |
| Question bank with the teacher login | The question bank currently asks the teacher to sign in again through `/teacher/auth`, and that session lasts 30 minutes. The documented question endpoints use the teacher login. Open the question bank with the session the teacher already has. | `GET`, `POST /v1/questions`, `GET`, `PUT`, `DELETE /v1/questions/{id}`, `GET /v1/classes`, `GET /v1/subjects` |
| Sign out on the server | Logout clears local data. Call the logout endpoint first so the token is revoked. | `POST /v1/teacher/logout` |
| Late, Leave, and Excused attendance | The student attendance screen lets the teacher choose only Present and Absent. The API accepts `present`, `absent`, `late`, `leave`, and `excused`. Add the other statuses so approved leave and late arrival are recorded correctly. | `POST /v1/teacher/attendance` |
| Diary attachment | The teacher diary endpoints accept an attachment of type `pdf`, `doc`, `docx`, `xls`, or `xlsx`, up to 5 MB. The create, details, and list screens do not upload or open an attachment. Let teachers and parents open an attachment when the diary response includes it, using `url_launcher`. Uploading one of the supported document types needs a document picker. `image_picker` selects images, which the teacher diary endpoint does not list. Add a document picker only after approval. | `POST /v1/teacher/diaries`, `PUT /v1/teacher/diaries/{id}`, `GET /v1/student/diaries` |

Hide QR scanning and leave when the plan does not include Smart attendance or Leave management, and show the server message if the call returns `403`.

### 7.3 Teacher use of existing admin endpoints

`API.md` says a teacher token receives `403` on `/v1/admin/...` unless the school admin gave that teacher staff access. A teacher with staff access can sign in through Admin login and use the admin endpoints allowed by that role:

| Feature | Existing endpoint |
|---|---|
| Enter exam or model-test marks | `GET /v1/admin/results/create`, `POST /v1/admin/results`, `POST /v1/admin/results/store-student` |
| View the exam routine | `GET /v1/admin/routines/exam` |
| Send an absence message to guardians | `POST /v1/admin/notifications/send` |

Teachers without staff access use the teacher endpoints in section 2 of `API.md`.

The teacher API also includes `GET /v1/teacher/my-attendance`. The current My attendance screen uses `/v1/teacher-attendance/by-date`. Keep the current screen if it shows the teacher's own history correctly. Switch to `/v1/teacher/my-attendance` if the current endpoint returns other teachers or rejects a normal teacher.

---

## 8. Parent app

### 8.1 Already implemented

| Feature | Where it appears |
|---|---|
| Login with parent ID, profile, password | Login and profile screens |
| Children and switching between children | My children and home |
| Home summary of attendance, unpaid months, and latest result | Parent home |
| Attendance by month | Attendance |
| Monthly fees, paid and due | Fees |
| Exam results with subject marks, grade, and GPA | Results |
| Homework diary | Diary |
| Class routine | Class routine |
| Exam routine | Exam routine |
| Book list | Books |
| Notices | Notices tab |
| Teacher directory | Home and profile |
| Language, theme, settings | Profile |

### 8.2 Missing, and included in this plan

| Feature | Why it belongs in the parent app | Endpoints |
|---|---|---|
| Leave for a child | Parents can apply for a child's leave and cancel a pending request. The admin approves it, and approval marks attendance as leave. Show the status of each request. | `GET /v1/student/leaves`, `POST /v1/student/leaves`, `POST /v1/student/leaves/{leave}/cancel` |
| Online exams | The child takes a published MCQ exam in the parent app. List exams and attempt state, show instructions, start or resume, save each answer, submit, and show the result when it is available. Handle automatic submission when time ends. | `GET /v1/online-exams`, `GET /v1/online-exams/{exam}`, `POST /v1/online-exams/{exam}/start`, `POST /v1/online-exams/{exam}/answer`, `POST /v1/online-exams/{exam}/submit`, `GET /v1/online-exams/{exam}/result` |
| Semester and annual results | The result-system upgrade added semester and annual results. Show them on the result screen when `GET /v1/student/result` returns them. | `GET /v1/student/result` |
| Sign out on the server | Logout clears local data. Call the logout endpoint first so the token is revoked. | `POST /v1/parent/logout` |
| Diary attachment | The parent diary model reads `attachment_url`, and the parent diary screen does not show it. When the diary response includes `attachment_url`, add an action to open the attachment with `url_launcher`. | `GET /v1/student/diaries` |
| Leave status on attendance | The parent attendance screen translates Present, Absent, and Late. Other statuses, including Leave, appear as the raw value. Translate Leave and Excused. | `GET /v1/student/attendance` |

Hide leave and online exams when the plan does not include them.

### 8.3 Parent items to check

- `API.md` says `GET /v1/teachers` returns `403` for parent tokens: "Not for parent tokens (`403`)". The same applies to `GET /v1/parents`. A saved response log in `NEW_API_SHAPE.md` shows `GET /v1/teachers?page=1&per_page=25` returning `200`, but that log does not identify the token used. Follow `API.md`: if the parent request to `GET /v1/teachers` returns `403`, hide the teacher directory from the parent home and profile. Show it only when the parent request succeeds. The teacher app can continue to use the directory.
- Parents see monthly fee status through `GET /v1/student/fees/monthly`.
- The admin can share admit cards from `GET /v1/admin/admit-cards/print`.
- Parent fee payment uses the monthly fee records returned by the existing parent fee endpoint. Online checkout is not part of the parent endpoints in `API.md`.

---

## 9. Build order

### Step 1: admin access and daily office work

1. Admin login, `GET /me`, permissions, plan visibility, profile, password, push token, and sign out.
2. Dashboard.
3. Student list, student profile, one admission flow, batch change, and parent directory.
4. Monthly fee collection, dues, reminder, receipts, and other fees.
5. Student attendance, teacher attendance, and monthly reports.
6. Leave requests and decisions.
7. Send notice or SMS, and sent history.

### Step 2: academics, staff, and documents

1. Marks entry, results, publishing, marksheets, and semester and annual results.
2. Exam list, model-test routine, and admit cards.
3. QR scan and QR card reset.
4. Teachers, employees, and salary expenses.
5. Income and expenses.
6. Bulk student add by typed rows.
7. Transfer certificates.
8. Online exams.
9. Classes/batches, subjects, sessions, and batch routines.
10. Staff access list, granting access, and removing access.
11. Question papers and admin diary entries.

### Step 3: supporting admin views

1. Book list and question list.
2. School profile.
3. Received notifications, when the admin token can use the shared notification endpoints.

### Step 4: teacher and parent gaps

1. Teacher QR scan and today's scans.
2. Teacher leave.
3. Parent leave for a child.
4. Parent online exams.
5. Question bank using the teacher session.
6. Semester and annual results for parents, if returned by the result API.
7. Server-side logout for teacher and parent.
8. Parent teacher directory: hide it when `GET /v1/teachers` returns `403` for the parent token, as `API.md` documents.
9. Teacher attendance statuses: Late, Leave, and Excused.
10. Open diary attachments for teachers and parents when the response includes them.
11. Translated Leave status on parent attendance.

---

## 10. Rules for the admin screens

- Use Bangla and English, and support the existing light and dark themes.
- Show amounts in taka with the ৳ sign.
- Keep forms short. Put optional fields behind **More details**.
- Confirm actions that affect parents or records: publishing results, issuing or cancelling a transfer certificate, resetting a QR code, resetting an online-exam attempt, and approving leave.
- Show generated passwords and IDs once, immediately after creation.
- Use lists with search and filters. Open details on tap, and put the main action in a button at the bottom or a floating button.
- After a related action, such as fee collection, show the receipt on a normal app screen. Offer the printable HTML page for viewing and sharing after a viewer package is approved.
- Keep destructive deletion on the website.
- Follow the existing app design and naming conventions. Add no new package unless it is approved.
- Build every new screen with the color tokens, typography, spacing, and layout described in section 11.

---

## 11. Design guide for implementation

New admin, teacher, and parent screens must look like the screens already in the app. Reuse the existing theme, tokens, and shared widgets. Do not introduce a separate admin visual style, and do not copy colors or layouts from the competitor screenshots.

### 11.1 Sources in the app

| What | File |
|---|---|
| Color tokens | `lib/shared/utils/app_colors.dart`, based on `NEW_COLORS.md` |
| Light and dark themes | `lib/app/theme/app_theme.dart` |
| Fonts and text styles | `lib/app/theme/app_typography.dart` |
| Spacing | `lib/app/theme/app_spacing.dart` |
| Corner radii | `lib/app/theme/app_radius.dart` |
| Screen scaling | `ScreenUtilInit` in `lib/main.dart`, design size `375 × 812` |
| Shared layout widgets | `lib/shared/widgets/` |

`docs/01-COLORS-AND-THEME.md`, `docs/02-DESIGN-SYSTEM.md`, and `design_system_starter/` describe a different product with a navy and blue palette. They are not the design reference for this app.

### 11.2 Color tokens

Use `AppColors`. Do not write new hex colors in feature screens.

| Use | Token | Light value |
|---|---|---|
| Primary action, selected state, active tab, links | `AppColors.primary` (`primaryGreen`) | `#2F6E3A` |
| Text and icons on a primary fill | `AppColors.onPrimary` | `#FFFFFF` |
| Stronger green | `AppColors.primaryDark` (`forestGreen`) | `#245A2E` |
| Page background | `AppColors.pageOf(context)` | `#FFFEFB` light, `#17261D` dark |
| Cards, inputs, sheets, bottom navigation | `AppColors.surfaceOf(context)` | `#FFFFFF` light, `#1E3226` dark |
| Main text | `AppColors.inkOf(context)` | `#17261D` light, `#FFFEFB` dark |
| Secondary text, labels, inactive icons | `AppColors.mutedOf(context)` | `#4A5A50` light, `#C5D0C4` dark |
| Borders and dividers | `AppColors.borderOf(context)` | `#E4E9E1` light, `#2F4638` dark |
| Icon tile background and selected soft fill | `AppColors.lightSage` | `#DFE7DC`; in dark mode use `AppColors.borderDark` |
| Soft green background | `AppColors.softGreenBg` | `#F3F7F1` |
| Highlighted container | `AppColors.secondaryContainer`, text `AppColors.onSecondaryContainer` | `#CFE9D2`, `#054825` |
| Warning container, such as unpaid fees | `AppColors.warningContainer`, text `AppColors.onWarningContainer` | `#FEF3C7`, `#78350F` |
| Errors, absent status, destructive confirmation | `AppColors.error` | `#B3261E` |
| Soft error tint | `AppColors.softRed` | `#E3A39E` |

Rules:

- Use the theme-aware helpers `pageOf`, `surfaceOf`, `inkOf`, `mutedOf`, and `borderOf`, so light and dark mode both stay correct.
- Admin, teacher, and student use the same primary green. `AppColors.admin`, `AppColors.teacher`, and `AppColors.student` all point to `primaryGreen`. Do not give the admin side its own role color.
- Keep one primary green action on a screen. Use outlined buttons for secondary actions.
- Attendance status follows the parent attendance screen: Present uses `AppColors.primary`, Absent uses `AppColors.error`, and Late and other statuses use `AppColors.mutedOf(context)`. Pair every status color with its text label.
- Fee status follows the parent fees screen: paid amounts use `AppColors.primary`, and due amounts use `AppColors.error`. The unpaid-fee metric on home uses the warning container through `AppMetricCard(warning: true)`.
- Dashboard cards use `dashboardCardDecoration`: a surface fill, a hairline border, and, in light mode only, a faint shadow of `#054825` at 4% opacity, blur 3, offset `(0, 1)`.
- Do not add gradients. `GradientButton` and `CustomAppBar` ignore their old gradient settings and draw solid colors.

### 11.3 Typography

Text uses the theme font: Hind Siliguri for Bangla, with Noto Sans Bengali as fallback, and Plus Jakarta Sans for English. Use styles from `Theme.of(context).textTheme` where they fit. Existing screens also use these sizes:

| Element | Size and weight |
|---|---|
| Home greeting | 26, bold |
| Screen title in `CustomAppBar` | 22, bold |
| Metric value | 22, bold |
| Section title on dashboards | 16, semibold |
| List row title | 16, semibold |
| Body and form input | 16, regular |
| Action tile label | 14, semibold |
| Secondary text | 12–13, regular or medium |
| Filter chip | 12, medium |
| Bottom navigation label | 12, semibold when selected and medium otherwise |

Let long Bangla labels wrap or end with an ellipsis. Avoid fixed heights around text that can grow.

### 11.4 Spacing and corners

Use `flutter_screenutil`: `.w` for horizontal sizes, `.h` for vertical sizes, `.r` for radii, and `.sp` for text.

| Token | Value |
|---|---|
| `AppSpacing.xxs`, `xs`, `sm`, `md`, `lg`, `xl`, `xxl` | 4, 8, 12, 16, 24, 32, 48 |
| Page side padding, `AppSpacing.page` | 16 |
| Space between dashboard sections | 24 |
| Space between a section title and its content | 12 |
| Gap between cards in a grid | 12 |
| `AppRadius.sm`, `md`, `lg`, `xl` | 8, 10, 12, 16 |

Cards and grouped lists use `AppRadius.xl` (16). Buttons and inputs use `AppRadius.md` (10). Icon tiles use 10.

### 11.5 Page layout

- Set the scaffold background to `Theme.of(context).scaffoldBackgroundColor`.
- Detail and list screens use `CustomAppBar`: page background, a circular back button with a hairline border, a left-aligned title, and an optional subtitle. Header actions use `AppBarCircleButton`, `IconAction`, or `BadgeAction`.
- The home screen uses the greeting header from `HomeScreen`: greeting in bold, then the date and portal name in muted text, with the notification button on the right. The admin home uses the same header, with the school or admin name.
- Content lists use padding `EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h)`.
- Login keeps the current layout: logo, welcome text, role choices, fields, and a full-width sign-in button. Add **Admin** as another role choice using the same `_roleCard` style: selected fill `AppColors.lightSage`, selected border `AppColors.primary`.

### 11.6 Navigation

- Use `AppBottomNav` for the admin bottom tabs. It has a surface background, a hairline top border, a sage pill behind the selected icon, and the primary green for the selected icon and label.
- Parent and teacher currently have four tabs, and both end with **Profile**. The admin shell uses the same count: **Home**, **Students**, **Fees**, and **Profile**.
- Admin account, password, language, theme, settings, school profile, and sign out belong in **Profile**, arranged as grouped rows like the current profile screen.
- The module list on Home and the rows on Profile use `AppGroupedCard` with `AppListRow` items, grouped under `AppSectionHeader`. Each row has a sage icon tile, a title, an optional subtitle, and a chevron.
- The Home header includes the notification button used by the current home screen. It opens received notifications when the admin token can use the shared notification endpoints. Otherwise it opens sent history when the user may view it.

### 11.7 Components to reuse

| Need | Existing widget |
|---|---|
| Dashboard numbers | `AppMetricCard` in `dashboard_widgets.dart`; use `warning: true` for dues and pending items |
| Dashboard shortcuts | `AppActionTile` inside `AppActionGrid`, two columns |
| Main task card | `AppPrimaryActionCard` |
| Card background and border | `dashboardCardDecoration(context)` |
| Section title | `AppSectionHeader` |
| Search | `AppSearchField` |
| Status and category filters | `AppFilterChip` in `AppFilterChipRow` |
| Class, month, year, and session filters | `AppSurfaceDropdown` |
| Form fields | `CustomTextField`, with the label above the field |
| Primary and secondary buttons | `CustomButton`, or the themed `ElevatedButton` and `OutlinedButton`; height 52 |
| Create action on a list | Extended floating button in primary green, as on the teacher diary list |
| Status label | `AppStatusChip` |
| People lists | `PersonCard`, or grouped rows using `AppListRow` |
| Choosing a class or child | Bottom sheet styled like `StudentSelectionBottomSheet` and `ClassSelectionBottomSheet` |
| Confirmation | `AnimatedDialog`; destructive confirmations use `AppColors.error` |
| Loading | `LoadingShimmer` |
| Empty list | `EmptyState` |
| Failed request | `ErrorState`, with retry |
| Pull to refresh | `AppRefreshable` or `RefreshIndicator` with `AppColors.primary` |
| Messages after saving | Floating snack bar from the theme |

### 11.8 Screen patterns

- **Dashboard:** greeting header with the notification button, a row or grid of `AppMetricCard`s, shortcuts in `AppActionGrid`, then the module list in grouped `AppListRow`s.
- **List:** `CustomAppBar`, `AppSearchField`, filter chips or dropdowns, then cards or grouped rows. Tapping a row opens details.
- **Details:** `CustomAppBar` with the record name as subtitle, grouped information cards, and the main action at the bottom.
- **Form:** labels above `CustomTextField`s, dropdowns for choices, and a full-width primary button at the bottom. Optional fields go behind **More details**.
- **Attendance sheet:** class and date selectors at the top, student rows with status choices, and a full-width save button.
- Icons use Material outlined icons, matching the existing navigation and list rows.

### 11.9 Language, theme, and amounts

- Add every new label to `AppLocalizations` in Bangla and English.
- Check each new screen in light and dark mode.
- Show money with the ৳ sign, as the parent fees screen does.
