Restarted application in 6,283ms.
I/FLTFireMsgService(11436): FlutterFirebaseMessagingBackgroundService started!
W/FLTFireMsgService(11436): Attempted to start a duplicate background isolate. Returning...
I/flutter (11436): 📢 Created channel: General Notifications
I/flutter (11436): 📢 Created channel: Fee Payment
I/flutter (11436): 📢 Created channel: Attendance
I/flutter (11436): 📢 Created channel: Results
I/flutter (11436): 📢 Created channel: Announcements
I/flutter (11436): 📢 Created channel: Reminders
I/flutter (11436): 📢 Created channel: System Notifications
I/flutter (11436): 🔔 [NotificationPermission] Loaded state:
I/flutter (11436): hasRequestedPermission: true
I/flutter (11436): denialCount: 0
I/flutter (11436): status: NotificationPermissionStatus.granted
I/flutter (11436): 🔔 [NotificationPermission] Android SDK: 33
I/flutter (11436): 🔔 [NotificationPermission] Current status: NotificationPermissionStatus.granted
I/flutter (11436): 🔔 [NotificationPermission] State saved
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
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {device_id: [redacted]}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/me
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/notifications/unread/count
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/students?page=1&status=current
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/admissions?page=1
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/profile
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/notifications/unread/count
I/flutter (11436): 📥 Data: {success: true, unread_count: 0}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter (11436): 📥 Data: {success: true, message: Device saved.}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter (11436): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/students?page=1&status=current
I/flutter (11436): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 41, name: Dummy, student_id: 61895135, session: 2026, roll_no: 44, class: Class Four, left_on: 2026-12-22, joined_on: 2026-12-22, joined_from: admission}, {id: 40, name: Mobi student with fee, student_id: 94695506, session: 2026, roll_no: 33, class: Class Four, left_on: null, joined_on: 2026-12-22, joined_from: admission}, {id: 39, name: Mobile student 2, student_id: 47442007, session: 2026, roll_no: 22, class: Class Five, left_on: null, joined_on: 2026-12-21, joined_from: added}, {id: 38, name: Mobile student, student_id: 88781018, session: 2026, roll_no: 22, class: Class Four, left_on: null, joined_on: 2026-12-21, joined_from: added}, {id: 37, name: Chat User, student_id: 20611437, session: 2026, roll_no: 99, class: Class Five, left_on: null, joined_on: 2026-12-21, joined_from: admission}, {id: 35, name: আসিফ মাহমুদ, student_id: 74023085, session: 2026, roll_no: 107, class: Class Four, left_on: null, joined_on: 20
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/admissions?page=1
I/flutter (11436): 📥 Data: {success: true, data: {admissions: {current_page: 1, data: [{id: 17, student_name: Tania Sultana, student_code: 78850987, cost: 400.00, admission_date: 22 Dec 2026}, {id: 16, student_name: Dummy, student_code: 61895135, cost: 400.00, admission_date: 22 Dec 2026}, {id: 15, student_name: Mobi student with fee, student_code: 94695506, cost: 400.00, admission_date: 22 Dec 2026}, {id: 14, student_name: Chat User, student_code: 20611437, cost: 500.00, admission_date: 21 Dec 2026}, {id: 12, student_name: আসিফ মাহমুদ, student_code: 74023085, cost: 0.00, admission_date: 01 Jan 2026}, {id: 13, student_name: নুসরাত জাহান, student_code: 37924106, cost: 0.00, admission_date: 01 Jan 2026}, {id: 11, student_name: Shuvo Das, student_code: 55672491, cost: 0.00, admission_date: 01 Feb 2026}, {id: 10, student_name: Tania Sultana, student_code: 78850987, cost: 0.00, admission_date: 01 Feb 2026}, {id: 7, student_name: Imran Hossain, student_code: 62801854, cost: 0.00, admissio
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees?page=1
I/flutter (11436): 📥 Data: {success: true, data: {monthlyFees: {current_page: 1, data: [{id: 18, student: Mou Rani, class: Class Four, month: December, payment_year: 2026, amount: 400, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 17, student: Rakib Hasan, class: Class Five, month: March, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-22, before_admission: false}, {id: 16, student: Rakib Hasan, class: Class Five, month: October, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 15, student: Rakib Hasan, class: Class Five, month: November, payment_year: 2026, amount: 500, discount: 0, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 14, student: Rakib Hasan, class: Class Five, month: December, payment_year: 2026, amount: 500, discount: 100, status: paid, paid_date: 2026-12-17, before_admission: false}, {id: 11, student: Mim Akter, class: Class Four, month: January, payment_year
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/create
I/flutter (11436): 📥 Data: {success: true, data: {monthlyFee: null, prefill: {class_id: null, student_id: null, month: December, year: 2026}, students: [], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], feeAmounts: {9: 500, 10: 400, 14: 500}, years: [2027, 2026, 2025, 2024, 2023]}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/profile
I/flutter (11436): 📥 Data: {success: true, data: {status: null}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/dashboard
I/flutter (11436): 📥 Data: {success: true, data: {today: Tue, 22 Dec 2026, month: 2026-12, monthLabel: December 2026, stats: {total_users: 57, total_schools: 5, total_students: 28, total_teachers: 5, total_classes: 3, total_subjects: 6, upcoming_exams: 0, new_admissions: 14, total_income: 3400, total_expenses: 4000, student_attendance_rate: 94.3, teacher_attendance_rate: 63.6, financial_trend: [{month: Jul, income: 0, expense: 0}, {month: Aug, income: 0, expense: 0}, {month: Sep, income: 0, expense: 0}, {month: Oct, income: 500, expense: 0}, {month: Nov, income: 500, expense: 0}, {month: Dec, income: 3400, expense: 4000}], show_finance: true, admissions_trend: [{month: Jul, count: 0}, {month: Aug, count: 0}, {month: Sep, count: 0}, {month: Oct, count: 0}, {month: Nov, count: 0}, {month: Dec, count: 7}], is_global: false}, recentUsers: [{id: 99, name: mobile parent, role: User, joined: 12 hours ago}, {id: 98, name: Dummy, role: Student, joined: 13 hours ago}, {id: 97, name: Mobi student with fee, role: Student, joined: 13 ho
I/Choreographer(11436): Skipped 48 frames! The application may be doing too much work on its main thread.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/me
I/flutter (11436): 📥 Data: {success: true, data: {user: {id: 32, name: Rashed Islam, email: [redacted], avatar_url: null, roles: [school-admin]}, school: {id: 3, name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, email: [redacted], phone: [redacted], address: রাণীগঞ্জ বাজার, ঘোড়াঘাট, দিনাজপুর, logo_url: https://pathshalabondhu.top/storage/school-logos/697cac5f1b886.webp, is_active: true}, features: [student_attendance, smart_attendance, teacher_attendance, leave_management, exams, admit_cards, results, question_bank, online_exam, promotion, transfer_certificate, student_progress, class_routine, diary, book_list, parents, sms, fees, expenses, invoice_customizer, employees, staff_access], access: null, menu: [{type: link, label: Dashboard, icon: bi-speedometer2, children: [], api_path: /api/v1/admin/dashboard}, {type: divider, label: null}, {type: link, label: Student, icon: bi-people, children: [{label: All Students, icon: bi-person
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/parents?page=1
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-22
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-22
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {device_id: [redacted]}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/parents?page=1
I/flutter (11436): 📥 Data: {success: true, data: {parents: {current_page: 1, data: [{id: 31, father_name: mobile parent first, father_job: null, mother_name: null, mother_job: null, parent_unique_id: 98351072, parent_phone: 01714325526, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 29, father_name: আব্দুল মালেক, father_job: কৃষক, mother_name: রুমা বেগম, mother_job: গৃহিণী, parent_unique_id: 40612748, parent_phone: 01321000106, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 30, father_name: শফিকুল ইসলাম, father_job: দোকানদার, mother_name: ফাতেমা খাতুন, mother_job: গৃহিণী, parent_unique_id: 80262764, parent_phone: 01421000107, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 27, father_name: Gopal Das, father_job: Teacher, mother_name: Mita Rani Das, m
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teacher-attendance?date=2026-12-22
I/flutter (11436): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [{id: 12, date: 2026-12-22, teacher: Abdul Karim, department: Social Science Department, check_in_time: 08:00, check_out_time: 20:00, status: present, remarks: null, marked_by: Rashed Islam}, {id: 13, date: 2026-12-22, teacher: Abdullah, department: English, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}, {id: 14, date: 2026-12-22, teacher: Jasim Uddin, department: Religion & Moral Education Department, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}, {id: 15, date: 2026-12-22, teacher: Kamal Hossain, department: ICT Department, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}, {id: 16, date: 2026-12-22, teacher: Mir Ali, department: Social Science Department, check_in_time: null, check_out_time: null, status: present, remarks: null, marked_by: Rashed Islam}], first_page_url: https://p
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/student-attendance?date=2026-12-22
I/flutter (11436): 📥 Data: {success: true, data: {attendances: {current_page: 1, data: [{id: 75, date: 2026-12-22, student: Chat User, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 74, date: 2026-12-22, student: Rumon Hasan, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 73, date: 2026-12-22, student: Roki Hasan, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 72, date: 2026-12-22, student: Ekramul Hasan, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 71, date: 2026-12-22, student: Rahat Sarkar, class: Class Five, status: present, remarks: null, marked_by: Rashed Islam, marked_at: 2026-12-22T05:32:24+00:00, source: manual}, {id: 70, date: 2026-12-22, student: Dummy Student,
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/leaves?status=pending
I/flutter (11436): 📥 Data: {success: true, data: {leaves: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/leaves?status=pending&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/leaves, per_page: 20, prev_page_url: null, to: null, total: 0}, filters: {who: , status: pending, search: }, pending: 0}}
I/Choreographer(11436): Skipped 33 frames! The application may be doing too much work on its main thread.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes
I/flutter (11436): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid
I/flutter (11436): 📥 Data: {success: true, data: {students: {current_page: 1, data: [{id: 39, student_id: 47442007, name: Mobile student 2, avatar: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, class: Class Five, roll_no: 22, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-21, joined_from: added}, {id: 14, student_id: 32060523, name: Nayeem Ahmed, avatar: null, class: Class Five, roll_no: 4, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 15, student_id: 79109995, name: Fahim Rahman, avatar: null, class: Class Five, roll_no: 5, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 21, student_id: 61020264, name: Dummy Student, avatar: null, class: Class Five, roll_no: 55, fee_amount: 500, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-10, joined_from: added}, {id: 22, student_id: 93353443, name: Rahat Sarkar, avatar: null, class: Cla
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/device-token
I/flutter (11436): 📥 Data: {success: true, message: Device saved.}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fees/unpaid?page=2
I/flutter (11436): 📥 Data: {success: true, data: {students: {current_page: 2, data: [{id: 40, student_id: 94695506, name: Mobi student with fee, avatar: https://pathshalabondhu.top/storage/avatars/g2j09xR1lgINsqITRxsFwTsZ8U1LsQJWhzGEFBG3.jpg, class: Class Four, roll_no: 33, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-22, joined_from: admission}, {id: 16, student_id: 26233942, name: Rifat Hasan, avatar: null, class: Class Four, roll_no: 4, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 41, student_id: 61895135, name: Dummy, avatar: null, class: Class Four, roll_no: 44, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-12-22, joined_from: admission}, {id: 17, student_id: 63671800, name: Mim Akter, avatar: null, class: Class Four, roll_no: 5, fee_amount: 400, status: unbilled, monthly_fee_id: null, joined_on: 2026-01-30, joined_from: added}, {id: 28, student_id: 61538933, name: Nana Khan, avatar: null, class: Class
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, data: {exams: {current_page: 1, data: [{id: 7, name: বার্ষিক পরীক্ষা, is_active: true}, {id: 5, name: ১ম সাময়িক পরীক্ষা, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/exams, per_page: 10, prev_page_url: null, to: 2, total: 2}}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (11436): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
[GoRouter] popping /admin
[GoRouter] restoring /admin
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, data: {exams: {current_page: 1, data: [{id: 7, name: বার্ষিক পরীক্ষা, is_active: true}, {id: 5, name: ১ম সাময়িক পরীক্ষা, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/exams, per_page: 10, prev_page_url: null, to: 2, total: 2}}}
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 424 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 384 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {name: New}
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, message: Exam created successfully., redirect_to: /api/v1/admin/exams}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, data: {exams: {current_page: 1, data: [{id: 8, name: New, is_active: true}, {id: 7, name: বার্ষিক পরীক্ষা, is_active: true}, {id: 5, name: ১ম সাময়িক পরীক্ষা, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/exams, per_page: 10, prev_page_url: null, to: 3, total: 3}}}
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 384 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 384 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ➡️ [REQUEST] PUT https://pathshalabondhu.top/api/v1/admin/exams/8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {name: Ediit, is_active: true}
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams/8
I/flutter (11436): 📥 Data: {success: true, message: Exam updated successfully., redirect_to: /api/v1/admin/exams}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, data: {exams: {current_page: 1, data: [{id: 8, name: Ediit, is_active: true}, {id: 7, name: বার্ষিক পরীক্ষা, is_active: true}, {id: 5, name: ১ম সাময়িক পরীক্ষা, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/exams, per_page: 10, prev_page_url: null, to: 3, total: 3}}}
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 388 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ➡️ [REQUEST] PUT https://pathshalabondhu.top/api/v1/admin/exams/8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {name: Ediit, is_active: false}
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams/8
I/flutter (11436): 📥 Data: {success: true, message: Exam updated successfully., redirect_to: /api/v1/admin/exams}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, data: {exams: {current_page: 1, data: [{id: 8, name: Ediit, is_active: false}, {id: 7, name: বার্ষিক পরীক্ষা, is_active: true}, {id: 5, name: ১ম সাময়িক পরীক্ষা, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/exams, per_page: 10, prev_page_url: null, to: 3, total: 3}}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (11436): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/results/store-student
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {student_id: 39, class_id: 9, exam_id: 7, marks: {5: 80, 6: 80, 7: 80, 8: 50, 9: 80, 10: 80}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/store-student
I/flutter (11436): 📥 Data: {success: true, message: Results saved successfully, averageGPA: 5.00, grade: A+, status: PASSED, totalSubjects: 6}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {results: {current_page: 1, data: [{key: 39-7, student_id: 39, exam_id: 7, student_name: Mobile student 2, roll_no: 22, avatar_url: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, class_name: Class Five, exam_name: বার্ষিক পরীক্ষা, total_marks: 450, average_gpa: 5.00, grade: A+, status: PASSED}], first_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=7&page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=7&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=7&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/results, per_page: 15, prev_page_url: null, to: 1, total: 1}, classes: [{id: 9, name: Class
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {results: {current_page: 1, data: [{key: 27-7, student_id: 27, exam_id: 7, student_name: Shakib Ahmed, roll_no: 66, avatar_url: null, class_name: Class Four, exam_name: বার্ষিক পরীক্ষা, total_marks: 435, average_gpa: 4.83, grade: A, status: PASSED}], first_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=7&page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=7&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=7&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/results, per_page: 15, prev_page_url: null, to: 1, total: 1}, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 5, name
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/details/27/7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/details/27/7
I/flutter (11436): 📥 Data: {success: true, data: {student: {name: Shakib Ahmed, roll: 66, avatar: null, class: Class Four}, exam: বার্ষিক পরীক্ষা, subjects: [{name: Bangla, marks: 75.00, grade: A, gpa: 4.00}, {name: English, marks: 80.00, grade: A+, gpa: 5.00}, {name: Mathematics, marks: 80.00, grade: A+, gpa: 5.00}, {name: Information & Communication Technology, marks: 40.00, grade: A+, gpa: 5.00}, {name: Religion & Moral Education, marks: 80.00, grade: A+, gpa: 5.00}, {name: Social Science, marks: 80.00, grade: A+, gpa: 5.00}], total_marks: 435, gpa: 4.83, total_grade: A, status: PASSED}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/details/27/7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/details/27/7
I/flutter (11436): 📥 Data: {success: true, data: {student: {name: Shakib Ahmed, roll: 66, avatar: null, class: Class Four}, exam: বার্ষিক পরীক্ষা, subjects: [{name: Bangla, marks: 75.00, grade: A, gpa: 4.00}, {name: English, marks: 80.00, grade: A+, gpa: 5.00}, {name: Mathematics, marks: 80.00, grade: A+, gpa: 5.00}, {name: Information & Communication Technology, marks: 40.00, grade: A+, gpa: 5.00}, {name: Religion & Moral Education, marks: 80.00, grade: A+, gpa: 5.00}, {name: Social Science, marks: 80.00, grade: A+, gpa: 5.00}], total_marks: 435, gpa: 4.83, total_grade: A, status: PASSED}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 444 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/results/store-student
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {student_id: 39, class_id: 9, exam_id: 7, marks: {5: 90.0, 6: 80.0, 7: 80.0, 8: 50.0, 9: 80.0, 10: 80.0}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/store-student
I/flutter (11436): 📥 Data: {success: true, message: Results saved successfully, averageGPA: 5.00, grade: A+, status: PASSED, totalSubjects: 6}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=7
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/7
I/flutter (11436): 📥 Data: {success: true, data: {schoolClass: {id: 9, name: Class Five}, exam: {id: 7, name: বার্ষিক পরীক্ষা}, students: [{key: 39|7, student_name: Mobile student 2, roll_no: 22, avatar_url: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, total_marks: 460, average_gpa: 5.00, grade: A+, status: PASSED, is_public: false}]}}
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/results/publish
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {items: [9|7], action: publish, scope: class}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/publish
I/flutter (11436): 📥 Data: {success: true, message: Results for 1 class(es) published successfully., redirect_to: null}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/7
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/7
I/flutter (11436): 📥 Data: {success: true, data: {schoolClass: {id: 9, name: Class Five}, exam: {id: 7, name: বার্ষিক পরীক্ষা}, students: [{key: 39|7, student_name: Mobile student 2, roll_no: 22, avatar_url: https://pathshalabondhu.top/storage/avatars/1hoSS4HsVbHRW4xUQZrdRphdJLE2dchno6AHZD3L.jpg, total_marks: 460, average_gpa: 5.00, grade: A+, status: PASSED, is_public: true}]}}
[GoRouter] popping /admin
[GoRouter] restoring /admin
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 384 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/exams
I/flutter (11436): 📥 Data: {success: true, data: {exams: {current_page: 1, data: [{id: 8, name: Ediit, is_active: false}, {id: 7, name: বার্ষিক পরীক্ষা, is_active: true}, {id: 5, name: ১ম সাময়িক পরীক্ষা, is_active: true}], first_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/exams?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/exams, per_page: 10, prev_page_url: null, to: 3, total: 3}}}
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (11436): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {results: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/results, per_page: 15, prev_page_url: null, to: null, total: 0}, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 7, name: বার্ষিক পরীক্ষা}, {id: 8, name: Ediit}], years: [2025, 2026], filters: {year: 2026, class_id: 10, exam_id: 8, search: }}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/publish-details/10/8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/publish-details/10/8
I/flutter (11436): 📥 Data: {success: true, data: {schoolClass: {id: 10, name: Class Four}, exam: {id: 8, name: Ediit}, students: []}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/8
I/flutter (11436): 📥 Data: {success: true, data: {schoolClass: {id: 9, name: Class Five}, exam: {id: 8, name: Ediit}, students: []}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {results: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/results, per_page: 15, prev_page_url: null, to: null, total: 0}, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 7, name: বার্ষিক পরীক্ষা}, {id: 8, name: Ediit}], years: [2025, 2026], filters: {year: 2026, class_id: 9, exam_id: 8, search: }}}
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(11436): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(11436): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(11436): show(ime(), fromIme=true)
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
D/InputMethodManager(11436): showSoftInput() view=io.flutter.embedding.android.FlutterView{8c524fc VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(11436): Flattened final assist data: 440 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(11436): The input method toggled cursor monitoring on
D/InsetsController(11436): show(ime(), fromIme=true)
D/InsetsController(11436): show(ime(), fromIme=true)
I/flutter (11436): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/results/store-student
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): 📤 Body: {student_id: 13, class_id: 9, exam_id: 8, marks: {5: 60, 6: 60, 7: 60, 8: 50, 9: 60, 10: 55}}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/store-student
I/flutter (11436): 📥 Data: {success: true, message: Results saved successfully, averageGPA: 3.67, grade: A−, status: PASSED, totalSubjects: 6}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
D/FlutterJNI(11436): Sending viewport metrics to the engine.
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=10&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {results: {current_page: 1, data: [], first_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8&page=1, from: null, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/results?class_id=10&exam_id=8&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/results, per_page: 15, prev_page_url: null, to: null, total: 0}, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 7, name: বার্ষিক পরীক্ষা}, {id: 8, name: Ediit}], years: [2025, 2026], filters: {year: 2026, class_id: 10, exam_id: 8, search: }}}
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/create?class_id=9&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 7, name: বার্ষিক পরীক্ষা}, {id: 5, name: ১ম সাময়িক পরীক্ষা}], years: [2025, 2026], grades: [{id: 29, name: A+, point: 5, mark_min: 80, mark_max: 100, max_marks: 100, grade_system_id: 5}, {id: 36, name: A+, point: 5, mark_min: 40, mark_max: 50, max_marks: 50, grade_system_id: 6}, {id: 30, name: A, point: 4, mark_min: 70, mark_max: 79, max_marks: 100, grade_system_id: 5}, {id: 37, name: A, point: 4, mark_min: 35, mark_max: 39, max_marks: 50, grade_system_id: 6}, {id: 31, name: A−, point: 3.5, mark_min: 60, mark_max: 69, max_marks: 100, grade_system_id: 5}, {id: 38, name: A−, point: 3.5, mark_min: 30, mark_max: 34, max_marks: 50, grade_system_id: 6}, {id: 32, name: B, point: 3, mark_min: 50, mark_max: 59, max_marks: 100, grade_system_id: 5}, {id: 39, name: B, point: 3, mark_min: 25, mark_max: 29, max_marks:
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8
I/flutter (11436): 📥 Data: {success: true, data: {results: {current_page: 1, data: [{key: 13-8, student_id: 13, exam_id: 8, student_name: Rakib Hasan, roll_no: 3, avatar_url: null, class_name: Class Five, exam_name: Ediit, total_marks: 345, average_gpa: 3.67, grade: A−, status: PASSED}], first_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8&page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8&page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/results?class_id=9&exam_id=8&page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/results, per_page: 15, prev_page_url: null, to: 1, total: 1}, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}], exams: [{id: 5, name: ১ম সাময়িক পরী
I/flutter (11436): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/8
I/flutter (11436): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (11436): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/results/publish-details/9/8
I/flutter (11436): 📥 Data: {success: true, data: {schoolClass: {id: 9, name: Class Five}, exam: {id: 8, name: Ediit}, students: [{key: 13|8, student_name: Rakib Hasan, roll_no: 3, avatar_url: null, total_marks: 345, average_gpa: 3.67, grade: A−, status: PASSED, is_public: false}]}}
