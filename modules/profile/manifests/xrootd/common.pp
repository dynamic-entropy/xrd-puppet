class profile::xrootd::common {
  include profile::xrootd::prereq
  include profile::xrootd::repo

  Class['profile::xrootd::prereq'] -> Class['profile::xrootd::repo']
}
