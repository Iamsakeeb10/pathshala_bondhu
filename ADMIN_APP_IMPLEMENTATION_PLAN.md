# App implementation plan: admin, teacher, and parent

**Product:** Pathshala Bondhu  
**Date:** 20 December 2026  
**Revised:** 21 December 2026  
**Sources:** `API.md` (teacher, parent, shared, and 289 admin endpoints), `FEATURE_GAP_COMPARISON.md`, the current Flutter app in `lib/`, screenshots of a similar competitor admin app, and public feature pages of Bangladesh school and coaching-center products.

The competitor screenshots are a reference for which admin features are useful. Navigation, colors, and layout follow the current Pathshala Bondhu app.

This file is the final scope. The revision on 21 December 2026 decides which features belong in v1. Where an earlier section describes a feature that the revision moves to the website or postpones, follow [Scope revision on 21 December 2026](#scope-revision-on-21-december-2026). The admin app should let a school admin, an accountant, a staff member with access, and a coaching-center owner handle daily work from a phone. Setup screens that are used rarely, layout designers, print outputs, and actions that can damage a whole class stay on the website.

Every feature in this plan uses an endpoint that already exists in `API.md`. Implementation does not depend on new backend endpoints.

Every screen added from this plan, for admin, teacher, and parent, must follow the current design pattern of the app: the color tokens in `lib/shared/utils/app_colors.dart`, the theme in `lib/app/theme/`, and the layout of the existing shared widgets and screens. The design guide is in [section 11](#11-design-guide-for-implementation).

The same app serves schools and coaching centers. A coaching center uses a class as a batch, so class labels in the admin app read **Class / Batch**.

---

## Scope revision on 21 December 2026

This revision narrows the admin app to daily office work for schools and coaching centers. Rare setup, security-sensitive access changes, print outputs, and features that are heavy on a phone stay on the website or wait until users ask for them.

### v1 scope

| Group | Features kept in v1 |
|---|---|
| Access | Admin, accountant, and staff login; profile; password; push token; sign out; menus limited by plan and staff permissions |
| Home | Dashboard with students, attendance, fee collection, income, expense, dues, pending leave, and recent admissions |
| Students | Search and list, including students who have left; profile; one admission flow with optional fee lines and receipt; admission list and receipt view; edit student; move student to another class/batch; **Student left**; call guardian; parent directory, contact, and parent add/edit |
| Teachers and staff | Teacher list and contact view; employee list and contact view; mark teacher attendance and correct a teacher attendance record; salary as an expense |
| Attendance | Student attendance sheet, which can be saved again to correct a day; student attendance records and correction of one student's record; teacher attendance; monthly student and teacher reports; absence message to guardians; QR scan; view a student's QR card; reset a lost QR code |
| Leave | Pending requests; approve, reject, or cancel; enter leave on behalf of a student |
| Fees and money | Collect monthly tuition, including several months; correct a monthly payment; unpaid dues and dues reminder; collect other fees from existing fee types; view and share receipts; payment history; class and student fee reports; view fee types; view class monthly fee amounts; set the monthly fee amount of a newly added class/batch; income list; expenses |
| Exams and results | Exam list, including adding and renaming a model test; marks entry; ranked results and merit position; student result; publish and unpublish; view the model-test and exam routine |
| Classroom | View posted class diary entries; view the class/batch routine; add and edit class/batch routine periods |
| Communication | Send push, SMS, or both; sent history; received notifications |
| Academic basics | List classes/batches; add a class/batch, assign existing subjects to that new batch, and set its monthly fee amount |
| Teacher and parent | The teacher and parent additions in sections 7 and 8, except parent online exams |

Coaching-center work kept in v1 includes adding a class/batch, moving a student between batches, admission, monthly fees and dues, dues reminders, other-fee collection, receipts, batch attendance, correction of one student's attendance record, entering leave for a student, the absence message, model-test names, marks entry, the merit list, result publishing, batch notices, adding and editing batch routine periods, and marking a student as left.

### Features returned to v1 for coaching centers

| Feature | v1 decision | Endpoints |
|---|---|---|
| Add and edit class/batch routine | Include adding a period and changing one period. Coaching centers frequently change class times and teachers. Deleting a period stays on the website. The offer to message the class/batch after a change stays postponed; the change can be announced from **Send notice**. | `GET /v1/admin/routines/class`, `GET /v1/admin/routines/class/create`, `POST /v1/admin/routines/class`, `PUT /v1/admin/routines/class/{routine}`, `GET /v1/admin/routines/class/{routine}/edit` |
| Student attendance record correction | Include the student attendance record list and correction of one student's record, including **Attendance records** on the student profile. The admin can correct one mistaken status without reopening the whole attendance sheet. | `GET /v1/admin/student-attendance`, `PUT /v1/admin/student-attendance/{attendance}`, `GET /v1/admin/student-attendance/{attendance}/edit` |
| Enter leave on behalf of a student | Include recording leave for a student when a parent calls the office. Show only the student option. Entering leave on behalf of a teacher stays postponed. | `GET /v1/admin/leaves/create`, `POST /v1/admin/leaves` with `who: student` |
| Exam routine editing | Keep postponed until pilot users ask for it. v1 shows the exam and model-test routine. | View with `GET /v1/admin/routines/exam` |

### Move to the website

| Feature | Reason |
|---|---|
| Staff access: list, give, change, and remove | It is rare and security-sensitive. Keeping role creation on the website and assignment in the app splits the workflow. Keep all of it on the website. |
| School profile edit, including logo, district, and upazila | It is done once at setup. |
| Subjects and sessions: add and edit | These are setup. Keep listing classes/batches and adding a class/batch, because coaching centers open batches during the year. |
| Fee type add and edit | These are setup. Other-fee collection uses the fee types that already exist. |
| Editing an existing monthly fee amount | A wrong value affects every student in the class/batch. Setting the amount for a newly added class/batch stays in the app. |
| Receipt line editing with `PUT /finances/{id}` | `API.md` says this request replaces the receipt's fee lines and the records get new ids. Keep viewing and sharing the receipt. |
| Bulk add by typed rows | Typing up to 200 rows on a phone is a poor experience, and it conflicts with the reason CSV import stays on the website. The single admission flow covers admission from a phone. |
| Edit admission fee lines with `PUT /admissions` | Correct those lines on the website. Keep the admission list and receipt view. |
| Admin book list | Parents already see the book list in their app, and editing it is a yearly task. |
| Admin diary posting on behalf of a teacher | Teachers already post diaries. The admin can view posted entries. |
| QR card sheet sharing | Sharing the printable card sheet is a print job. Keep reset of a lost QR code, because it is a quick fix. |

### Postpone until users ask

| Feature | Reason |
|---|---|
| Online exam authoring and attempt management for admin | Choosing questions and setting timing is heavy on a phone. Leave the admin online-exam screens out of v1, including a list and publish screen. |
| Parent online exams | Taking an exam needs a timer, saving each answer, and automatic submission. It is a project of its own. |
| Question papers: create and share | Authoring and printing belong on a computer. |
| Admit cards, marksheets, and annual marksheets | These are print outputs, and no viewer package is approved. Keep the ranked result and merit position on a normal app screen. |
| Transfer certificate register, view, edit, and cancel | Certificates are issued a few times a year. Keep only the **Student left** action described in section 5.5. |
| Employees: add and edit. Teachers: add and edit | Staff changes are infrequent. List and contact view is enough for v1. |
| Exam routine: add and edit | Keep the exam and model-test routine view-only until pilot users ask for editing. |
| Leave balances and entering leave on behalf of a teacher | Leave balances are postponed. Entering leave on behalf of a student is in v1. Entering leave on behalf of a teacher stays postponed. |
| Admin semester and annual result views | Add them later for schools that use semesters. Parent display of semester and annual results stays in the plan when `GET /v1/student/result` returns that data. |
| Message offer after results are published, and message offer after a routine change | Keep the absence message and the dues reminder. Results and routine changes can be announced from **Send notice**. |

### Built features to hide for later

These features are already in `lib/features/admin/`. Hide their entry points from the interface. Keep the screen, service, and provider files in the project so the features can be restored later. Do not comment out the implementation.

| Built feature | Entry point to hide | Code to keep |
|---|---|---|
| Fee type add and edit | Add button and edit action in the **Fee types** section of the Fees tab. The list may stay read-only. | `admin_fee_type_form_screen.dart` |
| Adding or editing a monthly fee amount from the class fee list | Add and edit actions in the class fee section of the Fees tab. The list may stay read-only. Setting the amount while adding a new class/batch remains available. | `admin_class_fee_form_screen.dart` |
| Receipt line editing | **Edit** on the other-fee receipt. Keep viewing and sharing. | `admin_other_fee_receipt_screen.dart`, and the edit mode of `admin_other_fee_form_screen.dart` |
| Edit admission fee lines | **Edit admission** on the admission receipt. Keep the admission list and receipt. | Edit mode of `admin_admission_form_screen.dart`, opened from `admin_admission_receipt_screen.dart` |
| Entering leave on behalf of a teacher | Teacher option on the leave form in `admin_leave_form_screen.dart`. Keep **Enter leave** available for students. | Teacher option in `admin_leave_form_screen.dart` |
| Leave balances | **Balances** chip on the leave screen | Balance section in `admin_leave_screen.dart` |

Keep these built features visible in v1: student attendance records, correction of one student's attendance record, **Attendance records** on the student profile, and **Enter leave** for a student.

Use a named flag set to `false` for each hidden action when that makes restoring it simpler. Update admin tests that expect these buttons and chips to be visible.

### Implementation status on 21 December 2026

Built for the admin app:

- Login, session, permissions, profile, password, push token, and sign out
- Dashboard and Home shortcuts
- Student list, student profile, edit student, and moving a student to another class/batch
- Admission, admission list, and admission receipt
- Parent directory, parent profile, and parent add/edit
- Guardian call and student fee history
- Monthly fee collection and correction of a monthly payment
- Dues list and dues reminder
- Other-fee collection, receipt view, and sharing
- Monthly fee reports
- Student and teacher attendance sheets, attendance records, and monthly reports
- Absence message after attendance is saved
- Leave requests, decisions, entering leave, and leave balances
- Sending a notice or SMS, and sent history
- Fee type list with add and edit
- Class monthly fee amounts with add and edit
- Editing other-fee receipt lines and admission fee lines

Still to build for v1:

- Add a class/batch, assign existing subjects to it, and set its monthly fee amount
- **Student left** on the student profile
- QR scan, viewing a student's QR card, and resetting a lost QR code
- Exam names, marks entry, ranked results, merit position, and publishing
- Teacher and employee lists with contact details
- Income and expenses, including salary expenses
- View, add, and edit class/batch routine periods
- View-only exam routine and class diary
- Limit the existing leave-entry form to students
- Question list as a supporting view
- Received notifications, when the admin token can use the shared notification endpoints
- Hiding the built features listed above
- The teacher and parent additions in sections 7 and 8, except parent online exams

---

## Recheck on 20 December 2026

The plan was checked again against `API.md`, the Flutter screens, and how Bangladesh coaching centers run batches, fees, attendance, and model tests. The revision on 21 December 2026 changes several coaching-center additions recorded below. Follow the revision where they differ.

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
| Class routine and exam routine were view-only | On 20 December, editing was added for coaching centers. The later revision on 21 December keeps adding and editing class/batch routine periods in v1, and keeps exam routine editing postponed until pilot users ask. |
| Question papers and admin diary entries were view-only | On 20 December, creating question papers and posting diary entries was added. The revision on 21 December postpones question papers and keeps the admin diary view-only. |
| QR card printing stayed on the website | On 20 December, sharing the printable card sheet was added. The revision on 21 December keeps that print job on the website and keeps reset of a lost QR code in the app. |
| Fee-type setup stayed on the website | On 20 December, adding and editing fee types was added. The revision on 21 December returns fee-type setup to the website. Collection still uses existing fee types. |

### Added for coaching centers, using existing endpoints

| Added feature | Existing endpoint |
|---|---|
| Move a student to another class/batch from the student profile | `PUT /v1/admin/students/{student}` accepts `class_id` |
| Collect several unpaid months for one student in one visit | `POST /v1/admin/monthly-fees`, one request for each month |
| Record cash, bKash, or Nagad with the payment | `POST /v1/admin/monthly-fees` accepts `notes` |
| After attendance is saved, offer to message guardians of absent students | `POST /v1/admin/notifications/send`, with `delivery_channel` of `push`, `sms`, or `both` |
| After results are published, offer to message the class/batch | Postponed on 21 December 2026. Announce results from **Send notice**. |
| After a routine change, offer to message the class/batch | Postponed on 21 December 2026. Announce a routine change from **Send notice**. |
| Call or message the guardian from the student profile, when the student or parent response includes the guardian's phone | `GET /v1/admin/students/{student}` and `GET /v1/admin/parents/{parent}` |
| Share newly generated login details immediately after admission | `POST /v1/admin/students` returns `credentials` once |
| Share a student's monthly fee history | `GET /v1/admin/monthly-fees/student-report` |
| See which staff have app access, assign an existing role, and remove access | Moved to the website on 21 December 2026 |
| Add and edit batch routine periods and model-test schedules | Adding and editing batch routine periods is in v1: `/v1/admin/routines/class`. Adding and editing model-test schedules is postponed until pilot users ask. v1 shows the model-test routine. |
| Create a question paper from existing questions | Postponed on 21 December 2026 |
| Post or edit a diary entry as admin | Moved to view-only on 21 December 2026 |
| Share the QR card sheet of a class/batch | Moved to the website on 21 December 2026 |
| Add and edit fee types | Moved to the website on 21 December 2026 |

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
| Students | Search and list; profile; one admission flow with optional fee lines and receipt; admission list and receipt view; edit student; move student to another class/batch; **Student left**; call guardian; parent directory and contact |
| Teachers and staff | Teacher list and contact view; employee list and contact view; mark teacher attendance; salary as an expense |
| Attendance | Mark student attendance and correct a day by saving the sheet again; student attendance records and correction of one student's record; teacher attendance and correction of a teacher record; monthly student and teacher reports; absence message to guardians; QR scan; view a student's QR card; reset a lost QR code |
| Leave | Pending requests; approve, reject, cancel; enter leave on behalf of a student |
| Fees and money | Collect monthly tuition, including several months; correct a monthly payment; unpaid dues and dues reminder; collect other fees; view fee types; receipts to view and share; payment history; class and student fee reports; view class monthly fee amounts; set the monthly fee amount of a newly added class/batch; income list; expenses |
| Exams and results | Exam names, including adding and renaming a model test; marks entry; ranked results and merit position; student result; publish and unpublish; view the model-test and exam routine |
| Coaching and teaching | Question bank list; view class diary entries; view, add, and edit the class/batch routine |
| Communication | Send push, SMS, or both; sent history; received notifications |
| Academic basics | List classes/batches; add a class/batch, assign existing subjects to that new batch, and set its monthly fee amount |

### Admin: keep on the website

Invoice and receipt designer, QR card design, QR card sheet sharing, transfer-certificate wording, admit-card wording, school media gallery, grade systems and grade ranges, semester weights, student promotion, staff access and staff-role creation and the permission matrix, school profile editing, subjects and sessions setup, fee-type add and edit, editing an existing monthly fee amount, receipt line editing, admission fee-line editing, bulk student add, admin book list, leave-type setup, expense-type setup, routine hours and tiffin settings, book-list editing, question authoring with the rich editor, CSV file import, and permanent deletion of students, classes, teachers, and parents.

### Admin: postpone until users ask

Online exam authoring and attempt management, question papers, admit cards, marksheets, annual marksheets, the transfer certificate register and certificate editing and cancellation, employee add and edit, teacher add and edit, exam routine add and edit, leave balances, entering leave on behalf of a teacher, admin semester and annual result views, and message offers after results or a routine change.

### Teacher: add

QR card scanning, leave applications, question-bank access with the existing teacher login, Late, Leave, and Excused on student attendance, and opening diary attachments.

### Parent: add

Leave application for a child, semester or annual results when the result response includes them, opening a diary attachment when the response includes one, and a translated Leave status on attendance. Parent online exams are postponed until users ask.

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

Coaching-center work in v1 includes batches as classes, adding a batch, moving a student between batches, marking a student as left, monthly fees and dues, fee notes, collection of other fees, attendance, absence messages, dues reminders, SMS and push notices, model tests, merit lists, adding and editing batch routines, viewing model-test routines, correcting one student's attendance, entering leave for a student, teacher salary expenses, QR scanning, and reset of a lost QR code.

Competitor features that are absent from `API.md` are outside this implementation: OMR scanning, study activity, discipline, gate pass, fundraising, branch reports, fee packages, and online fee payment by parents. The existing monthly fee request records payment status as `pending`, `paid`, or `cancelled`, and the payment method can be written in `notes`. Absence messages and dues reminders are sent with the existing notification endpoint. Staff access, including listing staff with access, assigning a role, and removing access, stays on the website. The app obeys those permissions for every staff user.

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
| Home | Dashboard, alerts for pending leave and unpaid fees, and shortcuts for **Attendance**, **Collect fee**, **Dues**, **Scan QR**, **Admit student**, **Approve leave**, and **Send notice**. Below the shortcuts, show the module list built from `menu` in `GET /v1/admin/me`, limited to modules in the v1 scope. Put **Attendance** first in that list, followed by leave, teachers, employees, notices and SMS, exams and results, routines, diary, and classes/batches. Hide menu entries for modules that are on the website or postponed. |
| Students | Student list, admission, admission list, parents, and **Student left** from the student profile |
| Fees | Monthly collection, dues, other fees, receipts, read-only fee types, read-only class monthly fee amounts, income, and expenses |
| Profile | Account, password, language, theme, settings, and sign out, arranged like the current profile screen |

The notification button in the Home header opens received notifications, as it does on the current teacher and parent home screens, when the admin token can use the shared notification endpoints. Section 5.1 describes the fallback when that request returns `403`. **Send notice** opens the form for sending a push notification, an SMS, or both, and sent history is available from that notices screen.

Use the existing `AppBottomNav`. Show a tab or a Home module only when the plan and the user's permissions allow it. If the Students or Fees tab is unavailable to a staff user or an accountant, hide that tab. Put search at the top of Students, Fees, and the teacher list.

The current app has no side drawer. Keep module navigation on Home instead of adding a drawer.

Actions that create login details, such as admitting a student or adding a teacher, show the returned credentials once, with a copy and share action.

`API.md` marks these endpoints as returning a printable HTML page: admission receipt, CSV import preview, QR ID cards, admit cards, questions, marksheet, annual marksheet, exam routine, book list, class routine, expenses list, fee receipt, receipt preview, receipt template preview, monthly fees list, and monthly fee receipt. The current dependencies do not include a WebView or PDF package. Until a viewer package is approved, show the same record on a normal app screen using the JSON from its detail or list endpoint. Add in-app preview, share, and print of the HTML page after that package is approved. Where this plan says to view or share a receipt, marksheet, card, or routine, follow this rule.

Transfer-certificate viewing and question-paper viewing are outside v1. Student and teacher monthly attendance reports return report data for display in the app. The API has no printable endpoint for attendance lists.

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
| Notifications received | Inbox, unread count, mark read, delete, when the admin token can use these endpoints | Shared `/v1/notifications...` |

School profile editing, including the name, contact details, address, district, upazila, and logo, stays on the website. It uses `GET /school/profile`, `PUT /school/profile`, `GET /zilas`, and `GET /upazilas-by-zila`.

`API.md` lists `/v1/notifications...` under "Shared by every app". The login table also says the admin app uses "`/v1/admin/...` only". Use the shared inbox for the admin only if the admin token receives a successful response. If it returns `403`, hide the received-notification inbox, and let the Home notification button open sent history when the user may view `GET /notifications/history`. Sending notices and sent history use the admin endpoints in section 5.13.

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
| Student profile | Show the student details returned by the API, including photo, ID, class/batch, roll, session, gender, and date of birth when present. Show the linked parent and phone when the response includes them, and offer a call action when a phone number is available. Open the student's fee history, and show shortcuts to attendance records, fees, results, leave, and **Student left** | `GET /students/{student}`, `GET /parents/{parent}` when a parent is linked, `GET /monthly-fees/student-report` |
| Admission | One form for a new or existing student, with an existing or new parent. Add admission fee lines only when money is collected. Show generated student and parent credentials once, with copy and share. View the admission list and share the admission receipt | `POST /students`, `GET /students/create`, `GET /students/search-parents`, `GET /admissions`, `POST /admissions`, `GET /admissions/create`, `GET /admissions/{admission}`, `GET /admissions/{admission}/print` |
| Edit student | Correct name, class/batch, roll, session, photo, gender, and date of birth. Changing the class/batch moves the student to another batch | `PUT /students/{student}`, `GET /students/{student}/edit` |
| Student left | Mark a current student as left from the student profile. See section 5.5 | `GET /transfer-certificates/create`, `POST /transfer-certificates` |

The admission form uses `POST /students` when no fee line is entered, because that call returns the new login credentials. It uses `POST /admissions` when at least one fee line is entered. The admission endpoint documentation does not say whether its response includes credentials for a newly created student. Check that response during implementation, and show the credentials when they are returned. For a sibling, search the existing parent by name or phone and link that parent.

Bulk add by typed rows stays on the website, together with CSV upload, the CSV template, and CSV preview:

- `POST /students/import/grid`
- `GET /students/import`
- `POST /students/import`
- `DELETE /students/import`
- `POST /students/import/preview`
- `GET /students/import/template`

Editing admission fee lines with `PUT /admissions/{admission}` and `GET /admissions/{admission}/edit` stays on the website. The admission receipt in the app is view and share only.

Student deletion (`DELETE /students/{student}`) and admission deletion (`DELETE /admissions/{admission}`) stay on the website.

### 5.4 Parents

| Screen | What the user can do | Endpoints |
|---|---|---|
| Parent list | List parents, and filter the loaded list in the app by name, parent ID, or phone | `GET /parents` |
| Parent profile | Contact details, linked children, call the parent, show parent ID | `GET /parents/{parent}` |
| Add or edit parent | Create a parent login or correct contact details and password | `POST /parents`, `GET /parents/create`, `PUT /parents/{parent}`, `GET /parents/{parent}/edit` |

Parent deletion stays on the website. Hide this module when the plan lacks Parent management.

### 5.5 Student left

The transfer certificate register, certificate view, certificate editing, and cancellation are postponed. Keep one short action, **Student left**, on the student profile.

`PUT /v1/admin/students/{student}` has no field for marking a student as left. `POST /v1/admin/transfer-certificates` marks the student as left on `leaving_date`. Use that request for **Student left**, with the certificate fields prefilled from `GET /transfer-certificates/create`.

| Action | What the user can do | Endpoints |
|---|---|---|
| Student left | From the student profile, record that the student has left, with the leaving date. Show the dues warning, and require confirmation before proceeding when fees are due | `GET /transfer-certificates/create`, `POST /transfer-certificates` |

If the student still owes fees, the call is refused unless `accept_dues` is true. Require confirmation before sending `accept_dues: true`. The student list can show students who have left with the `status=left` filter.

These certificate operations stay postponed:

- `GET /transfer-certificates`
- `GET /transfer-certificates/{certificate}`
- `PUT /transfer-certificates/{certificate}`
- `GET /transfer-certificates/{certificate}/edit`
- `POST /transfer-certificates/{certificate}/cancel`

Certificate wording and signatures stay on the website: `GET /transfer-certificates/settings` and `PUT /transfer-certificates/settings`.

### 5.6 Promotion

Keep promotion on the website. It moves a whole class into another class and session based on exam rank.

- `GET /classes/{class}/promote`
- `POST /classes/{class}/promote`

### 5.7 Teachers and employees

| Screen | What the user can do | Endpoints |
|---|---|---|
| Teachers | List, search, view profile and contact | `GET /teachers`, `GET /teachers/{teacher}` |
| Employees | List office and support staff with designation, phone, joining date, and salary | `GET /employees`, `GET /employees/{employee}` |
| Pay salary | Record Teacher Salary against a teacher or Staff Salary against an employee from the expense form | `POST /expenses` |

Adding and editing teachers and employees is postponed until users ask:

- `POST /teachers`, `GET /teachers/create`, `PUT /teachers/{teacher}`, `GET /teachers/{teacher}/edit`
- `POST /employees`, `GET /employees/create`, `PUT /employees/{employee}`, `GET /employees/{employee}/edit`

Teacher and employee deletion stays on the website.

### 5.8 Staff access

The app reads staff permissions from `GET /me` and limits the screens accordingly.

Staff access stays on the website: listing staff with access, giving access, changing a role, removing access, and viewing roles. This includes:

- `GET /staff-accounts`
- `GET /staff-accounts/create`, `POST /staff-accounts`
- `PUT /staff-accounts/{staff_account}`, `GET /staff-accounts/{staff_account}/edit`, `DELETE /staff-accounts/{staff_account}`
- `GET /staff-roles`

Creating roles and editing the permission matrix also stay on the website: create, update, and delete under `/staff-roles`.

### 5.9 Attendance

| Screen | What the user can do | Endpoints |
|---|---|---|
| Student attendance | Choose class/batch and date. Start with everyone present, then tap students who are absent, late, or on leave. Add remarks and save the sheet. To correct a saved day, open that class/batch and date on the sheet and save it again. After saving, offer **Notify absent students' guardians** | `GET /student-attendance/create`, `POST /student-attendance`, `POST /notifications/send` |
| Student attendance records | See saved records and correct one student's status. Open a student's records from **Attendance records** on the student profile. | `GET /student-attendance`, `PUT /student-attendance/{attendance}`, `GET /student-attendance/{attendance}/edit` |
| Student monthly report | Monthly attendance by class/batch | `GET /student-attendance/report/monthly` |
| Teacher attendance | Mark the day's teacher attendance with check-in, check-out, and status; correct a record | `GET /teacher-attendance`, `GET /teacher-attendance/create`, `POST /teacher-attendance`, `PUT /teacher-attendance/{attendance}`, `GET /teacher-attendance/{attendance}/edit` |
| Teacher monthly report | Monthly teacher attendance | `GET /teacher-attendance/report/monthly` |
| QR scan | Scan or enter a student card code and mark the student present; show marked, already marked, invalid, or refused | `POST /smart-attendance/scan` |
| QR cards | View a student's QR card; reset the code of a lost card after confirmation | `GET /smart-attendance/cards`, `POST /smart-attendance/cards/{student}/reset-qr` |

Sharing the printable QR card sheet with `GET /smart-attendance/cards/print` stays on the website.

The attendance request accepts an optional `section_id`. Send it when the attendance sheet returns sections.

A handheld scanner types the code into a text field, so QR entry works with the packages already in the app. Camera scanning needs a scanner package. Add that package only after approval, because the project rule says new libraries need permission.

Deleting individual attendance records stays on the website. Correcting one student's attendance record and correcting a teacher attendance record stay in the app. The student attendance sheet can also be saved again to correct a day.

QR card design stays on the website:

- `GET /smart-attendance/design`
- `POST /smart-attendance/design`

The absence message opens the notice form with the absent students selected as individual recipients and a prepared message. Individual sending uses `user_ids`. Use the user IDs returned for those students. If the attendance response does not include a user ID that the notice API accepts, send the message to the class/batch and name the absent students in the text. The API does not send this message automatically.

### 5.10 Leave

| Screen | What the user can do | Endpoints |
|---|---|---|
| Leave requests | Filter by pending, approved, rejected, and by student or teacher | `GET /leaves` |
| Decision | Approve, reject, or cancel, with an optional note | `POST /leaves/{leave}/decide` |
| Enter leave for a student | Record leave for a student when a parent calls the office, and approve it immediately when appropriate. Show only the student option. | `GET /leaves/create`, `POST /leaves` with `who: student`, `GET /leaves/types` |

Entering leave on behalf of a teacher is postponed. Hide the teacher option on the existing leave form. Viewing leave balances is postponed. Hide the **Balances** chip where it is already built:

- `POST /leaves` with `who: teacher`
- `GET /leaves/balances`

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
| Other-fee receipts | List income records, view a receipt, and share it | `GET /finances`, `GET /finances/{finance}`, `GET /finances/pdf`, `GET /finances/preview` |
| Monthly fee per class | View the tuition amount of each class/batch. Set the monthly fee amount when a new class/batch is added | `GET /monthly-fee-amounts`, `GET /monthly-fee-amounts/{monthly_fee_amount}`, `POST /monthly-fee-amounts`, `GET /monthly-fee-amounts/create` |
| Fee types | View fee types, so existing types such as Model Test Fee or Notes Fee can be selected when collecting other fees | `GET /fee-types` |

Receipt line editing stays on the website. `PUT /finances/{finance}` replaces the receipt's fee lines, and the records get new ids. `GET /finances/{finance}/edit` supports that edit. Hide the receipt **Edit** button where it is already built.

Adding and editing fee types stays on the website: `POST /fee-types`, `GET /fee-types/create`, `PUT /fee-types/{fee_type}`, and `GET /fee-types/{fee_type}/edit`.

Changing an existing monthly fee amount stays on the website: `PUT /monthly-fee-amounts/{monthly_fee_amount}` and `GET /monthly-fee-amounts/{monthly_fee_amount}/edit`. Hide add and edit actions on the class fee list where they are already built. Use `POST /monthly-fee-amounts` only to set the amount of a newly added class/batch.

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

| Screen | What the user can do | Endpoints |
|---|---|---|
| Exams | List exams and add or rename an exam, including a model test such as "Model Test 1" | `GET /exams`, `POST /exams`, `PUT /exams/{exam}`, `GET /academic/exams`, `POST /academic/exams`, `PUT /academic/exams/{exam}` |
| Marks entry | Choose class/batch and exam; enter one subject's marks for the class, or all subject marks for one student | `GET /results/create`, `POST /results`, `POST /results/store-student`, `PUT /results/{result}` |
| Results | Ranked class result; subject-wise result of one student | `GET /results`, `GET /results/details/{student_id}/{exam_id}` |
| Publish | Publish or unpublish a class, or selected students | `GET /results/publish-list`, `GET /results/publish-details/{class_id}/{exam_id}`, `POST /results/publish` |
| Exam and model-test routine | View the routine of a class/batch | `GET /routines/exam` |

These exam outputs and views are postponed until users ask:

- Marksheet: `GET /results/marksheet/{student_id}/{exam_id}`
- Admin semester and annual results, and the annual marksheet: `GET /results/semesters`, `GET /results/semesters/marksheet/{student}`, `GET /academic/semesters`
- Admit cards: `GET /admit-cards`, `GET /admit-cards/print`
- Adding or editing the exam and model-test routine, postponed until pilot users ask: `GET /routines/exam/create`, `POST /routines/exam`, `PUT /routines/exam/{routine}`, `GET /routines/exam/{routine}/edit`
- The offer to notify guardians after publishing. Announce published results from **Send notice** when needed.

The ranked result is shown on a normal app screen, with each student's merit position.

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

Admin online exams are postponed until users ask. This includes the list, creation and editing, publishing, attempts, attempt reset, and sharing the exam link:

- `GET /online-exams`
- `GET /online-exams/create`, `GET /online-exams/question-options`, `POST /online-exams`
- `GET /online-exams/{onlineExam}`, `PUT /online-exams/{onlineExam}`, `GET /online-exams/{onlineExam}/edit`
- `POST /online-exams/{onlineExam}/publish`
- `GET /online-exams/{onlineExam}/attempts/{attempt}`, `DELETE /online-exams/{onlineExam}/attempts/{attempt}`

Online exam deletion stays on the website. Parent online exams are also postponed, as described in section 8.2.

### 5.16 Question bank and question papers

| Screen | What the user can do | Endpoints |
|---|---|---|
| Questions | Browse and filter questions; open one question | `GET /questions`, `GET /questions/exam-details` |

Question papers are postponed until users ask. Creating, editing, viewing, and sharing them belongs on a computer:

- `GET /question-papers`, `GET /question-papers/list`, `POST /question-papers`
- `PUT /question-papers/{id}`, `GET /question-papers/{id}/edit`, `GET /question-papers/{id}`
- `GET /questions/pdf`

Teachers already create questions in the teacher app. Writing questions with the rich editor stays on the website for the admin. Question-paper deletion stays on the website.

### 5.17 Classroom

| Screen | What the user can do | Endpoints |
|---|---|---|
| Class diary | See homework and notes posted for each class/batch | `GET /diaries`, `GET /diaries/{diary}` |
| Class / batch routine | View the weekly routine. Add a period with subject, teacher, days, time, and room. Change one period. | `GET /routines/class`, `GET /routines/class/create`, `POST /routines/class`, `PUT /routines/class/{routine}`, `GET /routines/class/{routine}/edit` |

Posting or editing a diary entry on behalf of a teacher stays on the website: `GET /diaries/create`, `POST /diaries`, `PUT /diaries/{diary}`, and `GET /diaries/{diary}/edit`. Teachers post diaries from the teacher app.

The routine API refuses a period that overlaps the tiffin break or another period of the same teacher or class. Show that message. The offer to notify the class/batch after a routine change stays postponed. Announce the change from **Send notice** when needed.

The admin book list stays on the website: `GET /book-lists` and `GET /book-lists/pdf`. Parents see the book list in the parent app.

Diary deletion, routine-period deletion, school hours, tiffin settings, and book-list editing stay on the website.

### 5.18 Classes, subjects, and sessions

Coaching centers open new batches during the year, so adding a class/batch belongs in the app.

| Screen | What the user can do | Endpoints |
|---|---|---|
| Classes / batches | List classes/batches. Add a class/batch. Assign existing subjects to the new batch, so marks entry can use them. Set the monthly fee amount of the new batch. | `GET /classes`, `POST /classes`, `GET /classes/create`, `GET /classes/{class}`, `PUT /classes/{class}`, `GET /classes/{class}/edit`, `POST /monthly-fee-amounts` |

`POST /classes` accepts the class name and `numeric_value`. Subject assignment uses `subjects` on `PUT /classes/{class}`. Use that update to assign existing subjects to the newly added batch.

Renaming an existing class/batch, and adding or editing subjects and academic sessions, stay on the website:

- `PUT /classes/{class}` for renaming an existing class/batch
- `GET /subjects`, `POST /subjects`, `GET /subjects/{subject}`, `PUT /subjects/{subject}`, `GET /subjects/create`, `GET /subjects/{subject}/edit`
- `GET /academic-sessions`, `POST /academic-sessions`, `PUT /academic-sessions/{academic_session}`, `GET /academic-sessions/create`, `GET /academic-sessions/{academic_session}/edit`

Existing subjects and sessions can still be read where a form in v1 needs them as choices, such as admission or assigning subjects to a new batch.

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
| Staff access, staff-role creation, and permission matrix | Rare, security-sensitive work that should stay in one place | `/staff-accounts...`, `/staff-roles...` |
| School profile editing and logo | Done once at setup | `/school/profile`, `/zilas`, `/upazilas-by-zila` |
| Subjects and sessions | Setup used rarely | `/subjects...`, `/academic-sessions...` |
| Renaming an existing class/batch | Occasional change to an existing batch | `PUT /classes/{class}` when used to rename |
| Fee type add and edit | Setup. Collection uses existing fee types | `POST /fee-types`, `PUT /fee-types/{fee_type}` |
| Editing an existing monthly fee amount | A wrong value affects every student in the class/batch | `PUT /monthly-fee-amounts/{monthly_fee_amount}` |
| Receipt line editing | Replaces the receipt's fee lines, and the records get new ids | `PUT /finances/{finance}` |
| Admission fee-line editing | Corrections belong on the website | `PUT /admissions/{admission}` |
| Admin book list | Parents see the book list, and editing is yearly | `/book-lists...` |
| Admin diary posting | Teachers post diaries | `POST /diaries`, `PUT /diaries/{diary}` |
| QR card sheet sharing | Print job | `GET /smart-attendance/cards/print` |
| Bulk add by typed rows | Typing many rows on a phone is a poor experience | `/students/import/grid`, `/students/import` |
| Leave types | Occasional setup | create, update, delete `/leaves/types...` |
| Expense types and fee-type deletion | Occasional setup | create, update, delete `/expense-types...`; `DELETE /fee-types/{fee_type}` |
| School hours and tiffin settings | Occasional setup | `/routines/settings` |
| Book-list editing | Yearly setup | `POST /book-lists` |
| Question writing | Rich editor | write endpoints under `/questions` |
| CSV import | Spreadsheet preparation belongs on a computer | `/students/import/preview`, `/students/import/template` |
| Permanent deletion | Prevents accidental loss of student, parent, teacher, employee, class, payment, and result records | `DELETE` endpoints for those records |

### Postponed until users ask

| Feature | Endpoints |
|---|---|
| Admin online exams | `/online-exams...` |
| Parent online exams | `/v1/online-exams...` |
| Question papers | `/question-papers...`, `GET /questions/pdf` |
| Admit cards | `/admit-cards...` |
| Marksheets and annual marksheets | `GET /results/marksheet/{student_id}/{exam_id}`, `GET /results/semesters/marksheet/{student}` |
| Admin semester and annual results | `GET /results/semesters` |
| Transfer certificate register, view, edit, and cancel | `/transfer-certificates...`, except `POST /transfer-certificates` used by **Student left** |
| Teacher add and edit | `POST /teachers`, `PUT /teachers/{teacher}` |
| Employee add and edit | `POST /employees`, `PUT /employees/{employee}` |
| Exam routine add and edit, until pilot users ask | write endpoints under `/routines/exam` |
| Leave balances and entering leave on behalf of a teacher | `GET /leaves/balances`, `POST /leaves` with `who: teacher` |
| Message offers after results and after a routine change | `POST /notifications/send` when offered from those actions |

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
| Semester and annual results | The result-system upgrade added semester and annual results. Show them on the result screen when `GET /v1/student/result` returns them. | `GET /v1/student/result` |
| Sign out on the server | Logout clears local data. Call the logout endpoint first so the token is revoked. | `POST /v1/parent/logout` |
| Diary attachment | The parent diary model reads `attachment_url`, and the parent diary screen does not show it. When the diary response includes `attachment_url`, add an action to open the attachment with `url_launcher`. | `GET /v1/student/diaries` |
| Leave status on attendance | The parent attendance screen translates Present, Absent, and Late. Other statuses, including Leave, appear as the raw value. Translate Leave and Excused. | `GET /v1/student/attendance` |

Hide leave when the plan does not include it.

Parent online exams are postponed until users ask. The postponed flow uses `GET /v1/online-exams`, `GET /v1/online-exams/{exam}`, `POST /v1/online-exams/{exam}/start`, `POST /v1/online-exams/{exam}/answer`, `POST /v1/online-exams/{exam}/submit`, and `GET /v1/online-exams/{exam}/result`.

### 8.3 Parent items to check

- `API.md` says `GET /v1/teachers` returns `403` for parent tokens: "Not for parent tokens (`403`)". The same applies to `GET /v1/parents`. A saved response log in `NEW_API_SHAPE.md` shows `GET /v1/teachers?page=1&per_page=25` returning `200`, but that log does not identify the token used. Follow `API.md`: if the parent request to `GET /v1/teachers` returns `403`, hide the teacher directory from the parent home and profile. Show it only when the parent request succeeds. The teacher app can continue to use the directory.
- Parents see monthly fee status through `GET /v1/student/fees/monthly`.
- Admit cards from `GET /v1/admin/admit-cards/print` are postponed.
- Parent fee payment uses the monthly fee records returned by the existing parent fee endpoint. Online checkout is not part of the parent endpoints in `API.md`.

---

## 9. Build order

### Step 1: admin access and daily office work

Status: built. Hide the entry points listed in [Built features to hide for later](#built-features-to-hide-for-later).

1. Admin login, `GET /me`, permissions, plan visibility, profile, password, push token, and sign out.
2. Dashboard.
3. Student list, student profile, one admission flow, batch change, and parent directory.
4. Monthly fee collection, dues, reminder, receipts, and other fees.
5. Student attendance, teacher attendance, and monthly reports.
6. Leave requests and decisions.
7. Send notice or SMS, and sent history.
8. Hide fee type add and edit, class monthly fee amount add and edit from the fee list, other-fee receipt editing, admission editing, the teacher option for entering leave, and leave balances.
9. Keep student attendance records, correction of one student's attendance record, and entering leave for a student visible.

### Step 2: remaining v1 admin work

1. Marks entry, ranked results, merit position, and publishing.
2. Exam list, including adding and renaming model tests, and view of the model-test routine.
3. QR scan, viewing a student's QR card, and QR card reset.
4. Teacher and employee lists with contact details, and salary expenses.
5. Income and expenses.
6. **Student left** on the student profile.
7. List classes/batches, add a class/batch, assign existing subjects to it, and set its monthly fee amount.
8. View, add, and edit class/batch routine periods, and view class diary entries.

### Step 3: supporting admin views

1. Question list.
2. Received notifications, when the admin token can use the shared notification endpoints.

### Step 4: teacher and parent gaps

1. Teacher QR scan and today's scans.
2. Teacher leave.
3. Parent leave for a child.
4. Question bank using the teacher session.
5. Semester and annual results for parents, if returned by the result API.
6. Server-side logout for teacher and parent.
7. Parent teacher directory: hide it when `GET /v1/teachers` returns `403` for the parent token, as `API.md` documents.
8. Teacher attendance statuses: Late, Leave, and Excused.
9. Open diary attachments for teachers and parents when the response includes them.
10. Translated Leave status on parent attendance.

Postponed features and features kept on the website are excluded from this build order.

---

## 10. Rules for the admin screens

- Use Bangla and English, and support the existing light and dark themes.
- Show amounts in taka with the ৳ sign.
- Keep forms short. Put optional fields behind **More details**.
- Confirm actions that affect parents or records: publishing results, marking a student as left, resetting a QR code, and approving leave.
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
- Admin account, password, language, theme, settings, and sign out belong in **Profile**, arranged as grouped rows like the current profile screen. School profile editing stays on the website.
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
