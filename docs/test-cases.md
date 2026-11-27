# Test cases

Test cases automated against an HL7 FHIR R4 server ([HAPI FHIR](https://hapi.fhir.org/)), running in Docker.

**Priority:** Critical · High · Medium
**Tags:** `@smoke` (quick check of the main paths), `@regression`, `@negative`

All patients are synthetic: their identifiers are random UUIDs under the system `urn:healthcare-api-automation:patient-id`, and every resource a test creates is deleted when the scenario ends, newest first, because the server does not delete a patient while an appointment or an observation still points to them.

## Patients · Register and read

| ID        | Title                                                                                                 | Priority | Tags          | Feature                   |
| --------- | ----------------------------------------------------------------------------------------------------- | -------- | ------------- | ------------------------- |
| TC-PAT-01 | A new patient is registered with an id, version 1, the right identifier and a `Location` header       | Critical | `@smoke`      | `patient/patient.feature` |
| TC-PAT-02 | A registered patient can be read by id                                                                | Critical | `@smoke`      | `patient/patient.feature` |
| TC-PAT-03 | A patient keeps the gender and birth date they were registered with (4 data sets from `patients.csv`) | High     | `@regression` | `patient/patient.feature` |
| TC-PAT-04 | Reading a patient that does not exist answers 404 with an `OperationOutcome`                          | High     | `@negative`   | `patient/patient.feature` |

## Patients · Search

| ID        | Title                                                                                  | Priority | Tags          | Feature                          |
| --------- | -------------------------------------------------------------------------------------- | -------- | ------------- | -------------------------------- |
| TC-PAT-05 | A patient is found by their identifier                                                 | Critical | `@smoke`      | `patient/patient-search.feature` |
| TC-PAT-06 | Patients are found by family name, and narrowed down by birth date                     | High     | `@regression` | `patient/patient-search.feature` |
| TC-PAT-07 | A conditional create (`If-None-Exist`) does not duplicate a patient who already exists | Critical | `@regression` | `patient/patient-search.feature` |
| TC-PAT-08 | A search with no matches returns an empty `searchset`                                  | Medium   | `@negative`   | `patient/patient-search.feature` |

## Patients · Versions, history and deletion

| ID        | Title                                                         | Priority | Tags          | Feature                      |
| --------- | ------------------------------------------------------------- | -------- | ------------- | ---------------------------- |
| TC-PAT-09 | Updating a patient creates version 2                          | Critical | `@smoke`      | `patient/versioning.feature` |
| TC-PAT-10 | The first version can still be read after an update (`vread`) | High     | `@regression` | `patient/versioning.feature` |
| TC-PAT-11 | The history lists every version, newest first                 | High     | `@regression` | `patient/versioning.feature` |
| TC-PAT-12 | A deleted patient answers 410 Gone, and their history is kept | High     | `@regression` | `patient/versioning.feature` |

### Example: TC-PAT-07

| Step | Action                                                                         | Expected result                                                     |
| ---- | ------------------------------------------------------------------------------ | ------------------------------------------------------------------- |
| 1    | Register a patient with a unique identifier                                    | 201 Created                                                         |
| 2    | Send the same patient again with `If-None-Exist: identifier=<system>\|<value>` | 200 OK: the server returns the existing patient and creates nothing |
| 3    | Search patients by that identifier                                             | Exactly one patient, with the id from step 1                        |

## Practitioners and appointments

| ID        | Title                                                                               | Priority | Tags          | Feature                            |
| --------- | ----------------------------------------------------------------------------------- | -------- | ------------- | ---------------------------------- |
| TC-PRA-01 | A practitioner is registered with their title (`Dr.`) and identifier                | High     | `@smoke`      | `appointment/practitioner.feature` |
| TC-PRA-02 | A practitioner is found by family name                                              | Medium   | `@regression` | `appointment/practitioner.feature` |
| TC-APT-01 | A patient books an appointment with a practitioner; both are participants           | Critical | `@smoke`      | `appointment/appointment.feature`  |
| TC-APT-02 | Appointments are found by patient, and by practitioner and date                     | High     | `@regression` | `appointment/appointment.feature`  |
| TC-APT-03 | A cancelled appointment gets a new version and is found by its status               | High     | `@regression` | `appointment/appointment.feature`  |
| TC-APT-04 | An appointment for a patient who does not exist is rejected (referential integrity) | High     | `@negative`   | `appointment/appointment.feature`  |
| TC-APT-05 | A patient with an appointment cannot be deleted while the appointment exists (409)  | Critical | `@negative`   | `appointment/appointment.feature`  |

### Example: TC-APT-05

| Step | Action                                                                  | Expected result                                                                      |
| ---- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| 1    | Register a patient and a practitioner, and book an appointment for them | 201 Created for each one                                                             |
| 2    | Delete the patient                                                      | 409 Conflict with an `OperationOutcome`: the appointment still points to the patient |
| 3    | Read the patient                                                        | 200 OK: the record was not deleted                                                   |

## Vital signs

Each vital sign is an `Observation` with the category `vital-signs`, a LOINC code and a UCUM unit.

| ID        | Title                                                                                                                                                                                                      | Priority | Tags          | Feature                           |
| --------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------------- | --------------------------------- |
| TC-VIT-01 | A vital sign is recorded and linked to the patient, with its LOINC code, value and unit (6 data sets from `vital-signs.csv`: heart rate, respiratory rate, temperature, oxygen saturation, weight, height) | Critical | `@regression` | `observation/vital-signs.feature` |
| TC-VIT-02 | A blood pressure is recorded with its systolic (8480-6) and diastolic (8462-4) components                                                                                                                  | Critical | `@smoke`      | `observation/vital-signs.feature` |
| TC-VIT-03 | A patient's vital signs are found by category and by LOINC code                                                                                                                                            | High     | `@regression` | `observation/vital-signs.feature` |
| TC-VIT-04 | A search by value (`value-quantity=gt100`) finds only the high heart rate                                                                                                                                  | High     | `@regression` | `observation/vital-signs.feature` |
| TC-VIT-05 | A search with `_include` returns the patient together with their vital signs                                                                                                                               | Medium   | `@regression` | `observation/vital-signs.feature` |
| TC-VIT-06 | A vital sign for a patient who does not exist is rejected (referential integrity)                                                                                                                          | High     | `@negative`   | `observation/vital-signs.feature` |

## Transactions and paging

| ID        | Title                                                                                                                                                     | Priority | Tags          | Feature                      |
| --------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- | -------- | ------------- | ---------------------------- |
| TC-BUN-01 | A transaction `Bundle` registers a patient and two vital signs in one request; the observations point to the new patient, not to the temporary `urn:uuid` | Critical | `@smoke`      | `bundle/transaction.feature` |
| TC-BUN-02 | A transaction with one invalid entry saves nothing (atomicity): the patient in the same bundle is not created                                             | Critical | `@regression` | `bundle/transaction.feature` |
| TC-BUN-03 | Search results come in pages (`_count=2`), and the `next` link returns the rest                                                                           | Medium   | `@regression` | `bundle/transaction.feature` |

### Example: TC-BUN-02

| Step | Action                                                                                                                   | Expected result                                   |
| ---- | ------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------- |
| 1    | Send a transaction with a new patient, a heart rate for that patient, and a temperature for a patient who does not exist | 4xx with an `OperationOutcome`                    |
| 2    | Search patients by the identifier of the new patient                                                                     | No results: the whole transaction was rolled back |

## Validation and errors

| ID        | Title                                                                                | Priority | Tags                        | Feature                     |
| --------- | ------------------------------------------------------------------------------------ | -------- | --------------------------- | --------------------------- |
| TC-VAL-01 | A patient with an invalid gender code is rejected with 400 and an `OperationOutcome` | High     | `@negative`                 | `validation/errors.feature` |
| TC-VAL-02 | A resource of the wrong type sent to `/Patient` is rejected with 400                 | High     | `@negative`                 | `validation/errors.feature` |
| TC-VAL-03 | A body that is not valid JSON is rejected with 400                                   | Medium   | `@negative`                 | `validation/errors.feature` |
| TC-VAL-04 | An unknown resource type answers 404                                                 | Medium   | `@negative`                 | `validation/errors.feature` |
| TC-VAL-05 | `$validate` accepts a valid patient without errors                                   | Medium   | `@negative`                 | `validation/errors.feature` |
| TC-VAL-06 | `$validate` reports an error for an observation without its required `status`        | High     | `@negative`                 | `validation/errors.feature` |
| TC-VAL-07 | A body sent as plain text instead of FHIR JSON is rejected with 415 (finds BUG-001)  | Medium   | `@negative` `@known-defect` | `validation/errors.feature` |

## End-to-end flow

| ID         | Title                                                                                                                                                                                | Priority | Tags     | Feature                       |
| ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | -------- | -------- | ----------------------------- |
| TC-FLOW-01 | A patient visit: register the patient and the practitioner, book the appointment, record vital signs, mark the appointment as fulfilled, and read the full record with `$everything` | Critical | `@smoke` | `flows/patient-visit.feature` |

## Totals

| Area                                        | Scenarios                                             |
| ------------------------------------------- | ----------------------------------------------------- |
| Patients (register, read, search, versions) | 15                                                    |
| Practitioners and appointments              | 7                                                     |
| Vital signs                                 | 11                                                    |
| Transactions and paging                     | 3                                                     |
| Validation and errors                       | 7                                                     |
| End-to-end flow                             | 1                                                     |
| **Total**                                   | **44** (43 in the normal run, plus 1 `@known-defect`) |
