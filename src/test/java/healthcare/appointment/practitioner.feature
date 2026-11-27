@appointment @practitioner
Feature: Practitioners

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')

  @smoke
  Scenario: TC-PRA-01 A practitioner is registered with their title and identifier
    * def doctor = call read('classpath:healthcare/common/helpers/create-practitioner.feature') { given: 'Laura', gender: 'female' }
    * karate.appendTo('createdResources', 'Practitioner/' + doctor.id)

    Given path 'Practitioner', doctor.id
    When method get
    Then status 200
    And match response.resourceType == 'Practitioner'
    And match response.meta.versionId == '1'
    And match response.name[0] contains { family: '#(doctor.created.name[0].family)', given: ['Laura'], prefix: ['Dr.'] }
    And match response.identifier[0].value == doctor.created.identifier[0].value

  @regression
  Scenario: TC-PRA-02 A practitioner is found by family name
    * def familyName = 'Doctor' + randomLetters(8)
    * def doctor = call read('classpath:healthcare/common/helpers/create-practitioner.feature') { family: '#(familyName)' }
    * karate.appendTo('createdResources', 'Practitioner/' + doctor.id)

    Given path 'Practitioner'
    And param family = familyName
    When method get
    Then status 200
    And match response.type == 'searchset'
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == doctor.id
