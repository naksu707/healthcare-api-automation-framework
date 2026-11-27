# Test cases

Test cases automated against an HL7 FHIR R4 server ([HAPI FHIR](https://hapi.fhir.org/)), running in Docker.

**Priority:** Critical · High · Medium
**Tags:** `@smoke` (quick check of the main paths), `@regression`, `@negative`

All patients are synthetic: their identifiers are random UUIDs under the system `urn:healthcare-api-automation:patient-id`, and every resource a test creates is deleted when the scenario ends.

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

## Validation and errors

| ID        | Title                                                                                | Priority | Tags        | Feature                     |
| --------- | ------------------------------------------------------------------------------------ | -------- | ----------- | --------------------------- |
| TC-VAL-01 | A patient with an invalid gender code is rejected with 400 and an `OperationOutcome` | High     | `@negative` | `validation/errors.feature` |
| TC-VAL-02 | A resource of the wrong type sent to `/Patient` is rejected with 400                 | High     | `@negative` | `validation/errors.feature` |
| TC-VAL-03 | A body that is not valid JSON is rejected with 400                                   | Medium   | `@negative` | `validation/errors.feature` |
| TC-VAL-04 | An unknown resource type answers 404                                                 | Medium   | `@negative` | `validation/errors.feature` |
