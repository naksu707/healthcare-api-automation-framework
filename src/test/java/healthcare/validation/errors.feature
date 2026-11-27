@validation @negative
Feature: Validation and errors

  Background:
    * url fhirBaseUrl
    * def outcomeSchema = read('classpath:healthcare/common/schemas/operation-outcome.json')
    * def issueSchema = read('classpath:healthcare/common/schemas/issue.json')

  Scenario: TC-VAL-01 A patient with an invalid gender code is rejected with 400
    * def patient = { resourceType: 'Patient', name: [{ family: 'Invalid' }], gender: 'robot' }
    Given path 'Patient'
    And request patient
    When method post
    Then status 400
    And match response contains deep outcomeSchema
    And match each response.issue contains issueSchema

  Scenario: TC-VAL-02 A resource of the wrong type is rejected with 400
    * def observation = { resourceType: 'Observation', status: 'final', code: { text: 'Heart rate' } }
    Given path 'Patient'
    And request observation
    When method post
    Then status 400
    And match response contains deep outcomeSchema

  Scenario: TC-VAL-03 A body that is not valid JSON is rejected with 400
    Given path 'Patient'
    And request '{ "resourceType": "Patient", "name": [ '
    When method post
    Then status 400
    And match response contains deep outcomeSchema

  Scenario: TC-VAL-04 An unknown resource type answers 404
    Given path 'Unicorn', '1'
    When method get
    Then status 404
    And match response contains deep outcomeSchema

  Scenario: TC-VAL-05 $validate accepts a valid patient without errors
    * def patient = { resourceType: 'Patient', name: [{ family: 'Valid', given: ['Ana'] }], gender: 'female', birthDate: '1990-04-12' }
    Given path 'Patient', '$validate'
    And request patient
    When method post
    Then status 200
    And match response.resourceType == 'OperationOutcome'
    * def errors = karate.jsonPath(response, "$.issue[?(@.severity == 'error' || @.severity == 'fatal')]")
    And match errors == '#[0]'

  Scenario: TC-VAL-06 $validate reports an error for an observation without its required status
    * def observation = { resourceType: 'Observation', code: { coding: [{ system: 'http://loinc.org', code: '8867-4' }] } }
    Given path 'Observation', '$validate'
    And request observation
    When method post
    # HAPI answers 200 or 412 for a failed validation; either way the issues are in the body
    Then assert responseStatus == 200 || responseStatus == 412
    And match response.resourceType == 'OperationOutcome'
    * def errors = karate.jsonPath(response, "$.issue[?(@.severity == 'error' || @.severity == 'fatal')]")
    And match errors == '#[_ > 0]'

  # BUG-001: the server tries to parse plain text as JSON and answers 400 instead of 415.
  # Excluded from the normal run until it is fixed; run it with --tags @known-defect
  @known-defect
  Scenario: TC-VAL-07 A body sent as plain text instead of FHIR JSON is rejected with 415
    Given path 'Patient'
    And header Content-Type = 'text/plain'
    And request 'resourceType: Patient'
    When method post
    Then status 415
