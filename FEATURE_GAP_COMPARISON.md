# Feature Gap Comparison

**Our system:** Pathshala Bondhu — https://pathshalabondhu.top  
**Other system:** Edufy / Biddalay — https://hyga.biddalay.net  
**Sources:** `PATHSHALA_BONDHU_FEATURE_LIST.md` and `OTHER_SYSTEM_FEATURE_LIST.md`  
**Audit date:** 19 Dec 2026  
**Scope:** School-admin web panels. Teacher, parent, and student mobile apps were not clicked through on either product. A feature listed as missing means it was not seen in that product’s audited admin panel.

This file has two lists:

1. Features Edufy has that Pathshala Bondhu can add
2. Features Pathshala Bondhu has that Edufy does not show

Partial matches are kept separate so a simpler existing screen is not treated as a full copy of the other product.

---

## 1. Snapshot

| Area | Pathshala Bondhu | Edufy |
|---|---|---|
| Admission | Single add-student and admission-with-fees forms | Full student profile, bulk admission, public online admission |
| Academic structure | Class, subject, session | Class, section, shift, class teacher, subject teacher, student subjects, rooms |
| Attendance | Manual student/teacher attendance + QR cards and scanner | Manual + biometric/device attendance, richer reports |
| Fees | Class monthly fee, admission/other fees, unpaid list | Fee heads, schedules, fines, waivers, generation, many reports, online payment |
| HR | Teacher records, teacher attendance, teacher salary expense | Full HRM, payroll, payslip, resign/rejoin, proxy teachers |
| Exams | Exam names, grade systems, marks, GPA, marksheet, publish | Sub-exams, seat plan, invigilator, extra marks, tabulation, analysis |
| Teaching tools | Question bank, question paper PDF, online exams, class diary | Study-activity tracking, lesson plan, discipline cards |
| Communication | Push / SMS / both, class or individual recipients | SMS templates, logs, resend, SMS from many screens, email SMTP |
| Cards | QR attendance cards with 10 designs | ID, admit, seat-plan, guardian, employee, testimonial, custom certificates |
| Office extras | Invoice designer, TC register | Library, inventory/sales, visitors, funds/donations, website CMS |
| Access control | School admin panel + platform roles outside this tenant | Users, roles, web permissions, app module permissions |

---

## 2. Missing in Pathshala Bondhu — present in Edufy

These are the features to consider adding. Each item includes how Edufy runs it.

### 2.1 Dashboard extras

| Feature | How Edufy works |
|---|---|
| Today’s attendance snapshot | Students and staff present / absent / on leave / late today |
| Salary disbursed today | Today’s salary payment total |
| SMS balance and provider | Remaining SMS credit and provider name on the dashboard |
| Online admission applications | Count of public applications waiting |
| Student leave requests | Pending student leave on the dashboard |
| Birthdays today | Student and teacher/employee birthdays, with downloadable birthday-card images and a Send SMS shortcut |
| Fund balance | Current donation/fund balance |
| SaaS billing banner | Last payment date, days left, Pay here |

### 2.2 Admission and student profile

