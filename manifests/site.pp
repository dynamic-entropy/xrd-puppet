node default {}

node 'xrdmetaman.cern.ch' {
  include role::xrootd_metaman
}

node /^xrdman-[12]\.cern\.ch$/ {
  include role::xrootd_manager
}

node /^xrdsrv-[1-4]\.cern\.ch$/ {
  include role::xrootd_server
}