Restarted application in 4,980ms.
I/FLTFireMsgService( 4149): FlutterFirebaseMessagingBackgroundService started!
W/FLTFireMsgService( 4149): Attempted to start a duplicate background isolate. Returning...
I/flutter ( 4149): 📢 Created channel: General Notifications
I/flutter ( 4149): 📢 Created channel: Fee Payment
I/flutter ( 4149): 📢 Created channel: Attendance
I/flutter ( 4149): 📢 Created channel: Results
I/flutter ( 4149): 📢 Created channel: Announcements
I/flutter ( 4149): 📢 Created channel: Reminders
I/flutter ( 4149): 📢 Created channel: System Notifications
I/flutter ( 4149): 🔔 [NotificationPermission] Loaded state:
I/flutter ( 4149): hasRequestedPermission: true
I/flutter ( 4149): denialCount: 0
I/flutter ( 4149): status: NotificationPermissionStatus.granted
I/flutter ( 4149): 🔔 [NotificationPermission] Android SDK: 33
I/flutter ( 4149): 🔔 [NotificationPermission] Current status: NotificationPermissionStatus.granted
I/flutter ( 4149): 🔔 [NotificationPermission] State saved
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
I/flutter ( 4149): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): 📤 Body: {device_id: [redacted]}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/me
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/notifications/unread/count
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/students?page=1&status=current
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/admissions?page=1
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/profile
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/admissions?page=1
I/flutter ( 4149): 📥 Data: {success: true, data: {admissions: {current_page: 1, data: [{id: 17, student_name: Tania Sultana, student_code: 78850987, cost: 400.00, admission_date: 22 Dec 2026}, {id: 16, student_name: Dummy, student_code: 61895135, cost: 400.00, admission_date: 22 Dec 2026}, {id: 15, student_name: Mobi student with fee, student_code: 94695506, cost: 400.00, admission_date: 22 Dec 2026}, {id: 14, student_name: Chat User, student_code: 20611437, cost: 500.00, admission_date: 21 Dec 2026}, {id: 12, student_name: আসিফ মাহমুদ, student_code: 74023085, cost: 0.00, admission_date: 01 Jan 2026}, {id: 13, student_name: নুসরাত জাহান, student_code: 37924106, cost: 0.00, admission_date: 01 Jan 2026}, {id: 11, student_name: Shuvo Das, student_code: 55672491, cost: 0.00, admission_date: 01 Feb 2026}, {id: 10, student_name: Tania Sultana, student_code: 78850987, cost: 0.00, admission_date: 01 Feb 2026}, {id: 7, student_name: Imran Hossain, student_code: 62801854, cost: 0.00, admissio
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/notifications/unread/count
I/flutter ( 4149): 📥 Data: {success: true, unread_count: 0}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/profile
I/flutter ( 4149): 📥 Data: {success: true, data: {status: null}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter ( 4149): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], feeAmounts: {9: 500, 10: 400, 14: 500}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/me
I/flutter ( 4149): 📥 Data: {success: true, data: {user: {id: 32, name: Rashed Islam, email: [redacted], avatar_url: null, roles: [school-admin]}, school: {id: 3, name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, email: [redacted], phone: [redacted], address: রাণীগঞ্জ বাজার, ঘোড়াঘাট, দিনাজপুর, logo_url: https://pathshalabondhu.top/storage/school-logos/697cac5f1b886.webp, is_active: true}, features: [student_attendance, smart_attendance, teacher_attendance, leave_management, exams, admit_cards, results, question_bank, online_exam, promotion, transfer_certificate, student_progress, class_routine, diary, book_list, parents, sms, fees, expenses, invoice_customizer, employees, staff_access], access: null, menu: [{type: link, label: Dashboard, icon: bi-speedometer2, children: [], api_path: /api/v1/admin/dashboard}, {type: divider, label: null}, {type: link, label: Student, icon: bi-people, children: [{label: All Students, icon: bi-person
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 4149): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter ( 4149): 📥 Data: {success: true, message: Device saved.}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/students?page=1&status=current
I/flutter ( 4149): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 41, name: Dummy, student_id: 61895135, session: 2026, roll_no: 44, class: Class Four, left_on: 2026-12-22, joined_on: 2026-12-22, joined_from: admission}, {id: 40, name: Mobi student with fee, student_id: 94695506, session: 2026, roll_no: 33, class: Class Four, left_on: null, joined_on: 2026-12-22, joined_from: admission}, {id: 39, name: Mobile student 2, student_id: 47442007, session: 2026, roll_no: 22, class: Class Five, left_on: null, joined_on: 2026-12-21, joined_from: added}, {id: 38, name: Mobile student, student_id: 88781018, session: 2026, roll_no: 22, class: Class Four, left_on: null, joined_on: 2026-12-21, joined_from: added}, {id: 37, name: Chat User, student_id: 20611437, session: 2026, roll_no: 99, class: Class Five, left_on: null, joined_on: 2026-12-21, joined_from: admission}, {id: 35, name: আসিফ মাহমুদ, student_id: 74023085, session: 2026, roll_no: 107, class: Class Four, left_on: null, joined_on: 20
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1
I/flutter ( 4149): 📥 Data: {success: true, data: {monthlyFees: {current_page: 1, data: [{id: 18, student: Mou Rani, class: Class Four, month: December, payment_year: 2026, amount: 400, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 17, student: Rakib Hasan, class: Class Five, month: March, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 16, student: Rakib Hasan, class: Class Five, month: October, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 15, student: Rakib Hasan, class: Class Five, month: November, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 14, student: Rakib Hasan, class: Class Five, month: December, payment_year: 2026, amount: 500, discount: 100, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 11, student: Mim Akter, class: Class Four, month: January, payment_year
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter ( 4149): 📥 Data: {success: true, data: {today: Tue, 22 Dec 2026, month: 2026-12, monthLabel: December 2026, stats: {total_users: 57, total_schools: 5, total_students: 28, total_teachers: 5, total_classes: 3, total_subjects: 6, upcoming_exams: 1, new_admissions: 14, total_income: 3400, total_expenses: 4000, student_attendance_rate: 94.3, teacher_attendance_rate: 63.6, financial_trend: [{month: Jul, income: 0, expense: 0}, {month: Aug, income: 0, expense: 0}, {month: Sep, income: 0, expense: 0}, {month: Oct, income: 500, expense: 0}, {month: Nov, income: 500, expense: 0}, {month: Dec, income: 3400, expense: 4000}], show_finance: true, admissions_trend: [{month: Jul, count: 0}, {month: Aug, count: 0}, {month: Sep, count: 0}, {month: Oct, count: 0}, {month: Nov, count: 0}, {month: Dec, count: 7}], is_global: false}, recentUsers: [{id: 99, name: mobile parent, role: User, joined: 13 hours ago}, {id: 98, name: Dummy, role: Student, joined: 14 hours ago}, {id: 97, name: Mobi student with fee, role: Student, joined: 14 ho
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/parents?page=1
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23
I/flutter ( 4149): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/teacher-attendance, per_page: 50, prev_page_url: null, to: null, total: 0}, filters: {date: 2026-12-23}}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/parents?page=1
I/flutter ( 4149): 📥 Data: {success: true, data: {parents: {current_page: 1, data: [{id: 31, father_name: mobile parent first, father_job: null, mother_name: null, mother_job: null, parent_unique_id: 98351072, parent_phone: 01714325526, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 29, father_name: আব্দুল মালেক, father_job: কৃষক, mother_name: রুমা বেগম, mother_job: গৃহিণী, parent_unique_id: 40612748, parent_phone: 01321000106, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 30, father_name: শফিকুল ইসলাম, father_job: দোকানদার, mother_name: ফাতেমা খাতুন, mother_job: গৃহিণী, parent_unique_id: 80262764, parent_phone: 01421000107, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 27, father_name: Gopal Das, father_job: Teacher, mother_name: Mita Rani Das, m
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter ( 4149): 📥 Data: {success: true, data: {leaves: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/leaves, per_page: 20, prev_page_url: null, to: null, total: 0}, filters: {who: , status: pending, search: }, pending: 0}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23
I/flutter ( 4149): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/student-attendance, per_page: 50, prev_page_url: null, to: null, total: 0}, filters: {session_id: , class_id: , date: 2026-12-23, status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}]}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter ( 4149): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 39, student_id: 47442007, name: Mobile student 2, avatar: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, class: Class Five, roll_no: 22, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-21, joined_from: added}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, avatar: null, class: Class Five, roll_no: 4, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 15, student_id: 79109995, name: Fahim Rahman, avatar: null, class: Class Five, roll_no: 5, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 21, student_id: 61020264, name: Dummy Student, avatar: null, class: Class Five, roll_no: 55, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-10, joined_from: added}, {id: 22, student_id: 93353443, name: Rahat Sarkar, avatar: null, class: Cla
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 4149): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter ( 4149): 📥 Data: {success: true, data: {students: {current_page: 2, data: [{id: 40, student_id: 94695506, name: Mobi student with fee, avatar: https://pathshalabondhu.top/storage/avatars/g2j09xR1lgINsqITRxsFwTsZ8U1LsQJWhzGEFBG3.jpg, class: Class Four, roll_no: 33, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-22, joined_from: admission}, {id: 16, student_id: 26233942, name: Rifat Hasan, avatar: null, class: Class Four, roll_no: 4, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 41, student_id: 61895135, name: Dummy, avatar: null, class: Class Four, roll_no: 44, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-22, joined_from: admission}, {id: 17, student_id: 63671800, name: Mim Akter, avatar: null, class: Class Four, roll_no: 5, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 28, student_id: 61538933, name: Nana Khan, avatar: null, class: Class
W/OnBackInvokedCallback( 4149): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 4149): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter ( 4149): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/class?class_id=14
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/class?class_id=14
I/flutter ( 4149): 📥 Data: {success: true, data: {routines: [], filters: {academic_session_id: 4, class_id: 14, teacher_id: }, sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], teachers: [{id: 12, name: Abdul Karim}, {id: 10, name: Abdullah}, {id: 13, name: Jasim Uddin}, {id: 11, name: Kamal Hossain}, {id: 14, name: Mir Ali}], settings: {working_days: [Sunday, Monday, Tuesday, Wednesday, Thursday], tiffin: {Sunday: {start: 10:30, end: 10:45}, Monday: {start: 10:30, end: 10:45}, Tuesday: {start: 10:30, end: 10:45}, Wednesday: {start: 10:30, end: 10:45}, Thursday: {start: 10:30, end: 10:45}, Friday: {start: 10:30, end: 10:45}, Saturday: {start: 10:30, end: 10:45}}}}}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/class?class_id=10
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/class?class_id=10
I/flutter ( 4149): 📥 Data: {success: true, data: {routines: [], filters: {academic_session_id: 4, class_id: 10, teacher_id: }, sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], teachers: [{id: 12, name: Abdul Karim}, {id: 10, name: Abdullah}, {id: 13, name: Jasim Uddin}, {id: 11, name: Kamal Hossain}, {id: 14, name: Mir Ali}], settings: {working_days: [Sunday, Monday, Tuesday, Wednesday, Thursday], tiffin: {Sunday: {start: 10:30, end: 10:45}, Monday: {start: 10:30, end: 10:45}, Tuesday: {start: 10:30, end: 10:45}, Wednesday: {start: 10:30, end: 10:45}, Thursday: {start: 10:30, end: 10:45}, Friday: {start: 10:30, end: 10:45}, Saturday: {start: 10:30, end: 10:45}}}}}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/class?class_id=9
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/class?class_id=9
I/flutter ( 4149): 📥 Data: {success: true, data: {routines: [{id: 12, day: Sunday, start_time: 12:56, end_time: 13:56, subject: Bangla, teacher: Abdul Karim, class: Class Five, room_number: null}, {id: 13, day: Monday, start_time: 12:56, end_time: 13:56, subject: Bangla, teacher: Abdul Karim, class: Class Five, room_number: null}, {id: 14, day: Tuesday, start_time: 12:56, end_time: 13:56, subject: Bangla, teacher: Abdul Karim, class: Class Five, room_number: null}, {id: 15, day: Wednesday, start_time: 12:56, end_time: 13:56, subject: Bangla, teacher: Abdul Karim, class: Class Five, room_number: null}, {id: 16, day: Thursday, start_time: 12:56, end_time: 13:56, subject: Bangla, teacher: Abdul Karim, class: Class Five, room_number: null}], filters: {academic_session_id: 4, class_id: 9, teacher_id: }, sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], teachers: [{id: 12, name: Abdul Karim}, {

════════ Exception caught by rendering library ═════════════════════════════════
The following assertion was thrown during performLayout():
BoxConstraints forces an infinite height.
These invalid constraints were provided to RenderFlex's layout() function by the following function, which probably computed the invalid constraints in question:
RenderConstrainedBox.performLayout (package:flutter/src/rendering/proxy_box.dart:296:14)
The offending constraints were: BoxConstraints(0.0<=w<=329.3, h=Infinity)

The relevant error-causing widget was:
ConstrainedBox ConstrainedBox:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:32:20

When the exception was thrown, this was the stack:
#0 BoxConstraints.debugAssertIsValid.<anonymous closure>.throwError (package:flutter/src/rendering/box.dart:549:9)
#1 BoxConstraints.debugAssertIsValid.<anonymous closure> (package:flutter/src/rendering/box.dart:614:11)
#2 BoxConstraints.debugAssertIsValid (package:flutter/src/rendering/box.dart:619:6)
#3 RenderObject.layout (package:flutter/src/rendering/object.dart:2823:19)
#4 RenderConstrainedBox.performLayout (package:flutter/src/rendering/proxy_box.dart:296:14)
#5 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#6 \_RenderSingleChildViewport.performLayout (package:flutter/src/widgets/single_child_scroll_view.dart:502:14)
#7 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#8 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#9 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#10 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#11 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#12 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#13 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#14 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#15 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#16 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#17 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#18 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#19 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#20 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#21 RenderCustomPaint.performLayout (package:flutter/src/rendering/custom_paint.dart:574:11)
#22 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#23 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#24 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#25 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#26 \_RenderCustomClip.performLayout (package:flutter/src/rendering/proxy_box.dart:1549:11)
#27 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#28 \_RenderLayoutBuilder.performLayout (package:flutter/src/widgets/layout_builder.dart:449:14)
#29 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#30 ChildLayoutHelper.layoutChild (package:flutter/src/rendering/layout_helper.dart:62:11)
#31 RenderStack.\_computeSize (package:flutter/src/rendering/stack.dart:647:43)
#32 RenderStack.performLayout (package:flutter/src/rendering/stack.dart:682:12)
#33 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#34 ChildLayoutHelper.layoutChild (package:flutter/src/rendering/layout_helper.dart:62:11)
#35 RenderFlex.\_computeSizes (package:flutter/src/rendering/flex.dart:1237:28)
#36 RenderFlex.performLayout (package:flutter/src/rendering/flex.dart:1329:32)
#37 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#38 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#39 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#40 RenderProxyBoxMixin.performLayout (package:flutter/src/rendering/proxy_box.dart:118:18)
#41 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#42 RenderSliverList.performLayout (package:flutter/src/rendering/sliver_list.dart:209:28)
#43 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#44 RenderSliverEdgeInsetsPadding.performLayout (package:flutter/src/rendering/sliver_padding.dart:133:12)
#45 RenderSliverPadding.performLayout (package:flutter/src/rendering/sliver_padding.dart:368:11)
#46 RenderObject.layout (package:flutter/src/rendering/object.dart:2923:7)
#47 RenderViewportBase.layoutChildSequence (package:flutter/src/rendering/viewport.dart:821:13)
#48 RenderViewport.\_attemptLayout (package:flutter/src/rendering/viewport.dart:1831:12)
#49 RenderViewport.performLayout (package:flutter/src/rendering/viewport.dart:1724:20)
#50 RenderObject.\_layoutWithoutResize (package:flutter/src/rendering/object.dart:2771:7)
#51 PipelineOwner.flushLayout (package:flutter/src/rendering/object.dart:1174:18)
#52 PipelineOwner.flushLayout (package:flutter/src/rendering/object.dart:1187:15)
#53 RendererBinding.drawFrame (package:flutter/src/rendering/binding.dart:692:23)
#54 WidgetsBinding.drawFrame (package:flutter/src/widgets/binding.dart:1573:13)
#55 RendererBinding.\_handlePersistentFrameCallback (package:flutter/src/rendering/binding.dart:558:5)
#56 SchedulerBinding.\_invokeFrameCallback (package:flutter/src/scheduler/binding.dart:1430:15)
#57 SchedulerBinding.handleDrawFrame (package:flutter/src/scheduler/binding.dart:1345:9)
#58 SchedulerBinding.\_handleDrawFrame (package:flutter/src/scheduler/binding.dart:1198:5)
#62 \_invoke (dart:ui/hooks.dart:443:10)
#63 PlatformDispatcher.\_drawFrame (dart:ui/platform_dispatcher.dart:450:5)
#64 \_drawFrame (dart:ui/hooks.dart:413:31)
(elided 3 frames from dart:async)

The following RenderObject was being processed when the exception was fired: RenderConstrainedBox#6927c relayoutBoundary=up18 NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none> (can use size)
constraints: BoxConstraints(0.0<=w<=329.3, 0.0<=h<=Infinity)
size: MISSING
additionalConstraints: BoxConstraints(0.0<=w<=Infinity, h=Infinity)
child: RenderFlex#4b94b NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none>
constraints: MISSING
size: MISSING
direction: vertical
mainAxisAlignment: start
mainAxisSize: max
crossAxisAlignment: center
verticalDirection: down
spacing: 0.0
child 1: RenderDecoratedBox#24e03 NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: offset=Offset(0.0, 0.0); flex=null; fit=null
constraints: MISSING
size: MISSING
decoration: BoxDecoration
color: Color(alpha: 1.0000, red: 1.0000, green: 1.0000, blue: 1.0000, colorSpace: ColorSpace.sRGB)
border: Border.all(BorderSide(color: Color(alpha: 1.0000, red: 0.8941, green: 0.9137, blue: 0.8824, colorSpace: ColorSpace.sRGB)))
borderRadius: BorderRadius.circular(14.8)
boxShadow: BoxShadow(Color(alpha: 0.0400, red: 0.0196, green: 0.2824, blue: 0.1451, colorSpace: ColorSpace.sRGB), Offset(0.0, 1.0), 3.0, 0.0, BlurStyle.normal)
configuration: ImageConfiguration(bundle: PlatformAssetBundle#fd3eb(), devicePixelRatio: 2.0, locale: en, textDirection: TextDirection.ltr, platform: android)
child: RenderClipPath#aa80b NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none>
constraints: MISSING
size: MISSING
child: RenderPadding#47c25 NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none>
constraints: MISSING
size: MISSING
padding: EdgeInsets.all(1.0)
textDirection: ltr
RenderObject: RenderConstrainedBox#6927c relayoutBoundary=up18 NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none> (can use size)
constraints: BoxConstraints(0.0<=w<=329.3, 0.0<=h<=Infinity)
size: MISSING
additionalConstraints: BoxConstraints(0.0<=w<=Infinity, h=Infinity)
child: RenderFlex#4b94b NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none>
constraints: MISSING
size: MISSING
direction: vertical
mainAxisAlignment: start
mainAxisSize: max
crossAxisAlignment: center
verticalDirection: down
spacing: 0.0
child 1: RenderDecoratedBox#24e03 NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: offset=Offset(0.0, 0.0); flex=null; fit=null
constraints: MISSING
size: MISSING
decoration: BoxDecoration
color: Color(alpha: 1.0000, red: 1.0000, green: 1.0000, blue: 1.0000, colorSpace: ColorSpace.sRGB)
border: Border.all(BorderSide(color: Color(alpha: 1.0000, red: 0.8941, green: 0.9137, blue: 0.8824, colorSpace: ColorSpace.sRGB)))
borderRadius: BorderRadius.circular(14.8)
boxShadow: BoxShadow(Color(alpha: 0.0400, red: 0.0196, green: 0.2824, blue: 0.1451, colorSpace: ColorSpace.sRGB), Offset(0.0, 1.0), 3.0, 0.0, BlurStyle.normal)
configuration: ImageConfiguration(bundle: PlatformAssetBundle#fd3eb(), devicePixelRatio: 2.0, locale: en, textDirection: TextDirection.ltr, platform: android)
child: RenderClipPath#aa80b NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none>
constraints: MISSING
size: MISSING
child: RenderPadding#47c25 NEEDS-LAYOUT NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
parentData: <none>
constraints: MISSING
size: MISSING
padding: EdgeInsets.all(1.0)
textDirection: ltr
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderConstrainedBox#6927c relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderSingleChildViewport#d4ea8 relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderIgnorePointer#112a8 relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderSemanticsAnnotations#4c4f7 relayoutBoundary=up15 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderPointerListener#d542f relayoutBoundary=up14 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderSemanticsGestureHandler#57f92 relayoutBoundary=up13 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderPointerListener#e05c3 relayoutBoundary=up12 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderScrollSemantics#c2534 relayoutBoundary=up11 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderCustomPaint#6bbfb relayoutBoundary=up10 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_ImageFilterRenderObject#f72eb relayoutBoundary=up9 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderClipRect#e8238 relayoutBoundary=up8 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
LayoutBuilder LayoutBuilder:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:28:14
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderLayoutBuilder#08c01 relayoutBoundary=up7 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
RefreshIndicator RefreshIndicator:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:25:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderStack#ece96 relayoutBoundary=up6 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
Column Column:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/features/admin/presentation/screens/admin_routines_screen.dart:539:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderSingleChildViewport#d4ea8 relayoutBoundary=up17 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════
[GoRouter] popping /admin
[GoRouter] restoring /admin

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderClipRect#e8238 relayoutBoundary=up8
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
LayoutBuilder LayoutBuilder:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:28:14
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderLayoutBuilder#08c01 relayoutBoundary=up7 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
RefreshIndicator RefreshIndicator:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:25:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderStack#ece96 relayoutBoundary=up6 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
Column Column:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/features/admin/presentation/screens/admin_routines_screen.dart:539:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderSingleChildViewport#d4ea8 relayoutBoundary=up17 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}

════════ Exception caught by rendering library ═════════════════════════════════
'package:flutter/src/rendering/object.dart': Failed assertion: line 2857 pos 12: '!\_debugDoingThisLayout': is not true.
The relevant error-causing widget was:
LayoutBuilder LayoutBuilder:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:28:14
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderLayoutBuilder#08c01 relayoutBoundary=up7 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
RefreshIndicator RefreshIndicator:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:25:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderStack#ece96 relayoutBoundary=up6 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
Column Column:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/features/admin/presentation/screens/admin_routines_screen.dart:539:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderSingleChildViewport#d4ea8 relayoutBoundary=up17 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter ( 4149): 📥 Data: {success: true, data: {today: Tue, 22 Dec 2026, month: 2026-12, monthLabel: December 2026, stats: {total_users: 57, total_schools: 5, total_students: 28, total_teachers: 5, total_classes: 3, total_subjects: 6, upcoming_exams: 1, new_admissions: 14, total_income: 3400, total_expenses: 4000, student_attendance_rate: 94.3, teacher_attendance_rate: 63.6, financial_trend: [{month: Jul, income: 0, expense: 0}, {month: Aug, income: 0, expense: 0}, {month: Sep, income: 0, expense: 0}, {month: Oct, income: 500, expense: 0}, {month: Nov, income: 500, expense: 0}, {month: Dec, income: 3400, expense: 4000}], show_finance: true, admissions_trend: [{month: Jul, count: 0}, {month: Aug, count: 0}, {month: Sep, count: 0}, {month: Oct, count: 0}, {month: Nov, count: 0}, {month: Dec, count: 7}], is_global: false}, recentUsers: [{id: 99, name: mobile parent, role: User, joined: 13 hours ago}, {id: 98, name: Dummy, role: Student, joined: 14 hours ago}, {id: 97, name: Mobi student with fee, role: Student, joined: 14 ho
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23
I/flutter ( 4149): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-23&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/student-attendance, per_page: 50, prev_page_url: null, to: null, total: 0}, filters: {session_id: , class_id: , date: 2026-12-23, status: }, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}]}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter ( 4149): 📥 Data: {success: true, data: {leaves: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/leaves, per_page: 20, prev_page_url: null, to: null, total: 0}, filters: {who: , status: pending, search: }, pending: 0}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23
I/flutter ( 4149): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-23&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/teacher-attendance, per_page: 50, prev_page_url: null, to: null, total: 0}, filters: {date: 2026-12-23}}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter ( 4149): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter ( 4149): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 39, student_id: 47442007, name: Mobile student 2, avatar: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, class: Class Five, roll_no: 22, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-21, joined_from: added}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, avatar: null, class: Class Five, roll_no: 4, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 15, student_id: 79109995, name: Fahim Rahman, avatar: null, class: Class Five, roll_no: 5, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 21, student_id: 61020264, name: Dummy Student, avatar: null, class: Class Five, roll_no: 55, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-10, joined_from: added}, {id: 22, student_id: 93353443, name: Rahat Sarkar, avatar: null, class: Cla
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter ( 4149): 📥 Data: {success: true, data: {students: {current_page: 2, data: [{id: 40, student_id: 94695506, name: Mobi student with fee, avatar: https://pathshalabondhu.top/storage/avatars/g2j09xR1lgINsqITRxsFwTsZ8U1LsQJWhzGEFBG3.jpg, class: Class Four, roll_no: 33, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-22, joined_from: admission}, {id: 16, student_id: 26233942, name: Rifat Hasan, avatar: null, class: Class Four, roll_no: 4, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 41, student_id: 61895135, name: Dummy, avatar: null, class: Class Four, roll_no: 44, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-22, joined_from: admission}, {id: 17, student_id: 63671800, name: Mim Akter, avatar: null, class: Class Four, roll_no: 5, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 28, student_id: 61538933, name: Nana Khan, avatar: null, class: Class
W/OnBackInvokedCallback( 4149): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback( 4149): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter ( 4149): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=14
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=14
I/flutter ( 4149): 📥 Data: {success: true, data: {groups: [], filters: {academic_session_id: 4, exam_id: , class_id: 14}, sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 8, name: Ediit}, {id: 7, name: বার্ষিক পরীক্ষা}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}]}}
I/flutter ( 4149): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=10
I/flutter ( 4149): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter ( 4149): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=10
I/flutter ( 4149): 📥 Data: {success: true, data: {groups: [{exam_id: 5, exam: ১ম সাময়িক পরীক্ষা, class_id: 10, class: Class Four, entries: [{id: 2, date: 2026-02-11, subject: English, subject_code: ENG, start_time: 09:00, end_time: 12:00, room_number: 100}, {id: 3, date: 2026-02-12, subject: Bangla, subject_code: BAN, start_time: 09:00, end_time: 12:00, room_number: 100}]}], filters: {academic_session_id: 4, exam_id: , class_id: 10}, sessions: [{id: 4, title: 2026, is_current: true}, {id: 5, title: 2025, is_current: false}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 8, name: Ediit}, {id: 7, name: বার্ষিক পরীক্ষা}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}]}}

════════ Exception caught by rendering library ═════════════════════════════════
BoxConstraints forces an infinite height.
The relevant error-causing widget was:
ConstrainedBox ConstrainedBox:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:32:20
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderConstrainedBox#ee868 relayoutBoundary=up18 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderSingleChildViewport#0c3a2 relayoutBoundary=up17 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderIgnorePointer#a844f relayoutBoundary=up16 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderSemanticsAnnotations#6a56a relayoutBoundary=up15 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderPointerListener#3a0ff relayoutBoundary=up14 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderSemanticsGestureHandler#48011 relayoutBoundary=up13 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderPointerListener#558dd relayoutBoundary=up12 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderScrollSemantics#7893c relayoutBoundary=up11 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderCustomPaint#954ff relayoutBoundary=up10 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_ImageFilterRenderObject#b8ee0 relayoutBoundary=up9 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderClipRect#45771 relayoutBoundary=up8 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
LayoutBuilder LayoutBuilder:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:28:14
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderLayoutBuilder#ef519 relayoutBoundary=up7 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
RefreshIndicator RefreshIndicator:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:25:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: RenderStack#ae5b6 relayoutBoundary=up6 NEEDS-PAINT NEEDS-COMPOSITING-BITS-UPDATE
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
Column Column:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/features/admin/presentation/screens/admin_routines_screen.dart:578:12
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by rendering library ═════════════════════════════════
RenderBox was not laid out: \_RenderSingleChildViewport#0c3a2 relayoutBoundary=up17 NEEDS-PAINT
'package:flutter/src/rendering/box.dart':
Failed assertion: line 2251 pos 12: 'hasSize'
The relevant error-causing widget was:
SingleChildScrollView SingleChildScrollView:file:///Users/shakib/Apps/flutter_apps/pathshala_bondhu/lib/shared/widgets/app_refreshable.dart:30:18
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════

════════ Exception caught by gestures library ══════════════════════════════════
Cannot hit test a render box with no size.
════════════════════════════════════════════════════════════════════════════════