| Feature | How Edufy works |
|---|---|
| Full student identity | First / middle / last / nick name, gender, date of birth, email, mobile, other phone, religion, nationality, birth certificate no, passport no |
| Present and permanent address | Country, division, district, upazila/thana, holding, road, village, ward, post office, postal code, “same as present” |
| Health record | Blood group, emergency medical action, medical history, height, weight, special-student flag |
| Section, shift, status, exit | Admission class/section/shift and current class/section/roll/shift; status, exit date, exit reasons |
| Billing start date | Month from which that student’s fees start counting; billing history |
| Previous school and board exam | Previous institution, class, roll, result; board exam name, board, year, roll, registration no, GPA |
| Guardian / relative record | Father/mother details stored on the student; relatives report |
| Admission SMS | Optional SMS to guardian after save, if SMS balance exists |
| Bulk admission | Spreadsheet rows for a session/class/section, with optional father/mother name, mobile, photo, and extra fields; save all |
| Online admission | Public applications with filters for session, class, gender, status, payment, gateway, date. Admin can receive payment, send SMS, change status, print admit card |
| Admission form setup | Instructions for blank downloaded form or online page; download blank form; Template 1 / Template 2 |
| Online form fee | Form fee by session and classes, effective dates, discount % and discount dates, gateway payable amount |
| Form fee payments | Track online form-fee collections |
| Rich student list filters | Session, class, section, status, shift, gender, age, religion, birth month/date, admission date range, blood group, unique ID, sort |
| Bulk student update | Filter students, then bulk-change session, class, section, roll, unique ID, shift; copy first row down |
| Bulk billing-date update | Change each student’s fee start date in bulk |
| Student reports | Relatives list, class/section student record, board results history, promotion history |
| Student list actions | Send SMS, SMS logs, assign fee subcategory, change password, download report |

Pathshala Bondhu today: add student, admission with parent and fee lines, search/filter by status and admission date, print admission, student profile with results/marksheet/TC.

### 2.3 Academic structure

| Feature | How Edufy works |
|---|---|
| Sections | Serial + name; attach sections and shifts to a class; default section/shift |
| Shifts | Class can run in more than one shift, with a shift routine |
| Class age range | Min/max age, optional subject flag, class level, previous class |
| Class teacher | Assign class teacher by session/class/section; import from another session; PDF |
| Class subjects | Assign subjects to class/session; drag marksheet serial; import/export between sessions/classes |
| Subject teachers | Assign teacher to class-section-subject; import from another session |
| Student-wise subjects | Compulsory and optional subjects per student |
| Teacher-wise subjects | Subjects grouped by teacher |
| Rooms | Room name, seat capacity, active flag, room and seat totals |
| Room seat layout | Seat plan layout for a room |
| Named routine periods | Period name with start/end; bulk add |
| Teacher routine view | One teacher’s timetable, downloadable |
| Day and room-wise routine | Routine and room schedule by day |
| Class-wise weekend | Weekend days per class, effective from/to |
| Hijri / custom session | Session type English, Hijri, or custom, with start/end and default session |

Pathshala Bondhu today: class name + numeric value, subjects assigned to classes with a grade system, sessions with a current flag, class routine with teacher/room/tiffin, exam routine with PDF.

### 2.4 Attendance depth

| Feature | How Edufy works |
|---|---|
| In/out time on student attendance | Mark in/out and status; shows class start/end, punches, photo |
| Attendance SMS | Send SMS from take-attendance |
| Attendance change requests | Review requested changes: from/to date, current vs requested field, approved by |
| Leave from attendance screen | Apply leave with type, dates, file, reason while taking attendance |
| Attendance occurrence | Record a one-off attendance issue with reason |
| Student-wise attendance history | One student’s history |
| Date-wise and all-student reports | Daily class report and combined report |
| Blank attendance sheet | Printable empty sheet for manual marking |
| Exam-wise attendance | Attendance summary on exam dates |
| Attendance lock rules | Take attendance in class time; one-time submission; past-day attendance cannot be edited |
| Rich employee attendance | Office in/out vs actual in/out, working hours, late time, early leave, weekend, overtime real/approved, punches; update in/out, clock out, SMS |
| Employee-wise and date-wise staff reports | One employee history and daily staff report |
| Overtime and late rules | Edit after overtime approval; edit previous-month timing; late, early-out, overtime management |
| Attendance devices | Register biometric/card devices: type, serial, IP, port, face/card/finger, student or staff use, assign to class/section |
| Device users | Enroll students/staff, map enroll numbers, authentication method, cancel enrollment, remove fingerprint |
| Device attendance settings | Push/pull logs, device SMS, geo area name + radius in meters, manual vs device, default vs shift-wise |

Pathshala Bondhu today: class+date student marking (Present / Absent / Late / Leave), teacher check-in/out, monthly reports, QR card design/print, camera or handheld scanner, attendance source and marked-by.

