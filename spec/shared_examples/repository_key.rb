# frozen_string_literal: true

# Which signing key the module uses for a given set of parameters: the key
# vendored for the major version (2.x and 3.x repositories are signed with
# different keys) unless repository_gpg_key is given.
def expected_repository_key(parameter)
  major = parameter['version'] != :undef && Gem::Version.new(parameter['version']) >= Gem::Version.new('3') ? '3' : '2'
  custom = parameter.fetch('repository_gpg_key', :undef)
  {
    'major' => major,
    'custom' => custom == :undef ? nil : custom,
    'source' => custom == :undef ? "puppet:///modules/opensearch_dashboards/opensearch-#{major}.asc" : custom,
  }
end
