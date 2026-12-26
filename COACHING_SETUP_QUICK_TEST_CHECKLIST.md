# Coaching setup bug retest

Retest only the bugs found on 26–27 December 2026. Use a school-admin account in English, then switch to Bangla for the language check.

## Language

- [ ] Switch the admin app to English. Drawer groups are English. Nested groups keep their own names, such as **Academics** then **Academic setup**.
- [ ] Switch back to Bangla. **Academics** shows **একাডেমিক**. The nested row shows **একাডেমিক সেটআপ**, even if `/admin/me` repeats **একাডেমিক**.

## Fee types

- [ ] Tap an existing fee type. The edit form shows the same name as the list.
- [ ] Add a fee type. It appears on the list without pull-to-refresh.

## Class / batch monthly fee

- [ ] Create a class/batch in **one** sheet with name, subjects, and monthly fee.
- [ ] Open that class. Details show the saved amount. The fee button is **Edit class monthly fee**.
- [ ] Open edit from class details. The amount is filled. The class is shown as that class, with no class picker.

## Teachers

- [ ] Add teacher marks name, email, and password with `*`. Password has a show/hide toggle.
- [ ] Save with valid fields. The form does not show a required-fields snackbar.
- [ ] Credentials show Email and Password once, with the API title. Labels are not repeated as `Items` / `Value`.
- [ ] Tap a teacher row. Name, email, phone, and other returned details are visible.
- [ ] With edit permission, edit the teacher and save. Phone stays display-only.

## Subjects and grade systems

- [ ] Subjects uses one app-bar filter action. The sheet offers **Subjects** and **Grade systems**.
- [ ] Existing grade systems appear. The screen does not say to add a grade system when systems already exist.

## Exam / model-test routine

- [ ] Exam routine has a session filter. Changing session reloads the list.
- [ ] Add model-test routine. Subject names load for the selected batch.

## Pass rule

Each checked bug is gone. A remaining blank edit name, stale list, empty teacher detail, hidden grade systems, or empty routine subject list is a fail.
