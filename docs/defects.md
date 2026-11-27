# Defects

Defects found while testing the HAPI FHIR server (FHIR R4) running in Docker (`hapiproject/hapi:latest`).

| ID      | Severity | Title                                                                              | Status | Found by  |
| ------- | -------- | ---------------------------------------------------------------------------------- | ------ | --------- |
| BUG-001 | Low      | A body sent as `text/plain` is parsed as JSON and answered with 400 instead of 415 | Open   | TC-VAL-07 |

Apart from BUG-001, the server answered as the FHIR R4 specification describes in every scenario: versioning, conditional create, referential integrity, atomic transactions, paging, `$validate` and `$everything`.

---

## BUG-001 · A body sent as `text/plain` is answered with 400 instead of 415

| Field                      | Value                                                                                          |
| -------------------------- | ---------------------------------------------------------------------------------------------- |
| **Severity**               | Low: the request is still rejected, but the status code points the client to the wrong problem |
| **Resource and operation** | `POST /Patient` (any create or update)                                                         |
| **Environment**            | HAPI FHIR JPA Server `hapiproject/hapi:latest`, FHIR R4, Docker                                |
| **Found by**               | TC-VAL-07 (`validation/errors.feature`)                                                        |

**Steps to reproduce**

```http
POST /fhir/Patient
Content-Type: text/plain
Accept: application/fhir+json

resourceType: Patient
```

**Expected result:** `415 Unsupported Media Type`. The server only accepts FHIR formats (`application/fhir+json`, `application/fhir+xml`), and HTTP ([RFC 9110, section 15.5.16](https://www.rfc-editor.org/rfc/rfc9110#section-15.5.16)) defines 415 for a request whose content type the server does not support.

**Actual result:** `400 Bad Request`. The server ignores the declared content type, tries to parse the body as JSON, and fails:

```json
{
  "resourceType": "OperationOutcome",
  "issue": [
    {
      "severity": "error",
      "code": "processing",
      "diagnostics": "HAPI-0450: Failed to parse request body as JSON resource. Error was: HAPI-1861: Failed to parse JSON encoded FHIR content: HAPI-1859: Content does not appear to be FHIR JSON, first non-whitespace character was: 'r' (must be '{')"
    }
  ]
}
```

**Impact:** low. A client that sends the wrong `Content-Type` is told its JSON is malformed, so the real mistake (the header) is harder to find.

**How the tests handle it:** TC-VAL-07 keeps expecting 415 and is tagged `@known-defect`. The normal run leaves it out; `mvn test -Dkarate.options="--tags @known-defect"` runs it, and it will pass on its own once the server is fixed.

---

## How defects are reported

When a response differs from the FHIR R4 specification or HTTP, it is added here with its ID, severity, resource and operation, environment, steps to reproduce, expected result (with the reference), actual result, impact and the test case that found it.