### 2.5 Fees, fines, waivers, online payment

| Feature | How Edufy works |
|---|---|
| Fee category and subcategory | Top-level heads, then named fee items under a head; single or bulk add |
| Payment schedules | Fee periods by session range, fee type, payment type, all vs specific students, optional fund posting, generation date, SMS on generate, class-wise amounts, copy due days, import from another session |
| Student fee mapping | Map selected students to a fee item and periods |
| One collection screen | Load a student’s receivable lines, add one-time fee or fine, receive with date/time/receipt no, SMS, admin copy and student copy, payment history |
| Delete payment with remarks | Deleted-by and deleted-at kept |
| Fine setup | Amount or percentage; incremental fine by days; max fine; attendance-based fine; date ranges; all or selected classes |
| Waiver setup | Amount waiver by session/fee/class; can use exam GPA range, minimum attendance %, or gender; all or specific students |
| Manage fee generation | View generated periods; delete unpaid generated fees and fines |
| Fee reports | Invoices, receipts, student-wise due, class-wise due, date-wise payments, subcategory summary, class-wise summary, student-wise summary, collection summary, generations, student-wise waivers |
| Fee settings | Manual invoice generation, due reminder SMS, advance/recurring payment in student portal, show/hide due and payment time on receipt, receipt remarks, Advance or Basic receipt template |
| Payment gateways | SSLCommerz, bKash, Nagad, aamarPay, Foster, Walletmix; sandbox/live; student fee and/or online admission |

Pathshala Bondhu today: one monthly fee amount per class, monthly fee records with discount, unpaid/not-billed list, admission and other fee collection, PDF receipts, invoice customizer, expenses.

### 2.6 Funds and donations

| Feature | How Edufy works |
|---|---|
| Fund category and funds | Named funds under a category, active/inactive, bulk add |
| Donor register | Donor list |
| Collection / deduction / transfer | Receipt no, optional manual receipt, date, donor details, fund, amount, purpose, SMS, cash/bank; fund-to-fund transfer |
| Donor reports | Donor-wise collection and donor balance |
| Fee-to-fund posting | A fee schedule can post amounts into a fund |

### 2.7 HRM and payroll

| Feature | How Edufy works |
|---|---|
| Employee register | Filter by department, position, status, joining date; photo, username, emp ID, DOB, NID, mobile, in/out, parents, unique ID, email, address, blood group |
| Full employee profile | Gender, phones, billing start, department, type, position, attendance devices, signature image, addresses, family, NID, education, experience, references |
| Weekend and pay-head assignment | Per employee weekend days, in/out time, assigned pay heads |
| Online recruitment | Public job applications, vacancy counts, custom form text, website show/hide |
| Pay heads and payment types | Earnings/deductions and how salary is paid |
| Payroll setup | Named payroll, type, payment type, issue date, pay heads as amount or percentage, billing periods |
| Positions and billing periods | Job positions and salary periods |
| Resign rules | Checklist shown during resignation |
| Resignation and termination | Letter date, end date, reason, good/bad activities, salary paid, assets returned, history |
| Rejoin | Rehire a previously left employee |
| Payslip manager | Generate/view/regenerate/skip, PDF, cancel, full or partial pay, pay-from account, SMS, payable/paid/left, update pay heads on a payslip |
| Salary reports | Overall, employee-wise, period-wise, date-wise generations |
| Payslip attendance fees | Generate with late fee, early-out fee, overtime fee |
| Proxy teachers | Per class/section/subject fee per subject or per hour; generate daily log from routine; assign available proxy; recommend / not taking; PDF; manual payment; receipts; overview, daily, teacher, absence-trend reports |

Pathshala Bondhu today: teacher name, email, password, photo, department, specialization, hire date, bio; teacher attendance; expense type Teacher Salary linked to a teacher.

### 2.8 Leave extras

