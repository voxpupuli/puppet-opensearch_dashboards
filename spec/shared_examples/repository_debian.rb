# frozen_string_literal: true

shared_examples 'repository_debian' do |parameter|
  it {
    is_expected.to contain_class('opensearch_dashboards::repository::debian')
  }

  location = if parameter['version'] == :undef
               if parameter['repository_location'] == :undef
                 'https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/2.x/apt'
               else
                 parameter['repository_location']
               end
             elsif parameter['repository_location'] == :undef
               "https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/#{parameter['version'][0]}.x/apt"
             else
               parameter['repository_location']
             end

  key = expected_repository_key(parameter)

  it {
    is_expected.to contain_apt__source('opensearch-dashboards').with(
      {
        'ensure'   => parameter['repository_ensure'],
        'location' => location,
        'release'  => 'stable',
        'repos'    => 'main',
        'key'      => {
          'name'   => "opensearch-dashboards-#{key['major']}.asc",
          'source' => key['source'],
        },
      },
    ).that_notifies('Exec[apt_update]')
  }

  it { is_expected.not_to contain_archive('/tmp/opensearch-dashboards.pgp') }
end
