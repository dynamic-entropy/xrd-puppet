class profile::xrootd::manager {
  include profile::xrootd::common

  package { 'xrootd-server':
    ensure  => installed,
    require => Class['profile::xrootd::repo'],
  }

  include profile::xrootd::cluster
}