| Feature | How Edufy works |
|---|---|
| Position-wise leave | Assign leave category and leave count to each job position |
| Separate apply and approve screens | Staff apply; admin approves/declines with approved/pending/declined/total counters |
| Student leave apply by admin | Session, class, section, student, type, dates, attachment, subject, reason |
| Leave reports | Employee entitled vs taken; student leave report |
| Leave attachment | File upload on student leave |

Pathshala Bondhu today: one leave module for teachers and students, types with days per year, balances, weekly holidays excluded, approve marks attendance as leave, cancel unmarks those days.

### 2.9 Notices, documents, calendar

| Feature | How Edufy works |
|---|---|
| Notice types | Configurable notice categories |
| Rich notice | Date, type, audience, text color, session, class, section, specific students/employees, ordered by, checked by, active from/to, title, description; auto-notify on create |
| Document publish | Upload for students or employees, targeted by session/class/section/shift/student/subject; type, publish date, effective to |
| Events and holidays | Audience all/class/specific students or employees; start/end, type, color, details, full-day flag |
| My Notes | Personal notebook with title, content, empty pad download |

Pathshala Bondhu today: notifications with category, Push / SMS / both, recipients all / class / individuals, history with read state.

### 2.10 Study activity and discipline

| Feature | How Edufy works |
|---|---|
| Activity status values | Serial + name used when tracking homework/classwork |
| Daily activity definitions | Named activities; optional link into exam extra marks; bulk add |
| Lesson plan | Session/class/section/subject, submission date, activity, topic, total marks, pass mark, attachments |
| Assign and track | Assign activities, import from lesson plan; on a date load students and mark status |
| Activity reports | Summary, date-wise history, per-student history |
| Disciplinary cards | Card name, positive or negative marks, color, reason; bulk add |
| Discipline track and approval | Record occurrence by date/student/card; history; bulk approve pending items |
| Extra marks from activity/discipline | Convert attendance, discipline cards, and activity into exam marks |

Pathshala Bondhu today: class diary with subject, teacher, dates, description, attachment, status; parents read the diary in the app.

### 2.11 Exam operations and result depth

| Feature | How Edufy works |
|---|---|
| Grade by percentage | Serial, name, from %, to %, point, remarks |
| Sub exams | Parts of an exam such as written, MCQ, practical, and marking type |
| Exam schedule publish | Session/exam/rooms, subject date/time; publish schedule for all classes; publish seat plan |
| Exam seat plans | Seat plan list by session/exam; seat-plan cards |
| Room invigilator | Assign teachers to rooms by exam/date/time |
| OMR / exam front page | Class, exam, copies, editable names, subject codes, theme, download all |
| Marks distribution | Per session/class/exam set subject marks; import or duplicate setup |
| Marks entry by subject | Session, exam, class, section, subject; view with or without marks |
| Publish / lock marks | Publish or lock by session/exam/class/section |
| Extra marks | Attendance marks, discipline marks, activity marks; publish/lock extra marks; extra marking summary |
| General ability | Ability names; class-wise setup; enter ratings on the marksheet |
| Marksheet setup | Working days by session/class; marksheet head subjects; configure by session/class/exam; clone to another session |
| Marksheet publish | Publish date and optional notification; published marksheet goes to the student app |
| Cumulative marksheet | Combine multiple exams; clone setup; view combined marksheet and tabulation |
| Fee clearance before marksheet | Setting to require fee clearance |
| Result reports | Marks-entry report, tabulation sheet, subject-wise marks, duplicate merit positions, result analysis, cumulative tabulation |
| Promotion extras | Promote by student ID, roll, or name; show GPA, grade, promoted / not promoted; cannot depromote; promotion history |

Pathshala Bondhu today: exam names, grade systems by mark range and GPA, enter marks by class/year/exam, auto GPA/grade, marksheet, publish/unpublish by class or student, ranked promotion with stay-back.

### 2.12 SMS and email operations

