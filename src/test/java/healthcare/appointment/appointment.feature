@appointment
Feature: Appointments

  Background:
    * url fhirBaseUrl
    * def createdResources = []
    * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')
    * def patient = call read('classpath:healthcare/common/helpers/create-patient.feature')
    * karate.appendTo('createdResources', 'Patient/' + patient.id)
    * def doctor = call read('classpath:healthcare/common/helpers/create-practitioner.feature')
    * karate.appendTo('createdResources', 'Practitioner/' + doctor.id)
    * def patientId = patient.id
    * def practitionerId = doctor.id

  @smoke
  Scenario: TC-APT-01 A patient books an appointment with a practitioner
    * def day = daysFromToday(14)
    * def status = 'booked'
    * def description = 'General check-up'
    * def start = day + 'T09:00:00Z'
    * def end = day + 'T09:30:00Z'
    * def appointment = read('classpath:healthcare/common/templates/appointment.json')

    Given path 'Appointment'
    And request appointment
    When method post
    Then status 201
    * karate.appendTo('createdResources', 'Appointment/' + response.id)
    And match response.status == 'booked'
    And match response.participant == '#[2]'
    * def references = karate.jsonPath(response, '$.participant[*].actor.reference')
    And match references contains only ['#("Patient/" + patientId)', '#("Practitioner/" + practitionerId)']

  @regression
  Scenario: TC-APT-02 Appointments are found by patient, and by practitioner and date
    * def booking = call read('classpath:healthcare/common/helpers/book-appointment.feature') { daysAhead: 21 }
    * karate.appendTo('createdResources', 'Appointment/' + booking.id)

    Given path 'Appointment'
    And param patient = 'Patient/' + patientId
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == booking.id

    Given path 'Appointment'
    And param practitioner = 'Practitioner/' + practitionerId
    And param date = daysFromToday(21)
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == booking.id

  @regression
  Scenario: TC-APT-03 A cancelled appointment gets a new version and is found by its status
    * def booking = call read('classpath:healthcare/common/helpers/book-appointment.feature')
    * karate.appendTo('createdResources', 'Appointment/' + booking.id)
    * def cancelled = booking.created
    * set cancelled.status = 'cancelled'
    * set cancelled.cancelationReason = { text: 'The patient asked to cancel' }

    Given path 'Appointment', booking.id
    And request cancelled
    When method put
    Then status 200
    And match response.status == 'cancelled'
    And match response.meta.versionId == '2'

    Given path 'Appointment'
    And param patient = 'Patient/' + patientId
    And param status = 'cancelled'
    When method get
    Then status 200
    And match response.entry == '#[1]'
    And match response.entry[0].resource.id == booking.id

  @negative
  Scenario: TC-APT-04 An appointment for a patient who does not exist is rejected
    * def day = daysFromToday(14)
    * def status = 'booked'
    * def description = 'General check-up'
    * def start = day + 'T09:00:00Z'
    * def end = day + 'T09:30:00Z'
    * def patientId = 'does-not-exist-' + randomLetters(10)
    * def appointment = read('classpath:healthcare/common/templates/appointment.json')

    Given path 'Appointment'
    And request appointment
    When method post
    Then status 400
    And match response.resourceType == 'OperationOutcome'

  @negative
  Scenario: TC-APT-05 A patient with an appointment cannot be deleted while the appointment exists
    * def booking = call read('classpath:healthcare/common/helpers/book-appointment.feature')
    * karate.appendTo('createdResources', 'Appointment/' + booking.id)

    Given path 'Patient', patientId
    When method delete
    Then status 409
    And match response.resourceType == 'OperationOutcome'

    Given path 'Patient', patientId
    When method get
    Then status 200
