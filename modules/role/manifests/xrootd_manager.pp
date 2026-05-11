class role::xrootd_manager {
  include profile::xrootd::manager
  include profile::monitoring::node_exporter
}
