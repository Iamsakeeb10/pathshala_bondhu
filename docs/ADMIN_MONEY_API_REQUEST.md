# Admin money APIs needed for home and fees

The mobile admin home and fees screens must match the website dashboard. Current APIs cannot do that in one request, and the app will not fan out extra calls to reconstruct the totals.

Please add or document the endpoints below. Field names can follow the existing v1 style (`snake_case` or the names already used on `/v1/admin/dashboard`). Totals must be computed on the server for the same school, filters, and collection rules as the website.

Live check from the school used on 24 Dec 2026, matching the website fee summary table:

| Figure | Website | Current mobile source |
|---|---|---|
| December monthly fee collected | ৳1,700 | `GET /v1/admin/monthly-fees?month=December&year=2026&status=paid` = ৳1,700 |
| December admission fees | ৳2,200 | no collected-admission list on the fees screens |
| December other fees | ৳400 | `/v1/admin/finances` returned 1 other-fee receipt, ৳400 |
| December total collected | ৳1,700 + ৳2,200 + ৳400 = ৳4,300 | home **Collected this month** = ৳4,300 |
| 2026 total collected | ৳6,300 + ৳2,200 + ৳400 = ৳8,900 | paid monthly fees were 14 records / ৳6,300 |
| December due | ৳11,200 | unpaid December `totalDue` = 11200 |
| Income this month | `stats.total_income` = 4300 | `/finances` still only ৳400 |
| Expenses this month | `stats.total_expenses` = 4000 | `/v1/admin/expenses` for December matches ৳4,000 |
| Net balance | 4300 − 4000 = 300 | combined figure for December 2026 |
| All-time dues | website total due ৳90,500 | unpaid API is one month only |

December **Monthly fee collected ৳1,700** is the billing-month paid monthly-fee total. Home **Collected this month ৳4,300** is the website **Total collected** for December, which also includes admission fees and other fees.

## 1. Document `GET /v1/admin/dashboard` money fields

`API.md` currently says the dashboard returns counts, trend, and fee summary, but it does not list the money fields. Please publish the exact JSON the website uses, including:

- `stats.total_income`, `stats.total_expenses` (this calendar month, same as the website)
- `stats.financial_trend[]` with `month`, `income`, `expense`
- `feeSummary.total_collected`, `tuition_collected`, `admission_collected`, `other_collected`, `total_due`
- `feeSummary.months[]` with the same columns as the website table:
  - `month`, `year`, `is_current`
  - `receivable`
  - `monthly_fee_collected` / `tuition_collected`
  - `admission_fees` / `admission_collected`
  - `other_fees` / `other_collected`
  - `total_collected`
  - `due`
  - `collection_rate`
- unpaid count and unpaid amount for the current month

Please also state the rule for each number:

- monthly fee collected: billing month, as on the website table
- admission fees and other fees: the month the website puts them in
- total collected: monthly + admission + other
- due: current month only, or every unpaid month
- income: same total as website income for that month

The app already reads these keys when they are present. A documented payload is enough; a new dashboard URL is not required.

December 2026 on that payload must be:

- monthly fee collected `1700`
- admission fees `2200`
- other fees `400`
- total collected `4300`
- due `11200`

## 2. All-time unpaid dues in one request

`GET /v1/admin/monthly-fees/unpaid` is the website Unpaid screen for **one month**. If `month` is omitted, the server uses the current month. That is correct for “due this month”.

The home card **Total due (all time)** needs every unpaid month in one response.

Preferred:

```http
GET /v1/admin/monthly-fees/unpaid?scope=all&class_id=&page=
```

`scope=all` means every unpaid month from each student’s join month through the current month. Do not require the app to call the endpoint once per month.

Response, same shape as today, plus:

- `scope`: `all`
- `totalDue`: all-time unpaid amount, same rule as dashboard `feeSummary.total_due`
- `totalCount`: all-time unpaid rows
- each student row includes `month`, `payment_year` / `year`, `amount`, `discount`, `status` (`pending` or `unbilled`), `monthly_fee_id`
- pagination over the combined list
- `filters` echoes `scope`, `class_id`, and the month/year actually used

