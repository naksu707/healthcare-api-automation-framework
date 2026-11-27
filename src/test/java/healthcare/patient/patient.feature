@patient
Feature: Patients · Register and read

  Background:
    * url fhirBaseUrl
    * def patientSchema = read('classpath:healthcare/common/schemas/patient.json')
    * def outcomeSchema = read('classpath:healthcare/common/schemas/operation-outcome.json')
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')

  @smoke
  Scenario: TC-PAT-01 A new patient is registered with an id, version 1 and a Location header
    * def identifierValue = uniqueId()
    * def family = 'Test' + randomLetters(8)
    * def given = 'Ana'
    * def gender = 'female'
    * def birthDate = '1990-04-12'
    * def phone = '+1 514 555 0100'
    * def patient = read('classpath:healthcare/common/templates/patient.json')

    Given path 'Patient'
    And request patient
    When method post
    Then status 201
    * karate.appendTo('createdResources', 'Patient/' + response.id)
    And match response contains deep patientSchema
    And match response.meta.versionId == '1'
    And match response.name[0].family == family
    And match response.identifier[0] contains { system: '#(identifierSystem)', value: '#(identifierValue)' }
    * def location = karate.response.header('location')
    And match location contains 'Patient/' + response.id + '/_history/1'

  @smoke
  Scenario: TC-PAT-02 A registered patient can be read by id
    * def registered = call read('classpath:healthcare/common/helpers/create-patient.feature') { given: 'Lucia', birthDate: '1985-09-23' }
    * karate.appendTo('createdResources', 'Patient/' + registered.id)

    Given path 'Patient', registered.id
    When method get
    Then status 200
    And match response contains deep patientSchema
    And match response.id == registered.id
    And match response.name[0].given[0] == 'Lucia'
    And match response.birthDate == '1985-09-23'

  @regression
  Scenario Outline: TC-PAT-03 A patient keeps the gender and birth date they were registered with: <given>, <gender>, <birthDate>
    # Each CSV row gives the variables given, gender and birthDate
    * def registered = call read('classpath:healthcare/common/helpers/create-patient.feature') { given: '#(given)', gender: '#(gender)', birthDate: '#(birthDate)' }
    * karate.appendTo('createdResources', 'Patient/' + registered.id)

    Given path 'Patient', registered.id
    When method get
    Then status 200
    And match response.name[0].given[0] == given
    And match response.gender == gender
    And match response.birthDate == birthDate

    Examples:
      | read('classpath:healthcare/common/data/patients.csv') |

  @negative
  Scenario: TC-PAT-04 Reading a patient that does not exist answers 404 with an OperationOutcome
    Given path 'Patient', 'does-not-exist-' + randomLetters(10)
    When method get
    Then status 404
    And match response contains deep outcomeSchema
