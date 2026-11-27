@observation @vital-signs
Feature: Vital signs

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')
    * def patient = call read('classpath:healthcare/common/helpers/create-patient.feature')
    * karate.appendTo('createdResources', 'Patient/' + patient.id)
    * def patientId = patient.id
    * def recordVitalSign = 'classpath:healthcare/common/helpers/create-observation.feature'

  @regression
  Scenario Outline: TC-VIT-01 A <vitalSign> of <value> <unit> is recorded for the patient
    # Each CSV row gives the variables vitalSign, loincCode, value and unit
    * def amount = Number(value)
    * def vital = call read(recordVitalSign) { patientId: '#(patientId)', loincCode: '#(loincCode)', display: '#(vitalSign)', value: '#(amount)', unit: '#(unit)' }
    * karate.appendTo('createdResources', 'Observation/' + vital.id)

    Given path 'Observation', vital.id
    When method get
    Then status 200
    And match response.status == 'final'
    And match response.category[0].coding[0].code == 'vital-signs'
    And match response.code.coding[0] contains { system: 'http://loinc.org', code: '#(loincCode)' }
    And match response.subject.reference == 'Patient/' + patientId
    And match response.valueQuantity contains { value: '#(amount)', code: '#(unit)', system: 'http://unitsofmeasure.org' }

    Examples:
      | read('classpath:healthcare/common/data/vital-signs.csv') |

  @smoke
  Scenario: TC-VIT-02 A blood pressure is recorded with its systolic and diastolic values
    * def systolic = 120
    * def diastolic = 80
    * def effective = daysFromToday(-1) + 'T10:30:00Z'
    * def bloodPressure = read('classpath:healthcare/common/templates/blood-pressure.json')

    Given path 'Observation'
    And request bloodPressure
    When method post
    Then status 201
    * karate.appendTo('createdResources', 'Observation/' + response.id)
    And match response.code.coding[0].code == '85354-9'
    And match response.component == '#[2]'
    And match response.component[0].code.coding[0].code == '8480-6'
    And match response.component[0].valueQuantity.value == 120
    And match response.component[1].code.coding[0].code == '8462-4'
    And match response.component[1].valueQuantity.value == 80

  @regression
  Scenario: TC-VIT-03 A patient's vital signs are found by LOINC code
    * def heartRate = call read(recordVitalSign) { patientId: '#(patientId)', loincCode: '8867-4', display: 'Heart rate', value: 72, unit: '/min' }
    * def temperature = call read(recordVitalSign) { patientId: '#(patientId)', loincCode: '8310-5', display: 'Body temperature', value: 36.8, unit: 'Cel' }
    * karate.appendTo('createdResources', 'Observation/' + heartRate.id)
    * karate.appendTo('createdResources', 'Observation/' + temperature.id)

    Given path 'Observation'
    And param subject = 'Patient/' + patientId
    And param category = 'vital-signs'
    When method get
    Then status 200
    And match response.entry == '#[2]'

    Given path 'Observation'
    And param subject = 'Patient/' + patientId
    And param code = 'http://loinc.org|8867-4'
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == heartRate.id

  @regression
  Scenario: TC-VIT-04 A search by value finds only the high heart rate
    * def normal = call read(recordVitalSign) { patientId: '#(patientId)', loincCode: '8867-4', display: 'Heart rate', value: 72, unit: '/min' }
    * def high = call read(recordVitalSign) { patientId: '#(patientId)', loincCode: '8867-4', display: 'Heart rate', value: 130, unit: '/min' }
    * karate.appendTo('createdResources', 'Observation/' + normal.id)
    * karate.appendTo('createdResources', 'Observation/' + high.id)

    Given path 'Observation'
    And param subject = 'Patient/' + patientId
    And param code = 'http://loinc.org|8867-4'
    # Only values greater than 100 /min
    And params { 'value-quantity': 'gt100' }
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == high.id
    And match response.entry[0].resource.valueQuantity.value == 130

  @regression
  Scenario: TC-VIT-05 Searching with _include returns the patient together with their vital signs
    * def heartRate = call read(recordVitalSign) { patientId: '#(patientId)', loincCode: '8867-4', display: 'Heart rate', value: 72, unit: '/min' }
    * karate.appendTo('createdResources', 'Observation/' + heartRate.id)

    Given path 'Observation'
    And param subject = 'Patient/' + patientId
    And param _include = 'Observation:subject'
    When method get
    Then status 200
    * def matches = karate.jsonPath(response, "$.entry[?(@.search.mode == 'match')].resource")
    * def included = karate.jsonPath(response, "$.entry[?(@.search.mode == 'include')].resource")
    And match matches == '#[1]'
    And match matches[0].resourceType == 'Observation'
    And match included == '#[1]'
    And match included[0] contains { resourceType: 'Patient', id: '#(patientId)' }

  @negative
  Scenario: TC-VIT-06 A vital sign for a patient who does not exist is rejected
    * def loincCode = '8867-4'
    * def display = 'Heart rate'
    * def value = 72
    * def unit = '/min'
    * def effective = daysFromToday(-1) + 'T10:30:00Z'
    * def patientId = 'does-not-exist-' + randomLetters(10)
    * def observation = read('classpath:healthcare/common/templates/observation.json')

    Given path 'Observation'
    And request observation
    When method post
    Then status 400
    And match response.resourceType == 'OperationOutcome'