Optional but useful: `month=all` and `year=all` as aliases for the same scope.

Until this exists, the app will keep dues on one month so the list stays fast and the selected filter matches the rows.

## 3. Collected list for home “Collected this month”

Home **Collected this month** is the website December **Total collected**, ৳4,300.

The monthly-fees screen correctly shows December paid monthly fees, ৳1,700. Admission fees ৳2,200 and other fees ৳400 are part of the same card total, so the opened list must include those rows as well.

Please provide one collected list for a month, matching the website fee summary row.

Preferred:

```http
GET /v1/admin/fees/collected?month=December&year=2026&page=
```

Query, all optional:

| Field | Notes |
|---|---|
| `month` | English month name or 1–12. Omit for every month |
| `year` | omit for every year |
| `class_id` | optional |
| `source` | optional: `monthly`, `admission`, `other`, or omit for all |
| `page` | pagination |

Response:

- `items[]` with `id`, `source` (`monthly` / `admission` / `other`), `student_id`, `student`, `class`, `date`, `amount`, `month`, `year`, receipt id
- `monthlyFeeCollected`, `admissionFees`, `otherFees`, `totalCollected` for the **filtered** set, not only the current page
- `totalCount`
- `filters` with the month and year actually used

Rules for the live school:

- `month=December&year=2026` must total **4300**, with monthly **1700**, admission **2200**, other **400**
- `year=2026` with every month must total **8900**, with monthly **6300**, admission **2200**, other **400**
- monthly rows use the same billing-month rule as the website **Monthly fee collected** column
- do not include unpaid or cancelled fees

If `/v1/admin/finances` is meant to be this list, please make that endpoint return monthly, admission, and other collections, accept `month` and `year`, and return the four totals above. The app can keep calling `/finances` if the payload is complete.

Home **Total collected (all time)** is the same list with no month filter, website 2026 total **৳8,900**.

## 4. Income ledger that matches dashboard income

`GET /v1/admin/finances` is documented as “Income records (fees collected)”, but live data returned only other-fee receipts. Dashboard income for December is ৳4,300, the same as website total collected.

If website income uses the same monthly + admission + other rule as section 3, the collected endpoint can serve both. If income uses a different cash-date rule, please provide a separate income list whose December 2026 total is **4300**.

Adding paid monthly fees and `/finances` on the phone produced ৳6,700, while dashboard income for the same months is ৳5,300. That total is not safe for an institute.

## 5. Monthly fee list and reports totals

`GET /v1/admin/monthly-fees` filters by billing `month` and `year`. Please return `totalPaid` and `totalAmount` for the current filters, covering every page, so the monthly list total matches the website **Monthly fee collected** column.

December 2026 paid monthly fees must stay **1700**. That number is correct for the monthly-fee screen. It is not the home **Collected this month** total.

`GET /v1/admin/monthly-fees/class-report` and `student-report` should keep returning `total_amount`, `paid_amount`, and `due_amount` for the selected class or student and year, using the same join-month rule as unpaid dues.

## 6. Expenses filters already work

`GET /v1/admin/expenses?month=&year=` already filters on the server. December 2026 matched dashboard expenses ৳4,000. Please keep `totalAmount` or an equivalent filtered total on that list if the website shows one.

## What the app will do after these APIs exist

- Home all-time due opens dues with `scope=all` and shows the same `totalDue` as the dashboard
- Home due this month and unpaid attention open dues for the current month
- Home collected this month opens the collected list for the current month, with monthly, admission, and other rows, and total **4300** for December 2026
- Home total collected opens the same list for all periods, total **8900** for 2026
- Home income this month and net balance open Income & Expenses for the current month and year
- Monthly fees December paid stays **1700**
- Dues, collected fees, and income stay one request per screen, with server totals

Please reply with the final paths, query names, and one sample response for dashboard money fields, all-time unpaid, and the December collected list.
