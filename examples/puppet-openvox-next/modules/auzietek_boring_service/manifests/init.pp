class auzietek_boring_service (
  String $motd_message = lookup('auzietek_boring_service::motd_message', String, 'first', 'Auzietek OpenVox lab node'),
) {
  package { 'figlet':
    ensure => installed,
  }

  file { '/etc/motd.d':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  file { '/etc/motd.d/99-auzietek-openvox':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => epp('auzietek_boring_service/motd.epp', { 'motd_message' => $motd_message }),
    require => File['/etc/motd.d'],
  }

  file { '/usr/local/sbin/auzietek-openvox-check':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0755',
    content => "#!/usr/bin/env bash\nset -euo pipefail\ncommand -v figlet >/dev/null\ngrep -q 'Auzietek OpenVox lab node' /etc/motd.d/99-auzietek-openvox\necho 'auzietek-openvox-check: ok'\n",
    require => Package['figlet'],
  }
}
