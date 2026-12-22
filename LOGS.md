Restarted application in 4,989ms.
I/FLTFireMsgService( 7107): FlutterFirebaseMessagingBackgroundService started!
W/FLTFireMsgService( 7107): Attempted to start a duplicate background isolate. Returning...
I/flutter ( 7107): 📢 Created channel: General Notifications
I/flutter ( 7107): 📢 Created channel: Fee Payment
I/flutter ( 7107): 📢 Created channel: Attendance
I/flutter ( 7107): 📢 Created channel: Results
I/flutter ( 7107): 📢 Created channel: Announcements
I/flutter ( 7107): 📢 Created channel: Reminders
I/flutter ( 7107): 📢 Created channel: System Notifications
I/flutter ( 7107): 🔔 [NotificationPermission] Loaded state:
I/flutter ( 7107): hasRequestedPermission: true
I/flutter ( 7107): denialCount: 0
I/flutter ( 7107): status: NotificationPermissionStatus.granted
I/flutter ( 7107): 🔔 [NotificationPermission] Android SDK: 33
I/flutter ( 7107): 🔔 [NotificationPermission] Current status: NotificationPermissionStatus.granted
I/flutter ( 7107): 🔔 [NotificationPermission] State saved
[GoRouter] Full paths for routes:
├─/ (SplashScreen)
├─/onboarding (OnboardingScreen)
├─/login (LoginScreen)
├─/dashboard (DashboardScreen)
├─/admin (AdminShellScreen)
├─/settings (SettingsScreen)
│ ├─/settings/contact-us (ContactUsScreen)
│ ├─/settings/privacy-policy (PrivacyPolicyScreen)
│ └─/settings/terms-conditions (TermsConditionsScreen)
├─/notification-settings (NotificationSettingsScreen)
├─/profile/details (ProfileDetailsScreen)
│ ├─/profile/details/edit (EditProfileScreen)
│ └─/profile/details/change-password (ChangePasswordScreen)
├─/books (BooksScreen)
├─/routines (ClassRoutineScreen)
├─/exam-routines (ExamRoutineScreen)
├─/attendance (AttendanceScreen)
├─/fees (FeesScreen)
├─/results (ResultScreen)
├─/teacher-attendance (StatefulWidget)
├─/teacher/routines (TeacherRoutineScreen)
├─/teacher/smart-attendance (TeacherQrScreen)
├─/teacher/leaves (LeaveRequestsScreen)
├─/parent/leaves (LeaveRequestsScreen)
├─/teacher/diaries (TeacherDiaryListScreen)
│ ├─/teacher/diaries/create (CreateDiaryScreen)
│ ├─/teacher/diaries/:id (StatefulWidget)
│ └─/teacher/diaries/edit/:id (CreateDiaryScreen)
├─/parent/diaries (ParentDiaryScreen)
├─/notifications (NotificationScreen)
├─/teachers (TeachersScreen)
├─/parents (ParentsScreen)
├─/conversations (ConversationsScreen)
├─/chat-background (ChatBackgroundSelectionScreen)
├─/teacher-attendance-management (TeacherAttendanceListScreen)
├─/teacher-attendance/mark (MarkAttendanceScreen)
└─/question-bank (QuestionBankListScreen)
├─/question-bank/create (QuestionFormScreen)
├─/question-bank/edit/:id (QuestionFormScreen)
└─/question-bank/detail/:id (QuestionDetailScreen)
known full paths for route names:
splash => /
onboarding => /onboarding
login => /login
dashboard => /dashboard
admin => /admin
settings => /settings
contact-us => /settings/contact-us
privacy-policy => /settings/privacy-policy
terms-conditions => /settings/terms-conditions
notification-settings => /notification-settings
profile-details => /profile/details
edit-profile => /profile/details/edit
change-password => /profile/details/change-password
books => /books
routines => /routines
exam-routines => /exam-routines
attendance => /attendance
fees => /fees
results => /results
teacher-attendance => /teacher-attendance
teacher-routines => /teacher/routines
teacher-smart-attendance => /teacher/smart-attendance
teacher-leaves => /teacher/leaves
parent-leaves => /parent/leaves
teacher-diaries => /teacher/diaries
create-diary => /teacher/diaries/create
teacher-diary-details => /teacher/diaries/:id
edit-diary => /teacher/diaries/edit/:id
parent-diaries => /parent/diaries
notifications => /notifications
teachers => /teachers
parents => /parents
conversations => /conversations
chat-background => /chat-background
teacher-attendance-management => /teacher-attendance-management
mark-teacher-attendance => /teacher-attendance/mark
question-bank => /question-bank
create-question => /question-bank/create
edit-question => /question-bank/edit/:id
question-details => /question-bank/detail/:id
[GoRouter] setting initial location /
[GoRouter] Using MaterialApp configuration
[GoRouter] going to /admin
I/flutter ( 7107): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): 📤 Body: {device*id: [redacted]}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/me
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/notifications/unread/count
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/students?page=1&status=current
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/admissions?page=1
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/profile
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/notifications/unread/count
I/flutter ( 7107): 📥 Data: {success: true, unread_count: 0}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/profile
I/flutter ( 7107): 📥 Data: {success: true, data: {status: null}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFees: {current_page: 1, data: [{id: 18, student: Mou Rani, class: Class Four, month: December, payment_year: 2026, amount: 400, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 17, student: Rakib Hasan, class: Class Five, month: March, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 16, student: Rakib Hasan, class: Class Five, month: October, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 15, student: Rakib Hasan, class: Class Five, month: November, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 14, student: Rakib Hasan, class: Class Five, month: December, payment_year: 2026, amount: 500, discount: 100, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 11, student: Mim Akter, class: Class Four, month: January, payment_year
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/admissions?page=1
I/flutter ( 7107): 📥 Data: {success: true, data: {admissions: {current_page: 1, data: [{id: 17, student_name: Tania Sultana, student_code: 78850987, cost: 400.00, admission_date: 22 Dec 2026}, {id: 16, student_name: Dummy, student_code: 61895135, cost: 400.00, admission_date: 22 Dec 2026}, {id: 15, student_name: Mobi student with fee, student_code: 94695506, cost: 400.00, admission_date: 22 Dec 2026}, {id: 14, student_name: Chat User, student_code: 20611437, cost: 500.00, admission_date: 21 Dec 2026}, {id: 12, student_name: আসিফ মাহমুদ, student_code: 74023085, cost: 0.00, admission_date: 01 Jan 2026}, {id: 13, student_name: নুসরাত জাহান, student_code: 37924106, cost: 0.00, admission_date: 01 Jan 2026}, {id: 11, student_name: Shuvo Das, student_code: 55672491, cost: 0.00, admission_date: 01 Feb 2026}, {id: 10, student_name: Tania Sultana, student_code: 78850987, cost: 0.00, admission_date: 01 Feb 2026}, {id: 7, student_name: Imran Hossain, student_code: 62801854, cost: 0.00, admissio
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter ( 7107): 📥 Data: {success: true, message: Device saved.}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 7107): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {search: }}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/me
I/flutter ( 7107): 📥 Data: {success: true, data: {user: {id: 32, name: Rashed Islam, email: [redacted], avatar_url: null, roles: [school-admin]}, school: {id: 3, name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, email: [redacted], phone: [redacted], address: রাণীগঞ্জ বাজার, ঘোড়াঘাট, দিনাজপুর, logo_url: https://pathshalabondhu.top/storage/school-logos/697cac5f1b886.webp, is_active: true}, features: [student_attendance, smart_attendance, teacher_attendance, leave_management, exams, admit_cards, results, question_bank, online_exam, promotion, transfer_certificate, student_progress, class_routine, diary, book_list, parents, sms, fees, expenses, invoice_customizer, employees, staff_access], access: null, menu: [{type: link, label: Dashboard, icon: bi-speedometer2, children: [], api_path: /api/v1/admin/dashboard}, {type: divider, label: null}, {type: link, label: Student, icon: bi-people, children: [{label: All Students, icon: bi-person
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/students?page=1&status=current
I/flutter ( 7107): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 41, name: Dummy, student_id: 61895135, session: 2026, roll_no: 44, class: Class Four, left_on: 2026-12-22}, {id: 40, name: Mobi student with fee, student_id: 94695506, session: 2026, roll_no: 33, class: Class Four, left_on: null}, {id: 39, name: Mobile student 2, student_id: 47442007, session: 2026, roll_no: 22, class: Class Five, left_on: null}, {id: 38, name: Mobile student, student_id: 88781018, session: 2026, roll_no: 22, class: Class Four, left_on: null}, {id: 37, name: Chat User, student_id: 20611437, session: 2026, roll_no: 99, class: Class Five, left_on: null}, {id: 35, name: আসিফ মাহমুদ, student_id: 74023085, session: 2026, roll_no: 107, class: Class Four, left_on: null}, {id: 36, name: নুসরাত জাহান, student_id: 37924106, session: 2026, roll_no: 108, class: Class Four, left_on: null}, {id: 33, name: Shuvo Das, student_id: 55672491, session: 2026, roll_no: 105, class: Class Four, left_o
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter ( 7107): 📥 Data: {success: true, data: {today: Tue, 22 Dec 2026, month: 2026-12, monthLabel: December 2026, stats: {total_users: 57, total_schools: 5, total_students: 28, total_teachers: 5, total_classes: 2, total_subjects: 6, upcoming_exams: 0, new_admissions: 14, total_income: 3000, total_expenses: 4000, student_attendance_rate: 94.3, teacher_attendance_rate: 63.6, financial_trend: [{month: Jul, income: 0, expense: 0}, {month: Aug, income: 0, expense: 0}, {month: Sep, income: 0, expense: 0}, {month: Oct, income: 500, expense: 0}, {month: Nov, income: 500, expense: 0}, {month: Dec, income: 3000, expense: 4000}], show_finance: true, admissions_trend: [{month: Jul, count: 0}, {month: Aug, count: 0}, {month: Sep, count: 0}, {month: Oct, count: 0}, {month: Nov, count: 0}, {month: Dec, count: 7}], is_global: false}, recentUsers: [{id: 99, name: mobile parent, role: User, joined: 4 hours ago}, {id: 98, name: Dummy, role: Student, joined: 6 hours ago}, {id: 97, name: Mobi student with fee, role: Student, joined: 6 hours
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/parents?page=1
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-22
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-22
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/Choreographer( 7107): Skipped 33 frames! The application may be doing too much work on its main thread.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): 📤 Body: {device_id: [redacted]}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-22
I/flutter ( 7107): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [{id: 12, date: 2026-12-22, teacher: Abdul Karim, department: Social Science Department, check_in_time: 08:00, check_out_time: 20:00, status: present, remarks: null, marked_by: Rashed Islam}, {id: 13, date: 2026-12-22, teacher: Abdullah, department: English, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}, {id: 14, date: 2026-12-22, teacher: Jasim Uddin, department: Religion & Moral Education Department, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}, {id: 15, date: 2026-12-22, teacher: Kamal Hossain, department: ICT Department, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}, {id: 16, date: 2026-12-22, teacher: Mir Ali, department: Social Science Department, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}], first_page_url: https://p
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-22
I/flutter ( 7107): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [{id: 75, date: 2026-12-22, student: Chat User, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 74, date: 2026-12-22, student: Rumon Hasan, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 73, date: 2026-12-22, student: Roki Hasan, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 72, date: 2026-12-22, student: Ekramul Hasan, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 71, date: 2026-12-22, student: Rahat Sarkar, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 70, date: 2026-12-22, student: Dummy Student,
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter ( 7107): 📥 Data: {success: true, data: {leaves: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/leaves, per_page: 20, prev_page_url: null, to: null, total: 0}, filters: {who: , status: pending, search: }, pending: 0}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/parents?page=1
I/flutter ( 7107): 📥 Data: {success: true, data: {parents: {current_page: 1, data: [{id: 31, father_name: mobile parent first, father_job: null, mother_name: null, mother_job: null, parent_unique_id: 98351072, parent_phone: 01714325526, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 29, father_name: আব্দুল মালেক, father_job: কৃষক, mother_name: রুমা বেগম, mother_job: গৃহিণী, parent_unique_id: 40612748, parent_phone: 01321000106, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 30, father_name: শফিকুল ইসলাম, father_job: দোকানদার, mother_name: ফাতেমা খাতুন, mother_job: গৃহিণী, parent_unique_id: 80262764, parent_phone: 01421000107, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 27, father_name: Gopal Das, father_job: Teacher, mother_name: Mita Rani Das, m
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 7107): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {search: }}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter ( 7107): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 39, student_id: 47442007, name: Mobile student 2, avatar: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, class: Class Five, roll_no: 22, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, avatar: null, class: Class Five, roll_no: 4, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 15, student_id: 79109995, name: Fahim Rahman, avatar: null, class: Class Five, roll_no: 5, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 21, student_id: 61020264, name: Dummy Student, avatar: null, class: Class Five, roll_no: 55, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 22, student_id: 93353443, name: Rahat Sarkar, avatar: null, class: Class Five, roll_no: 58, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 23, student_id: 94530200, name: Ekramul Hasan, avatar: https://pathshalabondhu.top/stor
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter ( 7107): 📥 Data: {success: true, message: Device saved.}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter ( 7107): 📥 Data: {success: true, data: {students: {current_page: 2, data: [{id: 40, student_id: 94695506, name: Mobi student with fee, avatar: https://pathshalabondhu.top/storage/avatars/g2j09xR1lgINsqITRxsFwTsZ8U1LsQJWhzGEFBG3.jpg, class: Class Four, roll_no: 33, fee_amount: 400, status: unbilled, monthly_fee_id: null}, {id: 16, student_id: 26233942, name: Rifat Hasan, avatar: null, class: Class Four, roll_no: 4, fee_amount: 400, status: unbilled, monthly_fee_id: null}, {id: 41, student_id: 61895135, name: Dummy, avatar: null, class: Class Four, roll_no: 44, fee_amount: 400, status: unbilled, monthly_fee_id: null}, {id: 17, student_id: 63671800, name: Mim Akter, avatar: null, class: Class Four, roll_no: 5, fee_amount: 400, status: unbilled, monthly_fee_id: null}, {id: 28, student_id: 61538933, name: Nana Khan, avatar: null, class: Class Four, roll_no: 55, fee_amount: 400, status: unbilled, monthly_fee_id: null}, {id: 18, student_id: 81793220, name: Robi Hasan, avatar: null, class: Class Four, roll_no: 6, fee_amou
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
I/flutter (31398): locationUpdate: {lat: 25.2990882, lon: 89.2225741, alt: -15.0, vertical_accuracy: 1.509387731552124, horizontal_accuracy: 20.0, course: -1.0, course_accuracy: -1.0, speed: -1.0, speed_accuracy: -1.0, logging_enabled: true}
I/flutter (31398): getLocationTrackingStopTime: 0
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=1
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=1
I/flutter ( 7107): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 39, student_id: 47442007, name: Mobile student 2, avatar: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, class: Class Five, roll_no: 22, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, avatar: null, class: Class Five, roll_no: 4, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 15, student_id: 79109995, name: Fahim Rahman, avatar: null, class: Class Five, roll_no: 5, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 21, student_id: 61020264, name: Dummy Student, avatar: null, class: Class Five, roll_no: 55, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 22, student_id: 93353443, name: Rahat Sarkar, avatar: null, class: Class Five, roll_no: 58, fee_amount: 500, status: unbilled, monthly_fee_id: null}, {id: 23, student_id: 94530200, name: Ekramul Hasan, avatar: https://pathshalabondhu.top/stor
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter (31398): locationUpdate: {lat: 25.2990868, lon: 89.2225732, alt: -15.0, vertical_accuracy: 1.3752892017364502, horizontal_accuracy: 20.0, course: -1.0, course_accuracy: -1.0, speed: -1.0, speed_accuracy: -1.0, logging_enabled: true}
I/flutter (31398): getLocationTrackingStopTime: 0
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
[GoRouter] popping /admin
[GoRouter] restoring /admin
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/expenses?page=1
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/expenses?page=1
I/flutter ( 7107): 📥 Data: {success: true, data: {expenses: {current_page: 1, data: [{id: 14, date: 2026-12-17, amount: 4000, expense_type: Stuff Bill, teacher: null, description: null}, {id: 7, date: 2026-01-30, amount: 10000, expense_type: Teacher Salary, teacher: Aminul Haque, description: null}, {id: 8, date: 2026-01-30, amount: 12000, expense_type: Teacher Salary, teacher: Abdullah, description: null}, {id: 9, date: 2026-01-30, amount: 15000, expense_type: Teacher Salary, teacher: Jasim Uddin, description: null}, {id: 10, date: 2026-01-30, amount: 8000, expense_type: Teacher Salary, teacher: Kamal Hossain, description: null}, {id: 11, date: 2026-01-30, amount: 9000, expense_type: Teacher Salary, teacher: Mir Ali, description: null}, {id: 12, date: 2026-01-30, amount: 16000, expense_type: Teacher Salary, teacher: Abdul Karim, description: null}], first_page_url: https://pathshalabondhu.top/api/v1/admin/expenses?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/expenses?page=1, links:
I/flutter (31398): locationUpdate: {lat: 25.2990867, lon: 89.2225709, alt: -15.0, vertical_accuracy: 1.258298635482788, horizontal_accuracy: 20.0, course: -1.0, course_accuracy: -1.0, speed: -1.0, speed_accuracy: -1.0, logging_enabled: true}
I/flutter (31398): getLocationTrackingStopTime: 0
I/flutter (31398): getLocationTrackingStopTime: 0
I/flutter (31398): jsonList==>[{locationTrackTime: 1797933649645, latitude: 25.2990866, longitude: 89.2225717, humanReadableTime: 2026-12-22 16:00:49.845549, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797933649645,"latitude":25.2990866,"longitude":89.2225717,"humanReadableTime":"2026-12-22 16:00:49.845549","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797933773714, latitude: 25.2990868, longitude: 89.2225732, humanReadableTime: 2026-12-22 16:02:53.914901, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797933773714,"latitude":25.2990868,"longitude":89.2225732,"humanReadableTime":"2026-12-22 16:02:53.914901","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797933897661, latitude: 25.2990869, longitude: 89.2225701, humanReadableTime: 2026-12-22 16:04:57.861362, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797933897661,"latitude":25.2990869,"longitude":89.2225701,"humanReadableTime":"2026-12-22 16:04:57.861362","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797934021509, latitude: 25.2990882, longitude: 89.2225645, humanReadableTime: 2026-12-22 16:07:01.709382, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797934021509,"latitude":25.2990882,"longitude":89.2225645,"humanReadableTime":"2026-12-22 16:07:01.709382","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797934145408, latitude: 25.2990869, longitude: 89.2225701, humanReadableTime: 2026-12-22 16:09:05.608152, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797934145408,"latitude":25.2990869,"longitude":89.2225701,"humanReadableTime":"2026-12-22 16:09:05.608152","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797934269280, latitude: 25.2990882, longitude: 89.2225645, humanReadableTime: 2026-12-22 16:11:09.480403, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797934269280,"latitude":25.2990882,"longitude":89.2225645,"humanReadableTime":"2026-12-22 16:11:09.480403","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797934393389, latitude: 25.2990884, longitude: 89.2225657, humanReadableTime: 2026-12-22 16:13:13.589189, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797934393389,"latitude":25.2990884,"longitude":89.2225657,"humanReadableTime":"2026-12-22 16:13:13.589189","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): jsonList==>[{locationTrackTime: 1797934517403, latitude: 25.2990867, longitude: 89.2225709, humanReadableTime: 2026-12-22 16:15:17.603974, locationName: , horizontalAccuracy: 20.0}]
I/flutter (31398): Background Location Sync URL: https://hrm.tipsoi.pro/inovace-client/api/v1/location-tracking/add-new
I/flutter (31398): Background Location Sync Request: [{"locationTrackTime":1797934517403,"latitude":25.2990867,"longitude":89.2225709,"humanReadableTime":"2026-12-22 16:15:17.603974","locationName":"","horizontalAccuracy":"20.0"}]
I/flutter (31398): Background Location Sync Response Status: 200
I/flutter (31398): Background Location Sync Response Body: {"message":"Success"}
I/flutter (31398): Batch successfully posted and deleted from local DB
I/flutter (31398): getLocationTrackingStopTime: 0
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/expenses/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/expenses/create
I/flutter ( 7107): 📥 Data: {success: true, data: {expense: null, prefill: [], expenseTypes: [Staff Salary, Stuff Bill, Teacher Salary], teachers: [{id: 38, name: Abdul Karim}, {id: 34, name: Abdullah}, {id: 39, name: Jasim Uddin}, {id: 37, name: Kamal Hossain}, {id: 40, name: Mir Ali}], employees: [{id: 1, name: Demo Accountant, designation: Accountant, salary: 20000}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/finances?page=1
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/finances?page=1
I/flutter ( 7107): 📥 Data: {success: true, data: {finances: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/finances?page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/finances?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/finances?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/finances, per_page: 10, prev_page_url: null, to: null, total: 0}, filters: {search: }}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter (31398): locationUpdate: {lat: 25.2990884, lon: 89.2225667, alt: -15.0, vertical_accuracy: 1.058251142501831, horizontal_accuracy: 20.0, course: -1.0, course_accuracy: -1.0, speed: -1.0, speed_accuracy: -1.0, logging_enabled: true}
I/flutter (31398): getLocationTrackingStopTime: 0
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/class-report?class_id=9&year=2026
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/class-report?class_id=9&year=2026
I/flutter ( 7107): 📥 Data: {success: true, message: null, redirect_to: /api/v1/admin/monthly-fees}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1&class_id=9&year=2026
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1&class_id=9&year=2026
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFees: {current_page: 1, data: [{id: 17, student: Rakib Hasan, class: Class Five, month: March, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 16, student: Rakib Hasan, class: Class Five, month: October, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 15, student: Rakib Hasan, class: Class Five, month: November, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 14, student: Rakib Hasan, class: Class Five, month: December, payment_year: 2026, amount: 500, discount: 100, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 8, student: Fahim Rahman, class: Class Five, month: January, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-01-30, before_admission: false}, {id: 7, student: Nayeem Ahmed, class: Class Five, month: January, payment*
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/students-by-class?class_id=9
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/students-by-class?class_id=9
I/flutter ( 7107): 📥 Data: {success: true, students: [{id: 39, student*id: 47442007, name: Mobile student 2, roll_number: 22, email: [redacted], class_name: Class Five}, {id: 13, student_id: 63832375, name: Rakib Hasan, roll_number: 3, email: [redacted], class_name: Class Five}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, roll_number: 4, email: [redacted], class_name: Class Five}, {id: 15, student_id: 79109995, name: Fahim Rahman, roll_number: 5, email: [redacted], class_name: Class Five}, {id: 21, student_id: 61020264, name: Dummy Student, roll_number: 55, email: [redacted], class_name: Class Five}, {id: 22, student_id: 93353443, name: Rahat Sarkar, roll_number: 58, email: [redacted], class_name: Class Five}, {id: 23, student_id: 94530200, name: Ekramul Hasan, roll_number: 66, email: [redacted], class_name: Class Five}, {id: 19, student_id: 14096214, name: Roki Hasan, roll_number: 7, email: [redacted], class_name: Class Five}, {id: 20, student_id: 14881827, name: Rumon Hasan, roll_number: 8, email: [redacted], class
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/students-by-class?class_id=9
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/students-by-class?class_id=9
I/flutter ( 7107): 📥 Data: {success: true, students: [{id: 39, student_id: 47442007, name: Mobile student 2, roll_number: 22, email: [redacted], class_name: Class Five}, {id: 13, student_id: 63832375, name: Rakib Hasan, roll_number: 3, email: [redacted], class_name: Class Five}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, roll_number: 4, email: [redacted], class_name: Class Five}, {id: 15, student_id: 79109995, name: Fahim Rahman, roll_number: 5, email: [redacted], class_name: Class Five}, {id: 21, student_id: 61020264, name: Dummy Student, roll_number: 55, email: [redacted], class_name: Class Five}, {id: 22, student_id: 93353443, name: Rahat Sarkar, roll_number: 58, email: [redacted], class_name: Class Five}, {id: 23, student_id: 94530200, name: Ekramul Hasan, roll_number: 66, email: [redacted], class_name: Class Five}, {id: 19, student_id: 14096214, name: Roki Hasan, roll_number: 7, email: [redacted], class_name: Class Five}, {id: 20, student_id: 14881827, name: Rumon Hasan, roll_number: 8, email: [redacted], class
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/student-report?student_id=39&year=2026
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/student-report?student_id=39&year=2026
I/flutter ( 7107): 📥 Data: {success: true, message: null, redirect_to: /api/v1/admin/monthly-fees}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/students-by-class?class_id=9
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/students-by-class?class_id=9
I/flutter ( 7107): 📥 Data: {success: true, students: [{id: 39, student_id: 47442007, name: Mobile student 2, roll_number: 22, email: [redacted], class_name: Class Five}, {id: 13, student_id: 63832375, name: Rakib Hasan, roll_number: 3, email: [redacted], class_name: Class Five}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, roll_number: 4, email: [redacted], class_name: Class Five}, {id: 15, student_id: 79109995, name: Fahim Rahman, roll_number: 5, email: [redacted], class_name: Class Five}, {id: 21, student_id: 61020264, name: Dummy Student, roll_number: 55, email: [redacted], class_name: Class Five}, {id: 22, student_id: 93353443, name: Rahat Sarkar, roll_number: 58, email: [redacted], class_name: Class Five}, {id: 23, student_id: 94530200, name: Ekramul Hasan, roll_number: 66, email: [redacted], class_name: Class Five}, {id: 19, student_id: 14096214, name: Roki Hasan, roll_number: 7, email: [redacted], class_name: Class Five}, {id: 20, student_id: 14881827, name: Rumon Hasan, roll_number: 8, email: [redacted], class
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1&class_id=9&year=2026
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1&class_id=9&year=2026
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFees: {current_page: 1, data: [{id: 17, student: Rakib Hasan, class: Class Five, month: March, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 16, student: Rakib Hasan, class: Class Five, month: October, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 15, student: Rakib Hasan, class: Class Five, month: November, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 14, student: Rakib Hasan, class: Class Five, month: December, payment_year: 2026, amount: 500, discount: 100, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 8, student: Fahim Rahman, class: Class Five, month: January, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-01-30, before_admission: false}, {id: 7, student: Nayeem Ahmed, class: Class Five, month: January, payment*
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/mali_gralloc( 7107): unregister: id=0x29900011566, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x29900011567, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x2990001156a, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x29900011569, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x29900011568, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x2990001156c, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x29900011593, base=0x0, importpid=7107
D/VRI[MainActivity](7107): performTraversals relayoutWindow: maybeSyncSeqId=-1 ,mSyncSeqId=0 ,relayoutResult=2
I/mali_gralloc( 7107): unregister: id=0x2990001156b, base=0x0, importpid=7107
I/mali_gralloc( 7107): unregister: id=0x2990001158d, base=0x0, importpid=7107
W/athshala.bondhu( 7107): Reducing the number of considered missed Gc histogram windows from 165 to 100
I/flutter (31398): locationUpdate: {lat: 25.2990867, lon: 89.2225709, alt: -15.0, vertical_accuracy: 1.258298635482788, horizontal_accuracy: 20.0, course: -1.0, course_accuracy: -1.0, speed: -1.0, speed_accuracy: -1.0, logging_enabled: true}
I/flutter (31398): getLocationTrackingStopTime: 0
D/VRI[MainActivity](7107): performTraversals relayoutWindow: maybeSyncSeqId=-1 ,mSyncSeqId=0 ,relayoutResult=3
E/mali_gralloc( 7107): Requested R8 format is not supported with this allocator. R8 format is only supported with the AIDL allocator
E/mali_gralloc( 7107): ERROR: Unrecognized and/or unsupported format 0x38 and usage 0xb00
E/mali_gralloc( 7107): Requested R8 format is not supported with this allocator. R8 format is only supported with the AIDL allocator
E/mali_gralloc( 7107): ERROR: Unrecognized and/or unsupported format 0x38 and usage 0xb00
I/mali_gralloc( 7107): register: id=0x299000115e8, importpid=-1
I/mali_gralloc( 7107): register: id=0x299000115e9, importpid=-1
I/mali_gralloc( 7107): register: id=0x299000115ea, importpid=-1
I/mali_gralloc( 7107): register: id=0x299000115eb, importpid=-1
I/mali_gralloc( 7107): register: id=0x299000115ec, importpid=-1
I/mali_gralloc( 7107): register: id=0x299000115ed, importpid=-1
I/mali_gralloc( 7107): register: id=0x299000115ee, importpid=-1
I/flutter ( 7107): 🔔 [NotificationPermission] App resumed - checking permission
I/flutter ( 7107): 🔔 [NotificationPermission] Current status: NotificationPermissionStatus.granted
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter ( 7107): 📥 Data: {success: true, data: {feeAmounts: {current_page: 1, data: [{id: 3, class: Class Four, amount: 400, status: active, created_at: 2026-01-30}, {id: 2, class: Class Five, amount: 500, status: active, created_at: 2026-01-30}], first_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts, per_page: 15, prev_page_url: null, to: 2, total: 2}, filters: {class_id: , status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 7107): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}], feeAmounts: {9: 500, 10: 400}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 7107): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types
I/flutter ( 7107): 📥 Data: {success: true, data: {feeTypes: {current_page: 1, data: [{id: 2, name: Session Fee, description: null, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/fee-types?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/fee-types, per_page: 15, prev_page_url: null, to: 1, total: 1}, filters: {search: , status: }}}
W/OnBackInvokedCallback( 7107): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 7107): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (31398): locationUpdate: {lat: 25.2990907, lon: 89.2225712, alt: -15.0, vertical_accuracy: 1.2944598197937012, horizontal_accuracy: 20.0, course: -1.0, course_accuracy: -1.0, speed: -1.0, speed_accuracy: -1.0, logging_enabled: true}
I/flutter (31398): getLocationTrackingStopTime: 0
I/flutter (31398): getLocationTrackingStopTime: 0
