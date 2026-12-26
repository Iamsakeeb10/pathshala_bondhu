# Pathshala Bondhu Mobile App Feature List

**App:** Pathshala Bondhu  
**Audit date:** 25 Dec 2026  
**Source:** Current Flutter mobile app (`lib/features`, routing, and role home screens)  
**Roles:** Parent, Teacher, Admin (also accountant and staff accounts on the staff login)

This list describes features that the mobile app currently shows. Some items depend on the school plan, staff permissions, or the school’s module menu.

Plan-gated features (hidden when the plan does not include them):

- Smart / QR attendance
- Leave management
- Student progress

Chat is implemented in code and is turned off for this release (`AppFeatures.chatEnabled = false`).

---

## Shared (all signed-in roles)

- Splash screen and first-launch onboarding
- Login, with parent and staff tabs
- English and Bangla
- Dark mode
- Header appearance: auto, morning, afternoon, or evening
- Push notification permission and settings
- Notices / inbox, with unread count, mark read, and mark all read
- Profile details, edit profile, and change password
- Settings: language, theme, notification settings, contact us, privacy policy, terms and conditions, app version
- Account deletion request (opens the deletion page)
- Logout
- No-internet overlay
- Forgot-password help text on login (school office reset)

---

## Parent

**Login:** phone number and password. If several parent accounts share a phone, the app asks which account to use.

**Bottom tabs:** Home · My children · Notices · Profile

### Home

- Greeting and selected-child chip (class and roll)
- Optional student-progress score card
- Today overview: attendance rate, fees due, latest result, diary count
- Shortcuts to every parent module
- Pull to refresh

### My children

- List of linked children
- Select the active child used by other records
- Open attendance, fees, results, diary, class routine, exam routine, books, progress, and leave for that child

### Attendance

- Month picker
- Daily records with present, absent, late, leave, and excused
- Summary: present, absent, late, and attendance rate

### Fees

- Academic-year monthly fees for the selected child
- Unpaid months and due amount
- Paid months and paid total
- Unpaid / paid status per month

### Results

- Exam results for the selected child
- Semester and annual results when available
- Total marks, GPA, grade, pass / fail
- Subject-wise marks and GPA

### Class diary

- Published diary entries for the selected child
- Diary date and submission date
- Open attachments

### Class routine

- Weekly class routine grouped by day, today first
- Period time, subject, teacher, and room when available

### Exam routine

- Exam dates and times for the selected child
- 12-hour clock times

### Books

- Book list for the selected child’s class
- Subject, author, publisher, edition, and mandatory flag

### Student progress *(plan-gated)*

- Daily, weekly, or monthly progress for the selected child
- Score, class rank, and days rated
- Criteria, daily scores, teacher notes, and top students
- Date picker

### Child leave *(plan-gated)*

- Leave types with used and remaining days
- Apply for leave: child, type, start and end date, reason
- Application list with pending, approved, rejected, and cancelled
- Cancel a pending request

### Teachers directory

- Search and filter teachers
- Teacher detail: department, specialization, email, bio
- Shown when the directory API is available for that school

### Profile extras

- Parent personal information (father / mother name, jobs, phone, address)
- Teachers directory link
- Notices tab for school messages (fees, attendance, results, announcements, urgent)

---

## Teacher

**Login:** staff tab, email and password. Teacher accounts open the teacher dashboard.

**Bottom tabs:** Home · Class · Diary · Profile

### Home

- Greeting and next class card, with a shortcut to take attendance
- Today overview: classes today, assigned classes, diaries, drafts
- Teaching tools shortcuts
- Pull to refresh

### Class tab

- Assigned classes
- Start class attendance
- Open student progress for a class when that plan feature is on

### Class attendance

- Choose class and session
- Mark each student present, absent, late, leave, or excused
- Mark all present
- Remarks per student
- Attendance history for the class
- Submitted attendance cannot be silently overwritten

### Class diary

