@ignore
Feature: Record a vital sign (helper)

  Requires patientId, loincCode, display, value (a number) and unit (UCUM).

  Scenario: Record a vital sign
    * url fhirBaseUrl
    * def effective = karate.get('effective', daysFromToday(-1) + 'T10:30:00Z')
    * def observation = read('classpath:healthcare/common/templates/observation.json')

    Given path 'Observation'
    And request observation
    When method post
    Then status 201
    * def id = response.id
    * def created = response
