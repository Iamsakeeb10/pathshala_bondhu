1. I switched to language english but still drawer options has bangla label check this and full app for similar issues. But also when adding keys follow @docs/glossary.md

2. It will be better if we can move subjects grade system chips into appbar icons in one icon press these two will show for clean ui.

ce ready in 1148ms (count=null, ok=null)
I/flutter (17988): [AdminDashboard] leaves ready in 1148ms (count=null)
I/flutter (17988): [AdminDashboard] dues ready in 1148ms (count=null, amount=null)
I/flutter (17988): [AdminDashboard] load finished in 1149ms
W/OnBackInvokedCallback(17988): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(17988): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (17988): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 14, name: Class Three, numeric_value: 3, students_count: 0}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 3, total: 3}, filters: {search: }}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=14
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=14
I/flutter (17988): 📥 Data: {success: true, data: {groups: [], filters: {academic_session_id: 8, exam_id: , class_id: 14}, sessions: [{id: 8, title: 2027, is_current: true}, {id: 4, title: 2026, is_current: false}, {id: 5, title: 2025, is_current: false}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 7, name: বার্ষিক পরীক্ষা}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}]}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=10
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=10
I/flutter (17988): 📥 Data: {success: true, data: {groups: [], filters: {academic_session_id: 8, exam_id: , class_id: 10}, sessions: [{id: 8, title: 2027, is_current: true}, {id: 4, title: 2026, is_current: false}, {id: 5, title: 2025, is_current: false}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 7, name: বার্ষিক পরীক্ষা}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}]}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=9
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/routines/exam?class_id=9
I/flutter (17988): 📥 Data: {success: true, data: {groups: [], filters: {academic_session_id: 8, exam_id: , class_id: 9}, sessions: [{id: 8, title: 2027, is_current: true}, {id: 4, title: 2026, is_current: false}, {id: 5, title: 2025, is_current: false}], exams: [{id: 5, name: ১ম সাময়িক পরীক্ষা}, {id: 7, name: বার্ষিক পরীক্ষা}], classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 14, name: Class Three}]}}

Check routines not showing routine but check if api has data. Also add option to filter based on session wise also if api supports check @API.md

