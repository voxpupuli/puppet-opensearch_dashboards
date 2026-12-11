# frozen_string_literal: true

shared_examples 'repository_redhat' do |parameter|
  it {
    is_expected.to contain_class('opensearch_dashboards::repository::redhat')
  }

  baseurl = if parameter['version'] == :undef
              if parameter['repository_location'] == :undef
                'https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/2.x/yum'
              else
                parameter['repository_location']
              end
            elsif parameter['repository_location'] == :undef
              "https://artifacts.opensearch.org/releases/bundle/opensearch-dashboards/#{parameter['version'][0]}.x/yum"
            else
              parameter['repository_location']
            end

  key = expected_repository_key(parameter)
  key_path = "/etc/pki/rpm-gpg/RPM-GPG-KEY-opensearch-dashboards-#{key['major']}"

  if key['custom']
    it { is_expected.not_to contain_file(key_path) }
  else
    it {
      is_expected.to contain_file(key_path).with(
        {
          'ensure' => parameter['repository_ensure'],
          'source' => key['source'],
          'owner'  => 'root',
          'group'  => 'root',
          'mode'   => '0644',
        },
      ).that_comes_before('Yumrepo[opensearch-dashboards]')
    }
  end

  it {
    is_expected.to contain_yumrepo('opensearch-dashboards').with(
      {
        'ensure'        => parameter['repository_ensure'],
        'baseurl'       => baseurl,
        'repo_gpgcheck' => '1',
        'gpgcheck'      => '1',
        'gpgkey'        => key['custom'] || "file://#{key_path}",
      },
    )
  }
end