| Feature | How Edufy works |
|---|---|
| Dedicated send SMS | Send to numbers with message length counter |
| SMS templates | Templates by type and audience |
| SMS logs | Filter by date, user type, sender, status, session/class/student; resend |
| SMS from operations | Admission, attendance, fees, library due books, birthdays, many list screens |
| SMS provider settings | Provider, username, password, sender ID; dashboard balance |
| Auto birthday SMS | Setting |
| Email SMTP setup | Protocol, host, port, username, password, from name/email, encryption |

Pathshala Bondhu today: notification channel Push Only, SMS Only, or Push + SMS.

### 2.13 Accounting

| Feature | How Edufy works |
|---|---|
| Chart of accounts | Cash/bank, expense, income, payable, owner contribution/drawing |
| Income and expense vouchers | Date, cash/bank account, one or more categories and amounts |
| Manual journal | Date, description, debit/credit lines |
| Cash book | Date-range cash book covering fees, funds, sales, salary, purchase, other |
| Account balances | Heads balance, all accounts balance |
| Profit and loss | Income, expense, net profit; compare P&L periods; compare cash books month to month |

Pathshala Bondhu today: dashboard income/expense and fee collection, expense list with PDF, monthly fee totals.

### 2.14 Cards, certificates, academic services

| Feature | How Edufy works |
|---|---|
| Card templates | Default templates for student ID, admit card, seat plan, guardian card, testimonial, employee ID, TC |
| Student ID cards | Choose any 6 printed fields, issue/valid dates, fonts, colors |
| Admit cards | Layout variants, page size, exam, instructions, subject code, colors |
| Seat plan cards | Exam name/year, serial print |
| Testimonial | Student testimonial certificates |
| Guardian cards | Guardian access cards |
| Employee ID cards | Choose any 5 fields, issue/valid dates, colors |
| Custom certificates | Template for student or employee; optional exam result; principal / class teacher / exam controller signatures; background and border |
| Academic services tracking | Named services and issue history |

Pathshala Bondhu today: QR attendance student cards, TC issue/print/settings.

### 2.15 Front office

| Feature | How Edufy works |
|---|---|
| Visitors | Type: student-related, employee, honourable person; photo, contact, occupation, relation, reason; visitor register |
| Honourable persons | VIP/guest profile with biography and relations to students/staff |

### 2.16 Library

| Feature | How Edufy works |
|---|---|
| Catalog | Category, shelf, author, book title, book no, edition, ISBN, publisher, copies, cost, language, purchase date, condition, status |
| Issue / return | Issue to student or employee; issue date, due date, return date, remarks; due-student list; SMS reminder |

Pathshala Bondhu today: year’s book list by class and subject (title, author, publisher, edition, mandatory), PDF. That is a textbook list, not a lending library.

### 2.17 Inventory, purchase, and sales

| Feature | How Edufy works |
|---|---|
| Items | Category, unit, purchasable/saleable, selling price, stock tracking, opening qty/cost, warehouse |
| Purchase | Supplier type, suppliers, purchases, bills, receipts, payments |
| Sales | Customer type, customers (walk-in, student, or employee), sales, invoices, payments, SMS |
| Stock control | Warehouse, adjustment reason, stock adjustment, item ledger, item transactions, warehouse transactions |

### 2.18 Users, roles, settings, website, logs

| Feature | How Edufy works |
|---|---|
| Users | Username, password, email, linked employee, user type, role, default session; bulk password and session update |
| Roles | Role name and active status |
| Web permissions | Per role: full / none / view / add-edit-delete; fine actions such as send SMS or change student status |
| App module permissions | Enable/disable mobile app modules |
| Payment and default settings | Gateway config; attendance, fees, marksheet, payslip, proxy, activity, online admission, notifications, sample data |
| Institute settings depth | EIIN, established year, tag line, school type, principal, watermark, principal signature, banner, SMS credentials, contact persons, Facebook/YouTube |
| Website CMS | Theme templates; banners, about, principal message, teachers, admission, gallery, achievements, committee, FAQ, blog/events, notices, academic fees, class routine, exam result, contact |
| Activity logs | Web menu usage with role, IP, country, location; app users and app logs |
| In-app tutorials | Per-module How to use, with learning-log percentage |
| AI assistant | Ask today’s numbers, look up a student, find a page |
| List export options | PDF/Excel with page size, orientation, serial column, blank columns |
| Multi-language beyond EN/BN | English, Bangla, Arabic, Urdu, Turkish |

