class profile::xrootd::repo {
  $maj = $facts['os']['release']['major']
  $arch = $facts['os']['architecture']

  yumrepo { 'xrootd-stable':
    ensure          => present,
    descr           => "XRootD stable (EL ${maj})",
    baseurl         => "https://xrootd.web.cern.ch/repo/stable/el${maj}/${arch}",
    gpgcheck        => true,
    repo_gpgcheck   => true,
    gpgkey          => 'https://xrootd.web.cern.ch/repo/RPM-GPG-KEY.txt',
    enabled         => true,
    priority        => 10,
    metadata_expire => '7d',
  }
}
