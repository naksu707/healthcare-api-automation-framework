# Test plan

| Field          | Value                                                     |
| -------------- | --------------------------------------------------------- |
| **Product**    | HAPI FHIR JPA Server, FHIR R4 (`hapiproject/hapi:latest`) |
| **Approach**   | See [`test-strategy.md`](test-strategy.md)                |
| **Test cases** | See [`test-cases.md`](test-cases.md)                      |
| **Defects**    | See [`defects.md`](defects.md)                            |

## 1. Features and priorities

| Feature                                              | Priority          | Scenarios | Feature files                     |
| ---------------------------------------------------- | ----------------- | --------- | --------------------------------- |
| Patients: register, read, search, versions, deletion | Critical          | 15        | `patient/*.feature`               |
| Practitioners and appointments                       | Critical / High   | 7         | `appointment/*.feature`           |
| Vital signs                                          | Critical / High   | 11        | `observation/vital-signs.feature` |
| Transactions and paging                              | Critical / Medium | 3         | `bundle/transaction.feature`      |
| Validation and errors                                | High / Medium     | 7         | `validation/errors.feature`       |
| End-to-end patient visit                             | Critical          | 1         | `flows/patient-visit.feature`     |

**Total:** 44 scenarios, run in 5 parallel threads: 43 in the normal run, plus 1 tagged `@known-defect` that reproduces BUG-001.

## 2. Schedule

| Phase | Content                                                                             | Status  |
| ----- | ----------------------------------------------------------------------------------- | ------- |
| 1     | Framework core, patients, validation, CI with the FHIR server in Docker             | ✅ Done |
| 2     | Practitioners, appointments, vital signs                                            | ✅ Done |
| 3     | Transactions, paging, `$validate`, end-to-end flow, published report, documentation | ✅ Done |

## 3. Running the tests

```bash
docker compose up -d                       # start the FHIR server
mvn test                                   # every scenario
mvn test -Dkarate.options="--tags @smoke"  # the quick check
mvn test -Dkarate.env=public               # without Docker
```

## 4. Risks

| Risk                                       | Impact                                   | Mitigation                                                                               |
| ------------------------------------------ | ---------------------------------------- | ---------------------------------------------------------------------------------------- |
| The FHIR server is slow to start           | Tests fail with "connection reset"       | CI waits until `/fhir/metadata` answers; locally, a wait command in the README           |
| A new HAPI FHIR version changes a behavior | Tests fail without a real defect         | The failure is analyzed against the FHIR specification before it is reported as a defect |
| The public server is shared and reset      | Runs with `-Dkarate.env=public` can fail | Docker is the default for local runs and CI                                              |