- List diaries with search and filters
- Draft and published status
- Create, edit, view, and delete a diary
- Fields: class, subject, session, diary date, submission date, description, attachment
- Publish or save as draft
- Open attachments

### Question bank

- List, search, and filter questions by class, subject, type, and difficulty
- Create, view, edit, duplicate, and delete questions
- Question types: MCQ, true/false, short answer, essay, matching, fill in the blank, math problem, creative
- Marks, correct answer, options, explanation, word limit, and stimulus where the type needs them

### My routine

- Weekly teaching routine by day
- Today’s class count
- Period time, class, subject, and room

### My attendance

- Own attendance records by date
- Mark or update attendance: present, absent, or leave
- Check-in time, optional check-out time, and remarks
- View a past record

### QR attendance *(plan-gated)*

- Scan a student QR card with the camera or by entering the code
- Today’s scans and personal scan history
- Result for present, already marked, or invalid card

### Student progress *(plan-gated)*

- Choose class and date
- Rate students, add a note, clear a rating, and save
- Top students for the class
- Unsaved-change warning

### My leave *(plan-gated)*

- Leave types with used and remaining days
- Apply for leave: type, start and end date, reason
- Application list with pending, approved, rejected, and cancelled
- Cancel a pending request

### Parents directory

- Search parents
- Parent detail: mother name, phone, address
- Call a parent

### Profile extras

- Teacher personal information (name, email, department, specialization, bio)
- Parents directory link
- Notices from the school

---

## Admin

**Login:** staff tab, email and password. School admin, accountant, and staff accounts open the admin panel. The drawer and tabs follow the account’s plan features, permissions, and menu.

**Bottom tabs:** Home · Students (if allowed) · Fees (if allowed) · Profile  
**Drawer groups:** Daily · People · Fees · Academics · Communication

### Home dashboard

- Greeting and school header
- Shortcuts: take attendance, scan QR, collect fee, dues, admit student, approve leave, student progress, send notice
- Today overview: active students, active teachers, today’s student and teacher attendance, fees collected today, pending leaves
- Needs attention: pending leaves, unpaid monthly fees, attendance not taken
- Fees overview: collected, due, this month, all-time totals
- This month: classes, subjects, new admissions, upcoming exams
- More overview: attendance rates, financial trend, admissions trend, students per class, recently joined, recent admissions
- Notification permission banner and inbox unread count

### Daily work

#### Student attendance

- Filter by class and section
- Mark present, absent, late, or leave
- Mark all present
- Save attendance, then optionally notify absent guardians
- Edit a saved record
- Attendance totals for the selected class

#### Teacher attendance

- Mark teacher attendance for a date
- Status, check-in, check-out, and remarks
- Edit a saved teacher attendance record

#### QR attendance *(plan-gated)*

- Camera scan or typed QR code
- Student QR cards by class
- Card token and link
- Reset a student QR card
- Scan result feedback

#### Leave requests *(plan-gated)*

- Student and teacher leave list, with filters for status and who the leave is for
- Leave detail
- Approve, reject, or cancel, with a decision note
- Enter leave for a student or teacher (optional approve on save)

### People

#### Students

- Search and filter students
- Student profile: ID, class, roll, session, gender, date of birth, admission date, guardian contact
- Call guardian
- Edit student
- Shortcuts: fee history, results, attendance records, leave requests, student progress
- Mark a student as left when transfer-certificate access is available

#### Admissions

- Admission list and search
- Admit a student: new or existing student, parent, class, roll, gender, admission date, fee lines
- Admission receipt, with copy and share
- Open a recent admission from the home dashboard

#### Parents

- Search parents
- Add or edit a parent
- Parent profile: ID, father / mother name, phone, email, jobs, address, linked children
- Call parent

#### Teachers

- Teacher list, search, and detail
- Designation, department, email, phone, joining date, salary when shown
- Call teacher

#### Employees

- Employee list, search, and detail
- Same contact fields as teachers, including call

### Fees and accounts

#### Collect fee