Pathshala Bondhu today: profile, password, school name/email/phone/address/zila/upazila/logo, media library, EN/BN, dark/light mode.

---

## 3. Partial matches — Pathshala Bondhu has a related feature, with less depth

Use this list when adding a feature so the existing Pathshala Bondhu flow stays intact.

| Topic | Pathshala Bondhu today | Edufy extra depth |
|---|---|---|
| Admission | Student + parent + admission fees | Full biodata, bulk, online public admission, form fee |
| Student list | Search, status, ID, roll, class, left-on | Many demographic filters, SMS, password reset, bulk update |
| Parents | Dedicated parent ID, phone search, sibling link | Guardian data lives mainly on the student/relative reports |
| Teachers | Teacher profile used by attendance, routine, diary, questions | Full employee HR file |
| Classes | Name and numeric value | Sections, shifts, age range, previous class, class teacher |
| Subjects | Subject + code + grade system + classes | Class-subject serial, subject teachers, optional subjects per student |
| Sessions | Title and current flag | English/Hijri/custom, start/end, default session |
| Exams | Named exams, active flag | Serial, sub-exams, schedule publish, seat plan, invigilator, OMR cover |
| Grades | Grade systems by max marks and mark ranges | Percentage from-to scale |
| Marks | Load class students, enter marks, GPA | Subject-wise entry, distribution, lock, extra marks, tabulation |
| Marksheet | Per student per exam | Setup, heads, cumulative, fee-clearance rule, publish notification |
| Promotion | Ranked by exam marks, eligible vs stay back, new session | Promote by ID/roll/name, GPA/PS-PC flags, promotion history |
| Class routine | Day, subject, teacher, time, room, tiffin, PDF | Named periods, teacher view, room view, shift routine, import session |
| Exam routine | Exam + class, subject date/time/room, PDF | Schedule publish, seat plan, exam attendance |
| Student attendance | Status + remarks + monthly % + QR | In/out, devices, blank sheet, exam-wise, change requests, locks |
| Teacher attendance | Check-in/out, monthly % | Working hours, late, early leave, overtime, weekend |
| Leave | Types, balances, attendance sync | Position-wise quota, attachments, dedicated reports |
| TC | Register, settings, cancel, dues, last-day effects | Card-template TC with published exam name |
| Notices | Push/SMS notification with category and audience | Notice types, active dates, ordered/checked by, documents, events calendar |
| Fees | Monthly class tuition + other fees | Multi-head schedules, fines, waivers, generation, online pay |
| Receipts | 10 templates + color/signature/drag-drop builder | Advance/Basic receipt templates |
| Expenses | Amount, date, type, teacher salary | Expense vouchers posted to cash/bank accounts |
| Dashboard fees | Collected vs due, month table, collection rate | Today’s collection, SMS balance, fund balance |
| SMS | Channel on notifications | Templates, logs, resend, operational SMS, birthday SMS |
| Student cards | QR attendance cards, 10 styles, reset QR | ID cards with chosen fields, admit cards, guardian cards |
| Book list | Class textbook list + PDF | Full library catalog and issue/return |
| School profile | Name, contact, zila/upazila, logo | EIIN, principal, signature, banner, social links, SMS provider |
| Diary | Class diary with attachment for parents | Lesson plan + daily activity tracking with marks |

---

## 4. Missing in Edufy — present in Pathshala Bondhu

These are Pathshala Bondhu features that the Edufy admin audit did not show.

### 4.1 Question bank and papers

