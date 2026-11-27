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
