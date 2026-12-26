# Pathshala Bondhu Coaching Setup Quick Test Checklist

Audit date: 26 December 2026  
Scope: coaching-center setup on the admin app — fee types, batch monthly fee, academic sessions, teachers, grade systems/subjects, and model-test routines. Documented in `API.md`.

**Audit result:** The six coaching setup features are implemented in the admin app. Create and edit follow current permission, loading, error, and empty-state patterns. Delete actions are not added.

**Code checks run:**
- `flutter test` for coaching setup, routines, and fees admin tests — 35 tests passed.
- `flutter analyze` on the coaching setup files — no errors; existing dropdown `value` deprecation infos on the routines screen only.

**Test prerequisites:** one school-admin account, one accountant account, one staff account with fee view only, one staff account with session/class/teacher/exam view only, a tenant with **Fee collection** and **Exams & grading** enabled, at least one class/batch, and a phone or emulator with camera/gallery access for an optional teacher photo.

Use **Class / Batch** labels on admin screens. Repeat the main path once in English and once in Bangla.

Recommended order for a new coaching center: academic session → grade system → subject → class/batch → assign subjects → monthly fee → fee types → teacher → exam/model test → model-test routine → admission.

---

## 1. Drawer and setup access

- [ ] **Academic sessions**: drawer Academics shows **Academic sessions**. Opening it lists sessions from `GET /v1/admin/academic-sessions`.
- [ ] **Subjects**: drawer Academics shows **Subjects**. Opening it lists subjects and, when exams permission exists, a **Grade systems** chip.
- [ ] **Fee types and class fees**: Fees drawer still opens Fee types and Class monthly fees.
- [ ] **Teachers**: People drawer opens the teacher list.
- [ ] **Exam routine**: Academics / routines opens the exam routine tab.
- [ ] **View-only staff**: a staff user who can view a module still sees the list. Add/edit buttons stay hidden.
- [ ] **Missing permission**: a staff user without session view does not see Academic sessions. Opening a denied screen shows **Access denied**.
- [ ] **No delete**: sessions, subjects, grade systems, teachers, fee types, class fees, and exam routines have no delete action.

## 2. Fee types

- [ ] **List**: Fee types loads active and inactive types. Inactive types stay visible with an inactive badge.
- [ ] **Add**: with fee add permission, the add button opens **New fee type**. Empty name is blocked. Save stays disabled while the request is in flight.
- [ ] **Duplicate name**: saving a name that already exists shows the `422` message under the name field. The form stays filled.
- [ ] **Edit**: with fee edit permission, tapping a type opens edit, including an inactive type. Saving reloads the list.
- [ ] **View-only**: fee view without add/edit hides the add button. Tapping a type does not open edit.
- [ ] **Load error**: a failed first load shows retry. A `403` shows **Access denied**.

## 3. Batch monthly fee

- [ ] **New batch**: creating a class/batch still offers **Set monthly fee**. Empty, negative, or non-numeric amounts are rejected with **Enter a valid monthly fee.**
- [ ] **Existing batch with a fee**: Classes → open the batch → **Set monthly fee** opens **Edit class monthly fee** with the current amount.
- [ ] **Confirm change**: changing the amount asks **Change this batch fee?** Confirm saves. Cancel leaves the old amount.
- [ ] **Unchanged amount**: saving the same amount does not ask for confirmation.
- [ ] **No fee yet**: a batch with no monthly fee opens the create amount sheet, not the edit form.
- [ ] **Inactive fee**: a batch whose fee is inactive still opens edit for that amount.
- [ ] **Failed save**: a failed edit keeps the typed amount on the form. Returning to the list still shows the old amount.
- [ ] **Accountant**: accountant can add/edit class fees.
- [ ] **View-only staff**: staff with fee view only does not get **Set monthly fee**.
- [ ] **Class fee list**: Class monthly fees add button and row edit work with add/edit permission.

## 4. Academic sessions and admission

- [ ] **Empty list**: with no sessions, Academic sessions shows **Add a session before admitting a student.**
- [ ] **Create**: add button opens **New academic session**. Title is required. Save creates the session and reloads the list.
- [ ] **Current session**: turning on **Current session** marks that row as current after reload.
- [ ] **Duplicate title**: a duplicate title shows the `422` message under the title. The form stays filled.
- [ ] **Admission with no session**: Admit student shows **Add an academic session before admitting a student.** Save is blocked for a new student.
- [ ] **Admission after create**: after a current session exists, admission session dropdown loads and can default to the current session.
- [ ] **View-only**: session view without add hides the add button.
- [ ] **Load states**: first load uses shimmer. Pull to refresh keeps the current list. Failed first load shows retry. Failed refresh keeps the old list and shows a retry banner. `403` shows **Access denied**.

