class profile::xrootd::prereq {
  package { 'epel-release':
    ensure => installed,
  }

  package { ['CERN-CA-certs', 'cern-get-certificate']:
    ensure => installed,
  }

  exec { 'profile_xrootd_enable_crb':
    command => '/usr/bin/dnf config-manager --set-enabled crb',
    path    => ['/usr/bin', '/bin'],
    unless  => '/usr/bin/dnf repolist enabled | /usr/bin/grep -qiE "^crb"',
    require => Package['epel-release'],
  }
}
