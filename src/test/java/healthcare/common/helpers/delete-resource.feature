@ignore
Feature: Delete a resource (helper)

  Deletes one resource, for example Patient/123, when a test ends.
  The resource may already be deleted, so the status is not checked.

  Scenario: Delete a resource
    * url fhirBaseUrl
    Given path resourcePath
    When method delete
