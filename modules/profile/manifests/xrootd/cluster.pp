class profile::xrootd::cluster (
  String $instance_name = 'cluster',
  String $data_root       = '/var/spool/xrootd/data',
) {
  $cert = $trusted['certname']

  if !($cert in [
      'xrdmetaman.cern.ch',
      'xrdman-1.cern.ch',
      'xrdman-2.cern.ch',
      'xrdsrv-1.cern.ch',
      'xrdsrv-2.cern.ch',
      'xrdsrv-3.cern.ch',
      'xrdsrv-4.cern.ch',
  ]) {
    fail("profile::xrootd::cluster: no static config for certname ${cert}")
  }

  file { ['/var/spool/xrootd', $data_root]:
    ensure => directory,
    owner  => 'xrootd',
    group  => 'xrootd',
    mode   => '0755',
    before => Service["cmsd@${instance_name}"],
  }

  file { "/etc/xrootd/xrootd-${instance_name}.cfg":
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => "puppet:///modules/profile/xrootd/cluster/${cert}.cfg",
    require => Package['xrootd-server'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  package { 'xrdofs-openverify':
    ensure  => installed,
    require => [Class['profile::xrootd::repo'], Package['xrootd-server']],
  }

  service { "cmsd@${instance_name}":
    ensure  => running,
    enable  => true,
    require => [Package['xrootd-server'], File["/etc/xrootd/xrootd-${instance_name}.cfg"]],
  }

  service { "xrootd@${instance_name}":
    ensure  => running,
    enable  => true,
    require => [Service["cmsd@${instance_name}"], File["/etc/xrootd/xrootd-${instance_name}.cfg"]],
  }
}
