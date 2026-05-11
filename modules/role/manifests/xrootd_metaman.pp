class role::xrootd_metaman {
  include profile::xrootd::common

  package { 'xrootd-server':
    ensure  => installed,
    require => Class['profile::xrootd::repo'],
  }

  include profile::xrootd::cluster
  include profile::monitoring::node_exporter
}