## 5. Add a teacher

- [ ] **Empty list**: Teachers shows **No teachers found.** and still shows add when create is allowed.
- [ ] **Required fields**: name, email, and password of at least 6 characters are required. Short password stays on the form.
- [ ] **Photo**: **Choose photo** is on the main form. Cancelling the picker leaves the form as it was. A selected photo shows **Photo selected**.
- [ ] **Optional details**: **More details** accepts department, specialization, hire date, and bio.
- [ ] **Credentials**: after save, login credentials appear once with copy and share. Dismissing the sheet still leaves the new teacher on the list.
- [ ] **Missing credentials**: if the response omits credentials, the sheet still shows the email and server message.
- [ ] **Duplicate email**: `422` appears under email. The form stays filled.
- [ ] **No create permission**: add button is hidden. Teacher edit/delete stay absent.
- [ ] **Create options 403**: opening add without permission, or a `403` from `GET /v1/admin/teachers/create`, shows **Access denied**.

## 6. Grade systems and subjects

- [ ] **No grade system**: Subjects empty state says to add a grade system before creating a subject. Add subject opens that empty state and, with exam add permission, **New grade system**.
- [ ] **Create grade system**: name, maximum marks, and pass marks are required. Pass marks above maximum marks are blocked before save. Maximum marks outside 1–1000 are blocked.
- [ ] **After grade system**: creating a grade system from the subject empty state returns to subject create.
- [ ] **Create subject**: name and grade system are required. Code, maximum marks, and batches are optional. Save reloads the subject list.
- [ ] **No batches yet**: subject create still saves when no class/batch exists.
- [ ] **Duplicate / rejected grade system**: `422` for name or `grade_system_id` stays on the form.
- [ ] **Exams plan missing**: if subject or grade-system create returns `403`, the server message is shown.
- [ ] **Assign after create**: Classes → open a batch → assign the new subject. If the new batch has no subjects to assign, the batch stays and the app says to add a subject first.
- [ ] **Permissions**: classes view without subject add hides subject add. Exam view without grade-system add hides grade-system add. A classes user who cannot open exams still sees the subject list.
- [ ] **Individual grades hidden**: A+, A, and other single grade rows are not set up on mobile.

## 7. Model-test routine

- [ ] **Exam tab**: Routines → exam/model-test tab lists periods by class/batch.
- [ ] **Empty list**: **No routine periods found.** Add is shown only with create permission.
- [ ] **Create**: add opens **New model-test routine**. Choose exam, class/batch, and one or more subject rows. Each row needs subject, date, start, and end. Room is optional.
- [ ] **Add subject row**: **Add subject** adds another row on create.
- [ ] **Time checks**: end time must be after start time. Two rows on the same date cannot overlap.
- [ ] **No exams**: if no exam exists, the form says to add an exam first.
- [ ] **No batch subjects**: if the selected batch has no subjects, the form says to assign subjects first.
- [ ] **Edit**: with edit permission, tapping a row opens **Edit model-test routine** for that one row. Save reloads the list.
- [ ] **422**: invalid times or fields show under the matching field. The form stays filled.
- [ ] **Failed save**: a failed create or edit keeps the form filled. Closing it reloads the list.
- [ ] **View-only**: exam view without add/edit hides the add button. Rows do not open edit.
- [ ] **Load states**: empty, retry, and `403` behave like the other admin lists.

## 8. Shared loading, error, and language

- [ ] **First load**: new lists and forms show shimmer, then data, empty, retry, or **Access denied**.
- [ ] **Save lock**: save stays disabled during the request. A second tap does nothing.
- [ ] **Keep the form**: a failed save leaves entered values in place.
- [ ] **Success**: a successful save shows a message and reloads the matching list.
- [ ] **English labels**: new buttons and empty states use Class / Batch wording where the screen talks about a class.
- [ ] **Bangla labels**: switch to Bangla and confirm session, subject, grade system, teacher, fee, and model-test routine strings are translated and not cut off.

## 9. Quick failure checks

- [ ] Turn off internet, open Academic sessions, Subjects, Teachers add, and exam routine add. Each shows a retryable error or snack, and typed form values remain.
- [ ] Staff with view-only rights can open each new list and cannot save a create/edit.
- [ ] After creating a session, subject, teacher, fee, and model-test routine, reopen each list and confirm the new row is there.
- [ ] Confirm no delete control appears on these new screens.

---

## Pass rule

A new coaching center can create a session, grade system, subject, batch fee, fee type, teacher, and model-test routine from the phone, then admit a student. View-only staff can see lists and cannot save. Empty, `403`, `422`, and retry states stay readable. Any delete action on these screens is a fail.
