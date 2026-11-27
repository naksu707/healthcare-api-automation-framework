/**
 * Deletes every resource the scenario created. Used as afterScenario:
 *   * def createdResources = []
 *   * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')
 * and, after creating a resource:
 *   * karate.appendTo('createdResources', 'Patient/' + id)
 *
 * Resources are deleted newest first: the server refuses to delete a patient while
 * an appointment or an observation still points to them (referential integrity).
 */
function fn() {
  var resources = karate.get('createdResources') || [];
  for (var i = resources.length - 1; i >= 0; i--) {
    karate.call('classpath:healthcare/common/helpers/delete-resource.feature', { resourcePath: resources[i] });
  }
}