- Choose class and student
- Select due months
- Amount, discount, and paid date
- Save, then view or share the monthly fee receipt

#### Monthly fees

- Monthly fee records, search, and filters
- Open a receipt; copy or share

#### Dues

- Unpaid monthly fees
- Send a fee reminder by push, SMS, or both (when notification send is allowed)

#### Other fees

- Other / admission-style fee receipts
- Record a new other-fee collection with fee lines
- View, copy, and share the receipt

#### Fee reports

- Class report or student report for a year
- Paid and due months
- Share or copy the report

#### Fee types and class fees

- View fee types
- View class monthly fee amounts
- Set a class monthly fee from class details
- Add / edit of fee types and class fee amounts is currently off in the mobile v1 flags

#### Income and expenses

- Income from monthly, admission, and other fees
- Expense list, search, and filters by month and year
- Add an expense: amount, date, description, type, and teacher or employee when needed
- Share or copy the list

### Academics

#### Classes and batches

- Class list with student count and assigned subjects
- Create a class
- Assign subjects
- Set monthly fee

#### Exams and results

- Exam list; create and edit an exam (name, semester, active)
- Marks entry by subject or by student
- Result list and mark correction
- Publish or unpublish selected results
- Semester results overview when that data is available

#### Class routine

- Class routine by class and day
- Create or edit a period: class, subject, teacher, day, start, end, room

#### Exam routine

- View exam routine entries

#### Class diary

- View class diary entries

#### Question bank

- View, search, and filter questions
- Question detail: class, subject, exam, type, marks, difficulty, year, options, correct answer, explanation
- Creating and editing questions is on the teacher question bank

#### Student progress *(plan-gated)*

- Class progress list, toppers, and filters
- One student’s daily, weekly, or monthly progress, criteria, scores, and teacher notes

### Communication

#### Send notice

- Title and message
- Audience: all, teachers, students, class, or selected people
- Channel: push, SMS, or both
- Absence notice after attendance

#### Sent history

- Previously sent notices and delivery details

#### Inbox

- Received notifications, unread count
- Mark read, delete, and open sent notices

### Admin profile

- School and account header, role label (admin, accountant, or staff)
- Edit profile and change password
- Language, dark mode, and settings
- Logout

---

## Feature matrix

| Feature | Parent | Teacher | Admin |
|---|---|---|---|
| Login | Phone | Email | Email |
| Home dashboard | Yes | Yes | Yes |
| Children / class list | Children | Assigned classes | Students and classes |
| Attendance view | Child records | Class + own attendance | Student and teacher |
| Take / mark attendance | — | Class + own check-in | Student and teacher |
| QR attendance | — | Plan-gated | Plan-gated |
| Fees | View dues and paid months | — | Collect, dues, reports, receipts |
| Results | View | — | Marks, GPA, publish |
| Class diary | View | Create, edit, publish | View |
| Class routine | View | Own weekly routine | View, create, edit |
| Exam routine | View | — | View |
| Books | View | — | — |
| Question bank | — | Full create / edit | View |
| Student progress | View (plan) | Rate and save (plan) | View (plan) |
| Leave | Apply for child (plan) | Apply for self (plan) | Approve / enter (plan) |
| Directory | Teachers | Parents | Parents, teachers, employees |
| Notices | Receive | Receive | Send, history, inbox |
| Admissions | — | — | Admit and receipts |
| Income and expenses | — | — | View and add expense |
| Profile and settings | Yes | Yes | Yes |

---

## Currently off or website-only on mobile v1

These exist on the school website or in leftover app code, and are not part of the current mobile feature set:

- In-app chat
- Online exams and question-paper PDF
- Transfer certificate register (admin can mark a student as left when allowed)
- Student import
- Book-list management, subject master, academic session setup, promotion
- Leave types, leave balances, expense types
- Grade system, marksheet, admit card
- School profile, school media, invoice customizer
- Staff roles, staff access, and staff accounts
- Fee-type and class-fee add / edit forms
- Editing an admission or other-fee receipt after save
