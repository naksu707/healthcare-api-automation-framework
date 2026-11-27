@patient @versioning
Feature: Patients · Versions, history and deletion

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')
    * def registered = call read('classpath:healthcare/common/helpers/create-patient.feature') { phone: '+1 514 555 0100' }
    * karate.appendTo('createdResources', 'Patient/' + registered.id)
    * def patientId = registered.id

  @smoke
  Scenario: TC-PAT-09 Updating a patient creates version 2
    * def changed = registered.created
    * set changed.telecom[0].value = '+1 514 555 0199'

    Given path 'Patient', patientId
    And request changed
    When method put
    Then status 200
    And match response.meta.versionId == '2'
    And match response.telecom[0].value == '+1 514 555 0199'

  @regression
  Scenario: TC-PAT-10 The first version can still be read after an update (vread)
    * def changed = registered.created
    * set changed.telecom[0].value = '+1 514 555 0199'
    Given path 'Patient', patientId
    And request changed
    When method put
    Then status 200

    Given path 'Patient', patientId, '_history', '1'
    When method get
    Then status 200
    And match response.meta.versionId == '1'
    And match response.telecom[0].value == '+1 514 555 0100'

  @regression
  Scenario: TC-PAT-11 The history lists every version, newest first
    * def changed = registered.created
    * set changed.active = false
    Given path 'Patient', patientId
    And request changed
    When method put
    Then status 200

    Given path 'Patient', patientId, '_history'
    When method get
    Then status 200
    And match response.resourceType == 'Bundle'
    And match response.type == 'history'
    And match response.entry == '#[2]'
    And match response.entry[0].resource.meta.versionId == '2'
    And match response.entry[1].resource.meta.versionId == '1'

  @regression
  Scenario: TC-PAT-12 A deleted patient answers 410 Gone, and their history is kept
    Given path 'Patient', patientId
    When method delete
    Then status 200

    Given path 'Patient', patientId
    When method get
    Then status 410

    Given path 'Patient', patientId, '_history', '1'
    When method get
    Then status 200
    And match response.id == patientId
