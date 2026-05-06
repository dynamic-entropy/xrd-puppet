node 'xrdmetaman.cern.ch' {
  include role::puppet_server
}

node /^xrdman-[12]\.cern\.ch$/ {
  include role::xrootd_manager
}

node /^xrdsrv-[1-4]\.cern\.ch$/ {
  include role::xrootd_server
}