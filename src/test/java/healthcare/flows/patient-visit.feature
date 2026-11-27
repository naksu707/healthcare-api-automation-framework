@flow @smoke
Feature: End-to-end · A patient visit

  A new patient books an appointment, the practitioner records their vital signs
  at the visit, the appointment is marked as fulfilled, and the patient's whole
  record is read back with $everything.

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')

  Scenario: TC-FLOW-01 Register, book, record vital signs, complete the visit and read the full record
    # 1. Register the patient and the practitioner
    * def patient = call read('classpath:healthcare/common/helpers/create-patient.feature') { given: 'Valentina', birthDate: '1987-05-09' }
    * karate.appendTo('createdResources', 'Patient/' + patient.id)
    * def doctor = call read('classpath:healthcare/common/helpers/create-practitioner.feature') { given: 'Andres', gender: 'male' }
    * karate.appendTo('createdResources', 'Practitioner/' + doctor.id)

    # 2. Book the appointment
    * def booking = call read('classpath:healthcare/common/helpers/book-appointment.feature') { patientId: '#(patient.id)', practitionerId: '#(doctor.id)', daysAhead: 1, description: 'Annual check-up' }
    * karate.appendTo('createdResources', 'Appointment/' + booking.id)
    And match booking.created.status == 'booked'

    # 3. Record the vital signs at the visit
    * def recordVitalSign = 'classpath:healthcare/common/helpers/create-observation.feature'
    * def heartRate = call read(recordVitalSign) { patientId: '#(patient.id)', loincCode: '8867-4', display: 'Heart rate', value: 76, unit: '/min' }
    * def weight = call read(recordVitalSign) { patientId: '#(patient.id)', loincCode: '29463-7', display: 'Body weight', value: 62.4, unit: 'kg' }
    * karate.appendTo('createdResources', 'Observation/' + heartRate.id)
    * karate.appendTo('createdResources', 'Observation/' + weight.id)

    # 4. Mark the appointment as fulfilled
    * def fulfilled = booking.created
    * set fulfilled.status = 'fulfilled'
    Given path 'Appointment', booking.id
    And request fulfilled
    When method put
    Then status 200
    And match response.status == 'fulfilled'

    # 5. Read the patient's whole record
    Given path 'Patient', patient.id, '$everything'
    When method get
    Then status 200
    And match response.resourceType == 'Bundle'
    * def resources = karate.jsonPath(response, '$.entry[*].resource')
    * def types = karate.jsonPath(response, '$.entry[*].resource.resourceType')
    And match types contains ['Patient', 'Appointment', 'Observation']
    * def observations = karate.filter(resources, function(r){ return r.resourceType == 'Observation' })
    And match observations == '#[2]'
    * def appointments = karate.filter(resources, function(r){ return r.resourceType == 'Appointment' })
    And match appointments[0] contains { id: '#(booking.id)', status: 'fulfilled' }
