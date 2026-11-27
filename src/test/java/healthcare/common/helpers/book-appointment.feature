@ignore
Feature: Book an appointment (helper)

  Requires patientId and practitionerId. The appointment is 30 minutes long,
  on a day in the future (daysAhead, 14 by default) at 9:00 UTC.

  Scenario: Book an appointment
    * url fhirBaseUrl
    * def daysAhead = karate.get('daysAhead', 14)
    * def day = daysFromToday(daysAhead)
    * def status = karate.get('status', 'booked')
    * def description = karate.get('description', 'General check-up')
    * def start = day + 'T09:00:00Z'
    * def end = day + 'T09:30:00Z'
    * def appointment = read('classpath:healthcare/common/templates/appointment.json')

    Given path 'Appointment'
    And request appointment
    When method post
    Then status 201
    * def id = response.id
    * def created = response
