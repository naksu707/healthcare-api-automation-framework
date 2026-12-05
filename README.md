<div align="center">

# Healthcare API Automation Framework

**API test automation for a healthcare records server (HL7 FHIR), with Karate, Java and Docker**

<p align="center">
<img src="https://img.shields.io/badge/Karate-F9B7D6?style=flat-square" alt="Karate" />
<img src="https://img.shields.io/badge/Java-21-D4B8F5?style=flat-square&labelColor=B8A4E3&logo=openjdk&logoColor=5B4688" alt="Java 21" />
<img src="https://img.shields.io/badge/Maven-ADBEF7?style=flat-square&logo=apachemaven&logoColor=5B4688" alt="Maven" />
<img src="https://img.shields.io/badge/JUnit5-A8DDF0?style=flat-square&logo=junit5&logoColor=5B4688" alt="JUnit5" />
<img src="https://img.shields.io/badge/HL7_FHIR-R4-FBE3A9?style=flat-square&labelColor=B8A4E3" alt="HL7 FHIR R4" />
<img src="https://img.shields.io/badge/Docker-F9C6B6?style=flat-square&logo=docker&logoColor=5B4688" alt="Docker" />
<img src="https://img.shields.io/badge/GitHub_Actions-F9B7D6?style=flat-square&logo=githubactions&logoColor=5B4688" alt="GitHub Actions" />
</p>

<p align="center">
<a href="https://github.com/naksu707/healthcare-api-automation-framework/actions/workflows/api-tests.yml"><img src="https://img.shields.io/github/actions/workflow/status/naksu707/healthcare-api-automation-framework/api-tests.yml?style=flat-square&label=API%20tests&labelColor=B8A4E3&logo=githubactions&logoColor=5B4688" alt="API tests" /></a>
</p>

