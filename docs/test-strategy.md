# Test strategy

The approach used to test an HL7 FHIR R4 server ([HAPI FHIR](https://hapi.fhir.org/)) through its REST API.

## 1. Goals

- Check that the clinical data a healthcare system depends on is stored, linked and returned correctly: patients, practitioners, appointments and vital signs.
- Check the rules of the FHIR standard: versioning, search, conditional create, referential integrity, atomic transactions, paging and validation.
- Check that errors are clear and follow the standard: the right status code and an `OperationOutcome`.

## 2. Test levels and tools

| Level           | What it covers                                                                | Tool                                   |
| --------------- | ----------------------------------------------------------------------------- | -------------------------------------- |
| API functional  | Each resource and operation on its own                                        | Karate feature files                   |
| API integration | Resources that reference each other: appointments, observations, transactions | Karate, with reusable `call` helpers   |
| End-to-end      | A patient visit from registration to the full record (`$everything`)          | Karate                                 |
| Contract        | Shape of resources and errors                                                 | Karate fuzzy matching and JSON schemas |

## 3. What is in and out of scope

**In scope:** Patient, Practitioner, Appointment and Observation (vital signs); search, versions and history; conditional create; transactions and paging; `$validate` and `$everything`; error handling.

**Out of scope:** security and authentication (the test server has none), performance, terminology services (whether a LOINC code exists), clinical rules (whether a value is medically normal), and FHIR versions other than R4.

## 4. Test design techniques

- **Risk-based priority:** patient records, vital signs linked to the right patient and atomic transactions are Critical; appointments, search, versions and validation are High; paging and error details are Medium.
- **Data-driven tests:** patients and vital signs come from CSV files, one scenario per row.
- **State transitions:** an appointment goes from `booked` to `cancelled` or `fulfilled`; a patient goes from version 1 to 2 and then to deleted (410).
- **Negative tests:** invalid codes, wrong resource types, invalid JSON, wrong content type, unknown ids and references to resources that do not exist.

## 5. Test data

- Every resource is synthetic and created by the test that uses it, with unique identifiers (UUIDs) and random names.
- Resources are deleted when the scenario ends, newest first, because the server does not delete a resource while another one points to it.
- No real health data is used at any point.

## 6. Environments

| Environment        | URL                            | Used for                                                                               |
| ------------------ | ------------------------------ | -------------------------------------------------------------------------------------- |
| `docker` (default) | `http://localhost:8080/fhir`   | Local runs (`docker compose up -d`) and CI (service container)                         |
| `public`           | `https://hapi.fhir.org/baseR4` | Quick runs without Docker. Shared with other users, so its data can change at any time |

## 7. Entry and exit criteria

**Entry:** the FHIR server answers `GET /metadata`.

**Exit:** every scenario of the normal run passes, and every defect found is documented in [`defects.md`](defects.md), with a `@known-defect` scenario that reproduces it.

## 8. Reporting

- The Karate HTML report of every run, as a CI artifact.
- The report of the latest run on `main`, published on GitHub Pages with a summary page.
