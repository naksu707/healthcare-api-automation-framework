@patient @search
Feature: Patients · Search

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')

  @smoke
  Scenario: TC-PAT-05 A patient is found by their identifier
    * def identifier = uniqueId()
    * def registered = call read('classpath:healthcare/common/helpers/create-patient.feature') { identifierValue: '#(identifier)' }
    * karate.appendTo('createdResources', 'Patient/' + registered.id)

    Given path 'Patient'
    And param identifier = identifierSystem + '|' + identifier
    When method get
    Then status 200
    And match response.resourceType == 'Bundle'
    And match response.type == 'searchset'
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == registered.id

  @regression
  Scenario: TC-PAT-06 Patients are found by family name and birth date
    * def familyName = 'Search' + randomLetters(8)
    * def first = call read('classpath:healthcare/common/helpers/create-patient.feature') { family: '#(familyName)', given: 'Elena', birthDate: '1992-02-02' }
    * def second = call read('classpath:healthcare/common/helpers/create-patient.feature') { family: '#(familyName)', given: 'Pablo', birthDate: '1960-06-06' }
    * karate.appendTo('createdResources', 'Patient/' + first.id)
    * karate.appendTo('createdResources', 'Patient/' + second.id)

    Given path 'Patient'
    And param family = familyName
    When method get
    Then status 200
    And match response.entry == '#[2]'

    Given path 'Patient'
    And param family = familyName
    And param birthdate = '1992-02-02'
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == first.id

  @regression
  Scenario: TC-PAT-07 A conditional create does not duplicate a patient who already exists
    * def identifier = uniqueId()
    * def registered = call read('classpath:healthcare/common/helpers/create-patient.feature') { identifierValue: '#(identifier)' }
    * karate.appendTo('createdResources', 'Patient/' + registered.id)
    * def identifierValue = identifier
    * def family = registered.created.name[0].family
    * def given = 'Ana'
    * def gender = 'female'
    * def birthDate = '1990-04-12'
    * def phone = '+1 514 555 0100'
    * def samePatient = read('classpath:healthcare/common/templates/patient.json')

    Given path 'Patient'
    And header If-None-Exist = 'identifier=' + identifierSystem + '|' + identifier
    And request samePatient
    When method post
    Then status 200

    Given path 'Patient'
    And param identifier = identifierSystem + '|' + identifier
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == registered.id

  @negative
  Scenario: TC-PAT-08 A search with no matches returns an empty searchset
    Given path 'Patient'
    And param family = 'Nobody' + randomLetters(12)
    When method get
    Then status 200
    And match response.resourceType == 'Bundle'
    And match response.type == 'searchset'
    And match response.entry == '#notpresent'