| Feature | How Pathshala Bondhu works |
|---|---|
| Question bank | Questions by class, subject, exam, teacher, year, type, difficulty |
| Question types | MCQ, True/False, Matching, Fill in Blank, Short Answer, Math Problem, Creative (CQ), Essay |
| Rich question editor | Bold, italic, underline, superscript, subscript, lists, alignment, image |
| Marks, difficulty, time, explanation | Easy/medium/hard, optional time limit, correct option, explanation |
| Generate PDF from selected questions | Select questions, choose exam, Generate PDF |
| Saved question papers | Title, class, subject, exam, total marks, total time; view, edit, delete, PDF |

Edufy exam tools cover schedule, seat plan, OMR front page, and marks. The audited Edufy panel did not show a question bank or printed question-paper builder.

### 4.2 Online exams

| Feature | How Pathshala Bondhu works |
|---|---|
| Create online exam | Title, class, optional subject, session, open/close time, duration, pass marks, negative marks |
| Result visibility | Right after submit, or after the exam closes |
| Shuffle | Shuffle questions and options per student |
| Build from question bank | Pick and order questions; lock class/subject/questions after students start |
| Draft / publish | Save draft or save and publish; states Draft, Upcoming, Live now, Ended |
| Share | Link, WhatsApp, QR; student enters Student ID on `/exam/{token}` |
| Attempts | Submitted / writing / not taken; score, correct/wrong/skipped; view answers; reset attempt |

### 4.3 QR smart attendance

| Feature | How Pathshala Bondhu works |
|---|---|
| Card design | 10 styles, vertical or landscape, primary color, live preview |
| Student cards | Filter class, roll range, search; logo, photo, ID, class, roll, parent, address, QR |
| Print cards | Print or save PDF |
| Reset QR | Old card stops working |
| Scanner | Camera, handheld scanner, or typed code; marks present for today; today’s scan count |

Edufy attendance devices are biometric/card hardware with enroll numbers. Pathshala Bondhu’s version is printable QR cards plus a web scanner.

### 4.4 Parent accounts

| Feature | How Pathshala Bondhu works |
|---|---|
| Parent register | Father/mother name and job, parent ID, phone, address, email, generated password |
| Parent details | Linked children with class and roll |
| Parent ID login | Parents use parent ID in the mobile app; one parent can have more than one child |
| Admission parent search | Find existing parent by phone or parent ID, or create a new parent on admission |

### 4.5 Class diary and textbook list as parent-facing academic content

| Feature | How Pathshala Bondhu works |
|---|---|
| Class diary | Session, class, subject, teacher, diary date, submission date, title, description, attachment up to 10MB, status |
| Book list | Class, subject, book, author, publisher, edition, year, mandatory flag, PDF |

Edufy has document publish and study-activity tracking. The audited panel did not show this parent-facing diary + year’s book list pair.

### 4.6 Monthly tuition model and collection dashboard

| Feature | How Pathshala Bondhu works |
|---|---|
| Monthly fee amount per class | One active amount per class |
| Monthly fee record | Student, month, year, amount, discount, status, paid date, before-admission flag |
| Unpaid and not-billed list | Filter class/student/roll/month/year; jump to collect |
| Dashboard fee math | Collected vs due from admission month through selected month; collection rate; month-wise account table; unpriced-class warning |
| Admission fee lines | One or more fee type + amount on new admission |

Edufy’s fee engine is broader. Pathshala Bondhu’s monthly-tuition workflow and collection dashboard are distinct.

### 4.7 Invoice / receipt designer

| Feature | How Pathshala Bondhu works |
|---|---|
| 10 receipt templates | Traditional, Government, Classic, Modern, Madrasa, Primary, College, Coaching, Premium, Simple |
| Style editor | Colors, fonts, sizes |
| Drag-and-drop builder | Header, title, invoice info, items table, signature, footer, text, QR, divider |
| Signature settings | Choose which signatures print |

### 4.8 Transfer certificate register

