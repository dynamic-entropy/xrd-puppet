class profile::monitoring::node_exporter (
  String $textfile_dir = '/var/spool/xrootd/openverify',
) {
  package { 'node-exporter':
    ensure  => installed,
    require => Package['epel-release'],
  }

  file { '/etc/systemd/system/node_exporter.service.d':
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  file { '/etc/systemd/system/node_exporter.service.d/textfile.conf':
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => @("CONF"),
      [Service]
      ExecStart=
      ExecStart=/usr/bin/node_exporter --collector.textfile.directory=${textfile_dir}
      | CONF
    require => [
      Package['node-exporter'],
      File['/etc/systemd/system/node_exporter.service.d'],
    ],
    notify  => Exec['node-exporter-daemon-reload'],
  }

  exec { 'node-exporter-daemon-reload':
    command     => '/bin/systemctl daemon-reload',
    refreshonly => true,
    notify      => Service['node_exporter'],
  }

  service { 'node_exporter':
    ensure  => running,
    enable  => true,
    require => Package['node-exporter'],
  }
}
