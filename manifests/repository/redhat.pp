# @summary
#  Install the RedHat yum repository for OpenSearch Dashboards.
#
# @api private
#
class opensearch_dashboards::repository::redhat {
  assert_private()

  $baseurl = $opensearch_dashboards::version =~ Undef ? {
    true  => pick($opensearch_dashboards::repository_location, 'https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/2.x/yum'),
    false => pick($opensearch_dashboards::repository_location, "https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/${opensearch_dashboards::version[0]}.x/yum"),
  }

  $key_version = if $opensearch_dashboards::version and versioncmp($opensearch_dashboards::version, '3') >= 0 {
    '3'
  } else {
    '2'
  }

  if $opensearch_dashboards::repository_gpg_key =~ Undef {
    # Not the path used by the opensearch module, so both modules can manage
    # their repository on the same host.
    $key_path = "/etc/pki/rpm-gpg/RPM-GPG-KEY-opensearch-dashboards-${key_version}"

    file { $key_path:
      ensure => $opensearch_dashboards::repository_ensure,
      source => "puppet:///modules/opensearch_dashboards/opensearch-${key_version}.asc",
      owner  => 'root',
      group  => 'root',
      mode   => '0644',
    }

    $gpgkey = "file://${key_path}"
  } else {
    $gpgkey = $opensearch_dashboards::real_repository_gpg_key
  }

  yumrepo { 'opensearch-dashboards':
    ensure        => $opensearch_dashboards::repository_ensure,
    descr         => 'OpenSearch Dashboards',
    baseurl       => $baseurl,
    repo_gpgcheck => '1',
    gpgcheck      => '1',
    gpgkey        => $gpgkey,
  }

  if $opensearch_dashboards::repository_gpg_key =~ Undef {
    File[$key_path] -> Yumrepo['opensearch-dashboards']
  }
}
