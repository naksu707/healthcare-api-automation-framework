@ignore
Feature: Create a patient (helper)

  Called by other features to register a patient for a test.
  Every argument is optional; missing ones get unique or default values.

  Scenario: Create a patient
    * url fhirBaseUrl
    * def identifierValue = karate.get('identifierValue', uniqueId())
    * def family = karate.get('family', 'Test' + randomLetters(8))
    * def given = karate.get('given', 'Ana')
    * def gender = karate.get('gender', 'female')
    * def birthDate = karate.get('birthDate', '1990-04-12')
    * def phone = karate.get('phone', '+1 514 555 0100')
    * def patient = read('classpath:healthcare/common/templates/patient.json')

    Given path 'Patient'
    And request patient
    When method post
    Then status 201
    * def id = response.id
    * def created = response