| Feature | How Pathshala Bondhu works |
|---|---|
| TC register | TC no, leaving/issue date, dues, status, cancel reason |
| Issue flow | Class then student; dues warning; last day at school; from the next day the student is off attendance, promotion, and new monthly fees |
| TC settings | Bangla or English; school name, address, title, intro, closing, three signatures; live preview |
| Cancel | Cancel with reason; cancelled print watermark |

### 4.9 Ranked promotion and result publish per student

| Feature | How Pathshala Bondhu works |
|---|---|
| Ranked promotion | Ranking exam, eligible vs stay back, target class, new session |
| Partial publish | Publish or hide selected students; class result can be partially published |
| Auto student ID | Unique student ID used as login prefix |
| Grade system per subject | Subject max marks copied from the chosen grade system |

### 4.10 Product and UI extras

| Feature | How Pathshala Bondhu works |
|---|---|
| Dark / light mode | Panel theme toggle |
| EN / BN switch | Office UI language |
| Auto credentials | Generated student ID, parent ID, teacher email/password |
| School media library | Upload school images |
| Zila / upazila lists | Used on school address |
| Public product site | Bangla/English landing, office vs app roles, plan prices, demo CTA |
| Notification read history | History with type and read/unread |
| WhatsApp share for online exams | Share exam link on WhatsApp |

---

## 5. Shared core already in both

Both school-admin panels already cover:

- Admin login and school dashboard
- Student add/list and admission date
- Teacher/staff records
- Classes, subjects, sessions, exams, grades
- Class routine and exam routine
- Student attendance and staff attendance, with monthly views
- Leave for students and staff, with approve/reject
- Transfer certificate
- Notices / notifications, including SMS as a channel
- Fee collection and receipts
- Expenses
- Marks entry, marksheet, result publish
- Student promotion
- School name, contact, logo
- Companion apps for teachers and parents/students (neither app was opened in these audits)

---

## 6. Suggested add order for Pathshala Bondhu

This order follows school-office impact. It is a build sequence, not a claim that every Edufy module is required.

### First wave — daily office gaps

1. Richer student profile: gender, DOB, religion, blood group, address, previous school, status/exit
2. Sections (and shift if the school uses shifts)
3. Bulk admission and bulk student update
4. Student-wise, date-wise, and blank-sheet attendance reports
5. Fee heads beyond monthly tuition: schedules, one-time fees, fines, waivers, due reports
6. SMS templates, sending logs, and resend
7. Users, roles, and menu permissions

### Second wave — exam and academic control

8. Sub-exams and subject-wise marks entry
9. Marks distribution, publish/lock
10. Tabulation sheet, subject-wise marks, result analysis
11. Admit cards, seat plan, invigilator
12. Class teacher, subject teacher, student optional subjects
13. Rooms and teacher routine view
14. Promotion history

### Third wave — institution operations

15. HR employee file, payroll, payslip
16. Accounting: chart of accounts, vouchers, cash book, P&L
17. Library issue/return
18. ID cards, employee cards, testimonials, custom certificates
19. Events and holidays calendar, document publish
20. Online admission and payment gateways
21. Activity logs
22. Website CMS
23. Funds/donations
24. Inventory/sales
25. Visitors / front office
26. Biometric devices, if the school will use hardware
27. Proxy teachers
28. Study-activity tracking and discipline cards
29. In-app tutorials and dashboard birthdays / SMS balance

Keep Pathshala Bondhu strengths while adding: question bank, online exams, QR cards, parent IDs, diary, book list, invoice designer, TC register, monthly-fee dashboard.

---

## 7. Notes

- Comparison uses the two audited feature-list files only.
- Mobile apps on both sides may contain extra screens that the admin panels did not show.
- Edufy tutorials and default settings were used to describe how Edufy features work.
- Pathshala Bondhu platform routes (schools, plans, marketers, app versions) sit outside the school-admin menu and are left out of the school-feature gap lists.
- No student names, phone numbers, or login secrets are included.