**[📊 Latest test report](https://naksu707.github.io/healthcare-api-automation-framework/)** · **[🧪 Test cases](docs/test-cases.md)** · **[🧭 Test strategy](docs/test-strategy.md)** · **[🗓️ Test plan](docs/test-plan.md)** · **[🐞 Defects](docs/defects.md)**

</div>

---

## 📈 In numbers

|                           |                                                                                                                                                     |
| ------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| **44** scenarios          | Patients 15 · Appointments 7 · Vital signs 11 · Transactions 3 · Validation 7 · End-to-end 1 (43 in the normal run, plus 1 that documents a defect) |
| **4** FHIR resources      | Patient, Practitioner, Appointment and Observation, plus `Bundle` and `OperationOutcome`                                                            |
| **7** vital signs         | Heart rate, respiratory rate, temperature, oxygen saturation, weight, height and blood pressure, with LOINC codes                                   |
| **10** data sets from CSV | 4 patients and 6 vital signs                                                                                                                        |
| **5** parallel threads    | The whole suite runs in seconds against a fresh server                                                                                              |
| **0** shared data         | Every resource is synthetic, created by its test and deleted after it                                                                               |
| **1** defect found        | Documented with steps, the server's answer and the HTTP reference                                                                                   |

---

## 💡 About

A test automation framework for **[HAPI FHIR](https://hapi.fhir.org/)**, the most widely used open-source server for **HL7 FHIR R4**, the international standard hospitals, clinics and health apps use to exchange medical records through REST APIs.

It covers what a healthcare system does every day: **registering patients**, **booking appointments with practitioners**, **recording vital signs**, and **reading a patient's full record**, plus the rules of the standard: versioning, search, validation and transactions.

The FHIR server runs in a **Docker container** started by the CI pipeline, so every run starts from a clean, known state and does not depend on a shared public server. The same tests can also point to the public HAPI test server.

The project uses Karate the way it works best:

| Technique                               | What it is used for                                                                       |
| --------------------------------------- | ----------------------------------------------------------------------------------------- |
| **Gherkin feature files**               | Tests that read like the API contract: `Given`, `When`, `Then`                            |
| **Fuzzy matching and JSON schemas**     | Checking the shape of every FHIR resource (`#string`, `#regex`, `##array`, `#[] #object`) |
| **`Scenario Outline` and CSV data**     | Data-driven tests: one scenario, many patients, vital signs or invalid inputs             |
| **Reusable features with `call`**       | Shared setup and clean-up: create a patient, a practitioner or an appointment             |
| **Request chaining**                    | The output of one call feeds the next: register → book → record → read                    |
| **JSON templates**                      | FHIR resources built from templates with unique identifiers                               |
| **`karate-config.js` and `karate.env`** | The same tests against the Docker server or the public test server                        |
| **Tags and the parallel runner**        | `@smoke`, `@regression`, `@negative`, run in parallel threads                             |

**Design goals**

- **Independent tests:** each scenario creates its own patients and resources with unique identifiers, and deletes them at the end.
- **The standard as the contract:** responses are checked against FHIR rules, not only status codes: `resourceType`, `meta.versionId`, `Location` headers and `OperationOutcome` errors.
- **Positive and negative cases:** invalid resources, unknown ids, deleted records and wrong content types.
- **Synthetic data only:** every patient is fictional and generated by the tests. No real health data is used.

---

## 🧪 Test scope

| Area                  | What is tested                                                                                                                  | Status  |
| --------------------- | ------------------------------------------------------------------------------------------------------------------------------- | ------- |
| Patients              | Register, read, update and delete; search by name, birth date and identifier; conditional create without duplicates             | ✅ Done |
| Versioning            | Each update creates a new version; reading an old version (`vread`) and the history (`_history`)                                | ✅ Done |
| Appointments          | Practitioners, booking an appointment for a patient, changing its status, searching by patient and date                         | ✅ Done |
| Vital signs           | Observations with LOINC codes (heart rate, blood pressure, temperature), search by patient and code                             | ✅ Done |
| Transactions          | A `Bundle` that registers a patient and their vital signs in one atomic request; paging with `_count`                           | ✅ Done |
| Validation and errors | `$validate`, invalid resources, unknown ids (404), deleted records (410), wrong content type (415), all with `OperationOutcome` | ✅ Done |
| End-to-end flow       | A patient is registered, books an appointment, has vital signs recorded, and their full record is read with `$everything`       | ✅ Done |

### Risk-based priorities

| Priority     | Features                                                               |
| ------------ | ---------------------------------------------------------------------- |
| **Critical** | Patient records, vital signs linked to the right patient, transactions |
| **High**     | Appointments, search, versioning, validation                           |
| **Medium**   | Paging, history, error message details                                 |

Detailed test cases are in [`docs/test-cases.md`](docs/test-cases.md).

### 🐞 Defects found

| ID                                                                                               | Severity | Defect                                                                             |
| ------------------------------------------------------------------------------------------------ | -------- | ---------------------------------------------------------------------------------- |
| [BUG-001](docs/defects.md#bug-001--a-body-sent-as-textplain-is-answered-with-400-instead-of-415) | Low      | A body sent as `text/plain` is parsed as JSON and answered with 400 instead of 415 |

---

## 🛠️ Tech stack

| Purpose        | Tool                                                                   |
| -------------- | ---------------------------------------------------------------------- |
| Language       | Java 21 and Gherkin                                                    |
| API testing    | Karate                                                                 |
| Test runner    | JUnit 5 with the Karate parallel runner                                |
| Build          | Maven                                                                  |
| API under test | HAPI FHIR JPA Server (FHIR R4), in Docker (`hapiproject/hapi`)         |
| Test data      | JSON templates and CSV files, with identifiers generated in JavaScript |
| Reporting      | Karate HTML report                                                     |
| CI/CD          | GitHub Actions, with the FHIR server as a service container            |
| IDE            | IntelliJ IDEA                                                          |

---

## 🏗️ Architecture

```text
healthcare-api-automation-framework
├── src/test/java/
│   ├── karate-config.js           Base URL per environment (docker, public), headers, and
│   │                              helpers for unique ids, random names and dates
│   ├── logback-test.xml           Logging
│   └── healthcare/
│       ├── HealthcareTest.java    Parallel runner, filtered by tags
│       ├── patient/               patient.feature, patient-search.feature, versioning.feature
│       ├── appointment/           practitioner.feature, appointment.feature
│       ├── observation/           vital-signs.feature
│       ├── bundle/                transaction.feature (transactions and paging)
│       ├── validation/            errors.feature ($validate and error handling)
│       ├── flows/                 patient-visit.feature
│       └── common/
│           ├── helpers/           Reusable features: create-patient, create-practitioner,
│           │                      book-appointment, create-observation, delete-resource,
│           │                      and clean-up.js, which deletes what each scenario created
│           ├── templates/         FHIR resource templates: Patient, Practitioner,
│           │                      Appointment, Observation, Bundle
│           ├── schemas/           Expected shapes of resources and OperationOutcome
│           └── data/              CSV test data: patients and vital signs
├── .github/                       CI: the FHIR server as a service container, the tests, and the published report
├── report/                        Landing page of the published report
├── docs/                          Test strategy, test plan, test cases and defects
├── docker-compose.yml             The HAPI FHIR server for local runs
└── pom.xml
```

**How a test flows:**

```text
   karate-config.js         ──►  FHIR base URL for the environment (Docker or public)
          │
   call create-patient      ──►  POST /Patient with a unique identifier   (setup)
          │
   the request under test, for example POST /Observation for that patient
          │
   match response == schema  ──►  status, resourceType, references and values
          │
   call clean-up            ──►  DELETE the resources the test created
```

---

## ✍️ Examples

**Register a patient and check versioning**

```gherkin
Feature: Patients

  Background:
    * url fhirBaseUrl
    * configure headers = { Accept: 'application/fhir+json', 'Content-Type': 'application/fhir+json' }
    * def patient = read('classpath:healthcare/common/templates/patient.json')

  @smoke
  Scenario: A registered patient gets a new version when their phone number changes
    Given path 'Patient'
    And request patient
    When method post
    Then status 201
    And match response.resourceType == 'Patient'
    And match response.meta.versionId == '1'
    * def patientId = response.id

    * set response.telecom[0].value = '+1 514 555 0199'
    Given path 'Patient', patientId
    And request response
    When method put
    Then status 200
    And match response.meta.versionId == '2'

    Given path 'Patient', patientId, '_history', '1'
    When method get
    Then status 200
    And match response.telecom[0].value != '+1 514 555 0199'
```

**Data-driven vital signs**

```gherkin
  @regression
  Scenario Outline: A <vitalSign> of <value> <unit> is recorded for the patient
    * def observation = call read('classpath:healthcare/common/helpers/build-observation.feature') { patientId: '#(patientId)', loinc: '<loinc>', value: <value>, unit: '<unit>' }

    Given path 'Observation'
    And request observation.resource
    When method post
    Then status 201
    And match response.subject.reference == 'Patient/' + patientId
    And match response.valueQuantity.value == <value>

    Examples:
      | vitalSign   | loinc  | value | unit  |
      | heart rate  | 8867-4 | 72    | /min  |
      | temperature | 8310-5 | 36.8  | Cel   |
      | weight      | 29463-7| 68.5  | kg    |
```

---

## ▶️ Run the tests

**Requirements:** Java 21 and Maven. Docker to run the FHIR server locally.

```bash
# Start the FHIR server on http://localhost:8080/fhir (it takes about a minute)
docker compose up -d

# Run every test against the Docker server
mvn test

# Run one group of tests
mvn test -Dkarate.options="--tags @smoke"

# Run the scenarios that document a known server defect
mvn test -Dkarate.options="--tags @known-defect"

# No Docker? Run against the public HAPI test server
mvn test -Dkarate.env=public

# Stop the server
docker compose down
```

The HTML report is saved in `target/karate-reports/karate-summary.html`.

---

## ⚙️ CI/CD

GitHub Actions runs the suite on every push to `main`, on every pull request, and on demand:

- **FHIR server as a service container:** HAPI FHIR starts in Docker inside the pipeline, and the tests wait until `/fhir/metadata` answers.
- **Parallel run:** the features run in 5 parallel threads.
- **Artifacts:** the Karate HTML report of every run.
- **Published report:** on `main`, the report is published on **[GitHub Pages](https://naksu707.github.io/healthcare-api-automation-framework/)**, with a summary page.

---

## 🗺️ Roadmap

- [x] Framework core: Maven, Karate, the parallel runner, `karate-config.js`, Docker Compose
- [x] Patients: CRUD, search, conditional create and versioning
- [x] Appointments and practitioners
- [x] Vital signs with LOINC codes
- [x] Transactions and paging with `Bundle`
- [x] Validation and error handling with `OperationOutcome`
- [x] End-to-end flow: a patient visit
- [x] CI with GitHub Actions and the FHIR server as a service container
- [x] Report published on GitHub Pages
- [x] Test strategy, test plan, test cases and defect reports

---

## ⚠️ Known limitations

- Every patient and clinical value in this project is **synthetic**. The framework never uses real health data.
- The public HAPI test server is shared and is reset from time to time, so its data can change at any time. The Docker server is the default for local runs and CI.
- The project tests the FHIR API, not clinical rules: it checks that data is stored, linked and returned correctly, not whether a value is medically normal.

---

> [!NOTE]
> **Project status: Completed ✅**
> This repository is finished and is no longer being updated. All projects were last verified to work correctly as of **November 27, 2026**. Later changes to browsers, libraries or dependencies may affect how some projects run.

---

<div align="center">

Made by 💜 **[Maria Jose Ospina](https://github.com/naksu707)** 💜

</div>

