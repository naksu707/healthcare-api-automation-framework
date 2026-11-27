@bundle
Feature: Transactions and paging

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')
    # "Patient/12/_history/1" -> "Patient/12"
    * def withoutVersion = function(location) { return location.split('/_history')[0] }

  @smoke
  Scenario: TC-BUN-01 A transaction registers a patient and two vital signs in one request
    * def identifierValue = uniqueId()
    * def family = 'Bundle' + randomLetters(8)
    * def patientUrn = 'urn:uuid:' + uniqueId()
    * def secondSubject = patientUrn
    * def effective = daysFromToday(-1) + 'T08:00:00Z'
    * def bundle = read('classpath:healthcare/common/templates/transaction-bundle.json')

    Given request bundle
    When method post
    Then status 200
    And match response.resourceType == 'Bundle'
    And match response.type == 'transaction-response'
    And match response.entry == '#[3]'
    * def locations = karate.jsonPath(response, '$.entry[*].response.location')
    * karate.forEach(locations, function(location){ karate.appendTo('createdResources', location.split('/_history')[0]) })
    * def statuses = karate.jsonPath(response, '$.entry[*].response.status')
    And match each statuses == '#regex 201.*'
    * def patientPath = withoutVersion(locations[0])

    # Both observations point to the new patient, not to the temporary urn:uuid
    Given url fhirBaseUrl
    And path 'Observation'
    And param subject = patientPath
    When method get
    Then status 200
    And match response.entry == '#[2]'
    * def subjects = karate.jsonPath(response, '$.entry[*].resource.subject.reference')
    And match each subjects == patientPath

  @regression
  Scenario: TC-BUN-02 A transaction with one invalid entry saves nothing
    * def identifierValue = uniqueId()
    * def family = 'Rollback' + randomLetters(8)
    * def patientUrn = 'urn:uuid:' + uniqueId()
    # The second observation points to a patient who does not exist
    * def secondSubject = 'Patient/does-not-exist-' + randomLetters(10)
    * def effective = daysFromToday(-1) + 'T08:00:00Z'
    * def bundle = read('classpath:healthcare/common/templates/transaction-bundle.json')

    Given request bundle
    When method post
    Then assert responseStatus >= 400 && responseStatus < 500
    And match response.resourceType == 'OperationOutcome'

    # The patient in the same transaction was not saved either
    Given path 'Patient'
    And param identifier = identifierSystem + '|' + identifierValue
    When method get
    Then status 200
    And match response.entry == '#notpresent'

  @regression
  Scenario: TC-BUN-03 Search results come in pages that follow the next link
    * def familyName = 'Paging' + randomLetters(8)
    * def first = call read('classpath:healthcare/common/helpers/create-patient.feature') { family: '#(familyName)', given: 'Uno' }
    * def second = call read('classpath:healthcare/common/helpers/create-patient.feature') { family: '#(familyName)', given: 'Dos' }
    * def third = call read('classpath:healthcare/common/helpers/create-patient.feature') { family: '#(familyName)', given: 'Tres' }
    * karate.appendTo('createdResources', 'Patient/' + first.id)
    * karate.appendTo('createdResources', 'Patient/' + second.id)
    * karate.appendTo('createdResources', 'Patient/' + third.id)

    Given path 'Patient'
    And param family = familyName
    And param _count = 2
    When method get
    Then status 200
    And match response.entry == '#[2]'
    * def firstPageIds = karate.jsonPath(response, '$.entry[*].resource.id')
    * def nextLinks = karate.jsonPath(response, "$.link[?(@.relation == 'next')].url")
    And match nextLinks == '#[1]'

    Given url nextLinks[0]
    When method get
    Then status 200
    And match response.entry == '#[1]'
    * def lastId = response.entry[0].resource.id
    And match firstPageIds !contains lastId
    * def allIds = karate.map([first, second, third], function(patient){ return patient.id })
    And match allIds contains lastId
