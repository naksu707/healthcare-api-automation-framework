@ignore
Feature: Create a practitioner (helper)

  Scenario: Create a practitioner
    * url fhirBaseUrl
    * def identifierValue = karate.get('identifierValue', uniqueId())
    * def family = karate.get('family', 'Doctor' + randomLetters(8))
    * def given = karate.get('given', 'Laura')
    * def gender = karate.get('gender', 'female')
    * def practitioner = read('classpath:healthcare/common/templates/practitioner.json')

    Given path 'Practitioner'
    And request practitioner
    When method post
    Then status 201
    * def id = response.id
    * def created = response
