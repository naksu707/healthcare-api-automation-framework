/**
 * Deletes every resource the scenario created. Used as afterScenario:
 *   * def createdResources = []
 *   * configure afterScenario = read('classpath:healthcare/common/helpers/clean-up.js')
 * and, after creating a resource:
 *   * karate.appendTo('createdResources', 'Patient/' + id)
 */
function fn() {
  var resources = karate.get('createdResources') || [];
  for (var i = 0; i < resources.length; i++) {
    karate.call('classpath:healthcare/common/helpers/delete-resource.feature', { resourcePath: resources[i] });
  }
}