ion_collected,year,available_years,year_totals,months,unpriced_students feeTotalCollected=9400 feeTotalDue=90000 feeMonthly=null feeAdmission=null feeOther=null monthKeys=month,year,name,days,start,end,is_future,is_current,expected,tuition_collected,other_collected,admission_collected,collected,due,collection_rate,receivable,monthly_fee_collected,admission_fees,other_fees,total_collected monthCollected=4800 monthDue=10700
I/flutter (17988): [AdminDashboard] GET /admin/dashboard {refresh: 1} (attempt 1) -> 200 network=630ms parse=1ms
I/flutter (17988): [AdminDashboard] dashboard ready in 632ms
I/flutter (17988): [AdminDashboard] parsed student={attended=1/28 present=1 late=0 enrolled=28 total=1 notTaken=false} teacher={attended=0/6 present=0 late=0 enrolled=6 total=0 notTaken=true} leaves=0 dues=25/10700 totalCollected=9400 totalDue=90000 monthFees=4800/10700 monthIncome=4800 monthExpense=4000 classes=3
I/flutter (17988): [AdminDashboard] fallbacks started: studentAttendance=false, teacherAttendance=false, leaves=false, dues=false, classes=false
I/flutter (17988): [AdminDashboard] studentAttendance ready in 633ms (count=null, ok=null)
I/flutter (17988): [AdminDashboard] teacherAttendance ready in 633ms (count=null, ok=null)
I/flutter (17988): [AdminDashboard] leaves ready in 634ms (count=null)
I/flutter (17988): [AdminDashboard] dues ready in 634ms (count=null, amount=null)
I/flutter (17988): [AdminDashboard] load finished in 634ms
W/OnBackInvokedCallback(17988): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(17988): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types/2/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types/2/edit
I/flutter (17988): 📥 Data: {success: true, data: {feeType: {id: 2, school_id: 3, name: Session Fee, description: null, is_active: true}, schools: [{id: 3, name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}]}}
[GoRouter] popping /admin
[GoRouter] restoring /admin
W/OnBackInvokedCallback(17988): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(17988): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/fee-types/2/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/fee-types/2/edit
I/flutter (17988): 📥 Data: {success: true, data: {feeType: {id: 2, school_id: 3, name: Session Fee, description: null, is_active: true}, schools: [{id: 3, name: হাফে

when i press on a existig fee type in edit name missing but in list it's there. Check other bugs related like this.

when adding new fee type not showing in list real time. Need to pull refresh again.

ax_marks: 100, classes_count: 3, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 6, name: English, code: ENG, max_marks: 100, classes_count: 3, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 5, name: Bangla, code: BAN, max_marks: 100, classes_count: 3, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}], first_page_url: https://pathshalabondhu.top/api/
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/15/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/14/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/10/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/9/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/15/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 15, name: Class Ten, numeric_value: 10, subject_ids: []}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/14/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 14, name: Class Three, numeric_value: 3, subject_ids: [9, 8, 7, 6, 5]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/9/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 9, name: Class Five, numeric_value: 5, subject_ids: [5, 6, 7, 8, 9, 10]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/10/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 10, name: Class Four, numeric_value: 4, subject_ids: [5, 6, 7, 8, 9, 10]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ➡️ [REQUEST] PUT https://pathshalabondhu.top/api/v1/admin/classes/15
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): 📤 Body: {name: Class Ten, numeric_value: 10, subjects: [5, 6, 7, 8, 9, 10]}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/15
I/flutter (17988): 📥 Data: {success: true, message: Class updated successfully., redirect_to: /api/v1/admin/classes}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/subjects
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (17988): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 15, name: Class Ten, numeric_value: 10, students_count: 0, sections: []}, {id: 14, name: Class Three, numeric_value: 3, students_count: 0, sections: []}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19, sections: []}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9, sections: []}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 4, total: 4}, filters: {search: }}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/subjects
I/flutter (17988): 📥 Data: {success: true, data: {subjects: {current_page: 1, data: [{id: 10, name: Social Science, code: SOC, max_marks: 100, classes_count: 3, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 9, name: Religion & Moral Education, code: REL, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 8, name: Information & Communication Technology, code: ICT, max_marks: 50, classes_count: 4, grade_system: {name: 50-Mark System, max_marks: 50, grades_count: 7}}, {id: 7, name: Mathematics, code: MATH, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 6, name: English, code: ENG, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 5, name: Bangla, code: BAN, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}], first_page_url: https://pathshalabondhu.top/api/
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/15/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/14/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/10/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes/9/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/15/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 15, name: Class Ten, numeric_value: 10, subject_ids: [5, 6, 7, 8, 9, 10]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/14/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 14, name: Class Three, numeric_value: 3, subject_ids: [9, 8, 7, 6, 5]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/9/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 9, name: Class Five, numeric_value: 5, subject_ids: [5, 6, 7, 8, 9, 10]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes/10/edit
I/flutter (17988): 📥 Data: {success: true, data: {schoolClass: {id: 10, name: Class Four, numeric_value: 4, subject_ids: [5, 6, 7, 8, 9, 10]}, sections: [], subjects: [{id: 5, name: Bangla, code: BAN}, {id: 6, name: English, code: ENG}, {id: 7, name: Mathematics, code: MATH}, {id: 8, name: Information & Communication Technology, code: ICT}, {id: 9, name: Religion & Moral Education, code: REL}, {id: 10, name: Social Science, code: SOC}]}}
2
D/InputMethodManager(17988): showSoftInput() view=io.flutter.embedding.android.FlutterView{a195f1e VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
I/AssistStructure(17988): Flattened final assist data: 388 bytes, containing 1 windows, 3 views
D/InputConnectionAdaptor(17988): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(17988): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(17988): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(17988): show(ime(), fromIme=true)
11
D/FlutterJNI(17988): Sending viewport metrics to the engine.
I/flutter (17988): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): 📤 Body: {class_id: 15, amount: 500, status: active}
15
D/FlutterJNI(17988): Sending viewport metrics to the engine.
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts
I/flutter (17988): 📥 Data: {success: true, message: Monthly fee amount created successfully., redirect_to: /api/v1/admin/monthly-fee-amounts}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts/get-amount?class_id=15
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts/get-amount?class_id=15
I/flutter (17988): 📥 Data: {success: true, data: {id: 6, class_id: 15, amount: 500.00, status: active}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts/6/edit
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/monthly-fee-amounts/6/edit
I/flutter (17988): 📥 Data: {success: true, data: {feeAmount: {id: 6, class_id: 15, amount: 500, status: active}, classes: [{id: 9, name: Class Five}, {id: 10, name: Class Four}, {id: 15, name: Class Ten}, {id: 14, name: Class Three}]}}
D/InputMethodManager(17988): showSoftInput() view=io.flutter.embedding.android.FlutterView{a195f1e VFE...... .F...... 0,0-720,1504 #1 aid=1073741824} flags=0 reason=SHOW_SOFT_INPUT
D/InputConnectionAdaptor(17988): The input method toggled cursor monitoring on
W/OnBackInvokedCallback(17988): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(17988): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
D/InsetsController(17988): show(ime(), fromIme=true)
12
D/FlutterJNI(17988): Sending viewport metrics to the engine.
[GoRouter] popping /admin
[GoRouter] restoring /admin
15
D/FlutterJNI(17988): Sending viewport metrics to the engine.

I already set class monthly fee when creating new batch but after creating from details I can see Set monthly fee button also when press the field is empty but I already set the fee. before. also shows which class for but i am already iside class Ten. This is confusing. Also creting new class/batch is confusing as sheet apeears in three steps one after another instead show all in one sheet for better ux.

in add teacher show required fields with \* and in password field show toggle to hide/show password.

Shows incorrect snackbar of validation but I filled all fields still shows Please complete the required fields.

Also in login credentials shows items value like this fiedls name in label also inside fields

When press on a teacher list item from teachers list shows empty fix this also. also add teacher phone number add if have api support.

also add edit teacher details if api supports.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
D/FlutterJNI(17988): Sending viewport metrics to the engine.
I/flutter (17988): ➡️ [REQUEST] POST https://pathshalabondhu.top/api/v1/admin/teachers
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): 📤 Body: {fields: {name: Shakib, email: [redacted], password: [redacted], department: vvgv, specialization: fgghhh}, files: [{field: avatar, filename: scaled_1000039283.png}]}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teachers
I/flutter (17988): 📥 Data: {success: true, message: Teacher created successfully., credentials: {title: Teacher login, items: [{label: Email, value: shakib@gmail.com}, {label: Password, value: 123456}]}, redirect_to: /api/v1/admin/teachers}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teachers?page=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teachers?page=1
I/flutter (17988): 📥 Data: {success: true, data: {teachers: {current_page: 1, data: [{id: 16, name: Shakib, email: [redacted], phone: [redacted], department: vvgv, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 15, name: devtest, email: [redacted], phone: [redacted], department: Dolorem maiores libe, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 14, name: Mir Ali, email: [redacted], phone: [redacted], department: Social Science Department, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 13, name: Jasim Uddin, email: [redacted], phone: [redacted], department: Religion & Moral Education Department, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা}, {id: 12, name: Abdul Karim, email: [redacted], phone: [redacted], department: Social Science Department, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাস�
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teachers/16
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teachers/16
I/flutter (17988): 📥 Data: {success: true, data: {teacher: {id: 16, name: Shakib, email: [redacted], phone: [redacted], avatar_url: https://pathshalabondhu.top/storage/avatars/n71kAQoEKdAldhhA4vT5VmKBtqPiY5zuPi14XxYk.jpg, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, department: vvgv, specialization: fgghhh, hire_date: null, bio: null, cv_url: null, background_form_url: null}, idCard: {student: {kind: teacher, id: 16, name: Shakib, department: vvgv, specialization: fgghhh, phone: [redacted], hire_date: null, photo_url: https://pathshalabondhu.top/storage/avatars/n71kAQoEKdAldhhA4vT5VmKBtqPiY5zuPi14XxYk.jpg, qr: https://pathshalabondhu.top/smart-attendance/s/BGvR5xvQD7m5wItaC2qM}, school: {name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, address: রাণীগঞ্জ বাজার, ঘোড়াঘাট, দিনাজপুর, phone: [redacted], logo_url: https://pathshalabondhu.top/storage/school-logos/697cac5f1b886.webp}, design:
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teachers/14
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teachers/14
I/flutter (17988): 📥 Data: {success: true, data: {teacher: {id: 14, name: Mir Ali, email: [redacted], phone: [redacted], avatar_url: null, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, department: Social Science Department, specialization: Social Science, hire_date: 2026-01-03, bio: null, cv_url: null, background_form_url: null}, idCard: {student: {kind: teacher, id: 14, name: Mir Ali, department: Social Science Department, specialization: Social Science, phone: [redacted], hire_date: 03/01/2026, photo_url: null, qr: https://pathshalabondhu.top/smart-attendance/s/IKP0lBIQ27jK0zMQJELx}, school: {name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, address: রাণীগঞ্জ বাজার, ঘোড়াঘাট, দিনাজপুর, phone: [redacted], logo_url: https://pathshalabondhu.top/storage/school-logos/697cac5f1b886.webp}, design: {style: classic, orientation: vertical, primary_color: #2b503e, show: {logo: true, school_name:
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/teachers/16
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/teachers/16
I/flutter (17988): 📥 Data: {success: true, data: {teacher: {id: 16, name: Shakib, email: [redacted], phone: [redacted], avatar_url: https://pathshalabondhu.top/storage/avatars/n71kAQoEKdAldhhA4vT5VmKBtqPiY5zuPi14XxYk.jpg, school: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, department: vvgv, specialization: fgghhh, hire_date: null, bio: null, cv_url: null, background_form_url: null}, idCard: {student: {kind: teacher, id: 16, name: Shakib, department: vvgv, specialization: fgghhh, phone: [redacted], hire_date: null, photo_url: https://pathshalabondhu.top/storage/avatars/n71kAQoEKdAldhhA4vT5VmKBtqPiY5zuPi14XxYk.jpg, qr: https://pathshalabondhu.top/smart-attendance/s/BGvR5xvQD7m5wItaC2qM}, school: {name: হাফেজা ইউসুফ ক্যাডেট মাদ্রাসা, address: রাণীগঞ্জ বাজার, ঘোড়াঘাট, দিনাজপুর, phone: [redacted], logo_url: https://pathshalabondhu.top/storage/school-logos/697cac5f1b886.webp}, design:
[GoRouter] popping /admin
[GoRouter] restoring /admin
I/flutter (17988): [AdminDashboard] load start (force=true)
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/dashboard?refresh=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/dashboard?refresh=1
I/flutter (17988): 📥 Data: {success: true, data: {today: Sat, 26 Dec 2026, month: 2026-12, monthLabel: December 2026, stats: {total_users: 60, total_schools: 6, total_students: 28, total_teachers: 7, total_classes: 4, total_subjects: 6, upcoming_exams: 0, new_admissions: 14, total_income: 4800, total_expenses: 4000, student_attendance_rate: 96.4, teacher_attendance_rate: 58.3, financial_trend: [{month: Jul, income: 0, expense: 0}, {month: Aug, income: 0, expense: 0}, {month: Sep, income: 0, expense: 0}, {month: Oct, income: 500, expense: 0}, {month: Nov, income: 500, expense: 0}, {month: Dec, income: 4800, expense: 4000}], show_finance: true, admissions_trend: [{month: Jul, count: 0}, {month: Aug, count: 0}, {month: Sep, count: 0}, {month: Oct, count: 0}, {month: Nov, count: 0}, {month: Dec, count: 7}], is_global: false, today_student_attendance: {present: 1, late: 0, absent: 0, leave: 0, total: 1, enrolled: 28, percentage: 100}, today_teacher_attendance: {present: 0, late: 0, absent: 0, leave: 0, total: 0, enrolled: 7, per
I/flutter (17988): [AdminMoney] envelope path=/api/v1/admin/dashboard query=refresh=1 rootKeys=success,data dataType=\_Map<String, dynamic> dataKeys=today,month,monthLabel,stats,recentUsers,schools,feeSummary totals=- nestedTotals=- statsTotals=total_income=4800,total_expenses=4000 feeSummaryKeys=total_collected,total_due,tuition_collected,other_collected,admission_collected,year,available_years,year_totals,months,unpriced_students feeSummaryTotals=total_collected=9400,total_due=90000 rowKeys=id,name,role,joined
I/flutter (17988): [AdminDashboard] money refresh=true keys=today,month,monthLabel,stats,recentUsers,schools,feeSummary statsKeys=total_users,total_schools,total_students,total_teachers,total_classes,total_subjects,upcoming_exams,new_admissions,total_income,total_expenses,student_attendance_rate,teacher_attendance_rate,financial_trend,show_finance,admissions_trend,is_global,today_student_attendance,today_teacher_attendance,pending_leaves,unpaid_fees_count,unpaid_fees_amount,unpaid_fees_month,classes income=4800 expense=4000 feeSummaryKeys=total_collected,total_due,tuition_collected,other_collected,admission_collected,year,available_years,year_totals,months,unpriced_students feeTotalCollected=9400 feeTotalDue=90000 feeMonthly=null feeAdmission=null feeOther=null monthKeys=month,year,name,days,start,end,is_future,is_current,expected,tuition_collected,other_collected,admission_collected,collected,due,collection_rate,receivable,monthly_fee_collected,admission_fees,other_fees,total_collected monthCollected=4800 monthDue=10700
I/flutter (17988): [AdminDashboard] GET /admin/dashboard {refresh: 1} (attempt 1) -> 200 network=1193ms parse=2ms
I/flutter (17988): [AdminDashboard] dashboard ready in 1195ms
I/flutter (17988): [AdminDashboard] parsed student={attended=1/28 present=1 late=0 enrolled=28 total=1 notTaken=false} teacher={attended=0/7 present=0 late=0 enrolled=7 total=0 notTaken=true} leaves=0 dues=25/10700 totalCollected=9400 totalDue=90000 monthFees=4800/10700 monthIncome=4800 monthExpense=4000 classes=4
I/flutter (17988): [AdminDashboard] fallbacks started: studentAttendance=false, teacherAttendance=false, leaves=false, dues=false, classes=false
I/flutter (17988): [AdminDashboard] studentAttendance ready in 1196ms (count=null, ok=null)
I/flutter (17988): [AdminDashboard] teacherAttendance ready in 1197ms (count=null, ok=null)
I/flutter (17988): [AdminDashboard] leaves ready in 1197ms (count=null)
I/flutter (17988): [AdminDashboard] dues ready in 1197ms (count=null, amount=null)
I/flutter (17988): [AdminDashboard] load finished in 1198ms
W/OnBackInvokedCallback(17988): OnBackInvokedCallback is not enabled for the application.
W/OnBackInvokedCallback(17988): Set 'android:enableOnBackInvokedCallback="true"' in the application manifest.
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/subjects?page=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/subjects?page=1
I/flutter (17988): 📥 Data: {success: true, data: {subjects: {current_page: 1, data: [{id: 10, name: Social Science, code: SOC, max_marks: 100, classes_count: 3, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 9, name: Religion & Moral Education, code: REL, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 8, name: Information & Communication Technology, code: ICT, max_marks: 50, classes_count: 4, grade_system: {name: 50-Mark System, max_marks: 50, grades_count: 7}}, {id: 7, name: Mathematics, code: MATH, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 6, name: English, code: ENG, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}, {id: 5, name: Bangla, code: BAN, max_marks: 100, classes_count: 4, grade_system: {name: 100-Mark System, max_marks: 100, grades_count: 7}}], first_page_url: https://pathshalabondhu.top/api/
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/grade-systems?page=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/grade-systems?page=1
I/flutter (17988): 📥 Data: {success: true, data: {gradeSystems: {current_page: 1, data: [{id: 5, name: 100-Mark System, max_marks: 100, min_passing_marks: 33, grades_count: 7, subjects_count: 5, is_active: true, is_custom: false}, {id: 6, name: 50-Mark System, max_marks: 50, min_passing_marks: 17, grades_count: 7, subjects_count: 1, is_active: true, is_custom: false}], first_page_url: https://pathshalabondhu.top/api/v1/admin/grade-systems?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/grade-systems?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/grade-systems?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/grade-systems, per_page: 15, prev_page_url: null, to: 2, total: 2}}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/classes?page=1
I/flutter (17988): 📥 Data: {success: true, data: {classes: {current_page: 1, data: [{id: 15, name: Class Ten, numeric_value: 10, students_count: 0, sections: []}, {id: 14, name: Class Three, numeric_value: 3, students_count: 0, sections: []}, {id: 10, name: Class Four, numeric_value: 4, students_count: 19, sections: []}, {id: 9, name: Class Five, numeric_value: 5, students_count: 9, sections: []}], first_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, from: 1, last_page: 1, last_page_url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, links: [{url: null, label: &laquo; Previous, page: null, active: false}, {url: https://pathshalabondhu.top/api/v1/admin/classes?page=1, label: 1, page: 1, active: true}, {url: null, label: Next &raquo;, page: null, active: false}], next_page_url: null, path: https://pathshalabondhu.top/api/v1/admin/classes, per_page: 15, prev_page_url: null, to: 4, total: 4}, filters: {search: }}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/grade-systems/create
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/grade-systems/create
I/flutter (17988): 📥 Data: {success: true, data: {gradeSystem: null}}
I/flutter (17988): ➡️ [REQUEST] GET https://pathshalabondhu.top/api/v1/admin/grade-systems/create
I/flutter (17988): 📦 Headers: {Accept: application/json, Content-Type: application/json, Authorization: [redacted], Accept-Language: en}
I/flutter (17988): ✅ [RESPONSE] 200 https://pathshalabondhu.top/api/v1/admin/grade-systems/create
I/flutter (17988): 📥 Data: {success: true, data: {gradeSystem: null}}

there is grade system but ui showiing no grade system.

In add routiine subject list not loading.
also add subject row divider with border for bettter ux.
