# @summary
#  Install the Debian apt repository for OpenSearch Dashboards.
#
# @api private
#
class opensearch_dashboards::repository::debian {
  assert_private()

  $location = $opensearch_dashboards::version =~ Undef ? {
    true  => pick($opensearch_dashboards::repository_location, 'https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/2.x/apt'),
    false => pick($opensearch_dashboards::repository_location, "https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/${opensearch_dashboards::version[0]}.x/apt"),
  }

  # Not the key name used by the opensearch module, so both modules can manage
  # their repository on the same host.
  $key_name = if $opensearch_dashboards::version and versioncmp($opensearch_dashboards::version, '3') >= 0 {
    'opensearch-dashboards-3.asc'
  } else {
    'opensearch-dashboards-2.asc'
  }

  apt::source { 'opensearch-dashboards':
    ensure   => $opensearch_dashboards::repository_ensure,
    location => $location,
    release  => 'stable',
    repos    => 'main',
    key      => {
      'name'   => $key_name,
      'source' => $opensearch_dashboards::real_repository_gpg_key,
    },
  }

  include apt

  if $opensearch_dashboards::manage_package {
    Apt::Source['opensearch-dashboards'] ~> Exec['apt_update'] -> Package['opensearch-dashboards']
  } else {
    Apt::Source['opensearch-dashboards'] ~> Exec['apt_update']
  }
}
