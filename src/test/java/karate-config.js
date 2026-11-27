function fn() {
  // docker (default): the HAPI FHIR server from docker-compose.yml or the CI service container
  // public: the shared HAPI test server
  var env = karate.env || 'docker';

  var baseUrls = {
    docker: 'http://localhost:8080/fhir',
    public: 'https://hapi.fhir.org/baseR4'
  };

  var config = {
    env: env,
    fhirBaseUrl: karate.properties['fhir.baseUrl'] || baseUrls[env],
    // Every identifier the tests create uses this system, so test data is easy to recognize
    identifierSystem: 'urn:healthcare-api-automation:patient-id'
  };

  if (!config.fhirBaseUrl) {
    karate.fail('Unknown environment "' + env + '". Use docker or public.');
  }

  karate.configure('connectTimeout', 30000);
  karate.configure('readTimeout', 60000);
  karate.configure('headers', {
    Accept: 'application/fhir+json',
    'Content-Type': 'application/fhir+json'
  });

  // Unique values, so tests never clash with each other or with other users' data
  config.uniqueId = function () {
    return '' + Java.type('java.util.UUID').randomUUID();
  };
  config.randomLetters = function (length) {
    var letters = 'abcdefghijklmnopqrstuvwxyz';
    var text = '';
    for (var i = 0; i < length; i++) {
      text += letters.charAt(Math.floor(Math.random() * letters.length));
    }
    return text;
  };

  // A date (yyyy-mm-dd) a number of days from today, for appointments and observations
  config.daysFromToday = function (days) {
    return '' + Java.type('java.time.LocalDate').now().plusDays(days);
  };

  karate.log('Environment:', env, '- FHIR server:', config.fhirBaseUrl);
  return config;
}
