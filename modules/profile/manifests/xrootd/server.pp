class profile::xrootd::server {
  include profile::xrootd::common

  package { 'xrootd-server':
    ensure  => installed,
    require => Class['profile::xrootd::repo'],
  }

  package { 'xrdofs-openverify':
    ensure  => installed,
    require => [Class['profile::xrootd::repo'], Package['xrootd-server']],
  }

  include profile::xrootd::cluster
}
