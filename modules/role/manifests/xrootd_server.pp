class role::xrootd_server {
  include profile::xrootd::server
  include profile::monitoring::node_exporter
}
