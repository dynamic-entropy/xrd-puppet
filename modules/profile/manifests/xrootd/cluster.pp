class profile::xrootd::cluster (
  String $instance_name = 'cluster',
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

  file { "/etc/xrootd/xrootd-${instance_name}.cfg":
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => "puppet:///modules/profile/xrootd/cluster/${cert}.cfg",
    require => Package['xrootd-server'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  package { ['xrdofs-openverify', 'xrootd-scitokens']:
    ensure  => installed,
    require => [Class['profile::xrootd::repo'], Package['xrootd-server']],
  }

  # Manage the files explicitly with puppet
  file { '/etc/xrootd/config.d':
    ensure  => directory,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0750',
    require => Package['xrootd-server'],
  }

  # CMS tuning: reduce default 10 s lookup stall to 1 s and set space params.
  file { '/etc/xrootd/config.d/cms.cfg':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => 'puppet:///modules/profile/xrootd/cluster/cms.cfg',
    require => File['/etc/xrootd/config.d'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  # SciTokens authorization and ZTN authentication on every node.
  file { '/etc/xrootd/config.d/auth.cfg':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => 'puppet:///modules/profile/xrootd/cluster/auth.cfg',
    require => [Package['xrootd-scitokens'], File['/etc/xrootd/config.d']],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  file { '/etc/xrootd/scitokens.cfg':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => 'puppet:///modules/profile/xrootd/cluster/scitokens.cfg',
    require => Package['xrootd-scitokens'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  file { '/etc/xrootd/scitokens.authdb':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => 'puppet:///modules/profile/xrootd/cluster/scitokens.authdb',
    require => Package['xrootd-scitokens'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  # HTTP/HTTPS on the xrootd port for every node in the cluster.
  file { '/etc/xrootd/config.d/http.cfg':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => 'puppet:///modules/profile/xrootd/cluster/http.cfg',
    require => File['/etc/xrootd/config.d'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  # Debug tracing (http, scitokens, cms, ofs) on all cluster nodes.
  file { '/etc/xrootd/config.d/trace.cfg':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    source  => 'puppet:///modules/profile/xrootd/cluster/trace.cfg',
    require => File['/etc/xrootd/config.d'],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  # Load the openverify plugin on every node in the cluster.
  file { '/etc/xrootd/config.d/openverify.cfg':
    ensure  => file,
    owner   => 'root',
    group   => 'xrootd',
    mode    => '0640',
    content => "xrootd.fslib ++ libXrdOfsOpenVerify.so\n",
    require => [Package['xrdofs-openverify'], File['/etc/xrootd/config.d']],
    notify  => [Service["cmsd@${instance_name}"], Service["xrootd@${instance_name}"]],
  }

  # SciTokens issuer JWKS served by nginx (location /issuer/ → /var/www/issuer/).
  if $cert == 'xrdmetaman.cern.ch' {
    $nginx_issuer_root = '/var/www/issuer'
    $nginx_issuer_wellknown = "${nginx_issuer_root}/.well-known"

    file { [$nginx_issuer_root, $nginx_issuer_wellknown]:
      ensure => directory,
      owner  => 'nginx',
      group  => 'nginx',
      mode   => '0755',
    }

    file { "${nginx_issuer_wellknown}/openid-configuration":
      ensure  => file,
      owner   => 'nginx',
      group   => 'nginx',
      mode    => '0644',
      source  => 'puppet:///modules/profile/xrootd/cluster/scitokens-issuer/.well-known/openid-configuration',
      require => File[$nginx_issuer_wellknown],
    }

    file { "${nginx_issuer_wellknown}/issuer.jwks":
      ensure  => file,
      owner   => 'nginx',
      group   => 'nginx',
      mode    => '0644',
      source  => 'puppet:///modules/profile/xrootd/cluster/scitokens-issuer/.well-known/issuer.jwks',
      require => File[$nginx_issuer_wellknown],
    }

    file { '/etc/xrootd/scitokens-issuer':
      ensure  => directory,
      owner   => 'root',
      group   => 'xrootd',
      mode    => '0750',
      require => Package['xrootd-scitokens'],
    }

    # issuer_key.pem is not managed by puppet — scp it to
    # /etc/xrootd/scitokens-issuer/issuer_key.pem on metaman manually.

    file { '/etc/xrootd/scitokens-issuer/issuer_pub.pem':
      ensure  => file,
      owner   => 'root',
      group   => 'xrootd',
      mode    => '0640',
      source  => 'puppet:///modules/profile/xrootd/cluster/scitokens-issuer/issuer_pub.pem',
      require => File['/etc/xrootd/scitokens-issuer'],
    }
  }

  # Directory for Prometheus textfile metrics
  file { '/var/spool/xrootd/openverify':
    ensure => directory,
    owner  => 'xrootd',
    group  => 'xrootd',
    mode   => '0755',
  }

  # systemd drop-in
  file { "/etc/systemd/system/xrootd@${instance_name}.service.d":
    ensure => directory,
    owner  => 'root',
    group  => 'root',
    mode   => '0755',
  }

  file { "/etc/systemd/system/xrootd@${instance_name}.service.d/openverify-env.conf":
    ensure  => file,
    owner   => 'root',
    group   => 'root',
    mode    => '0644',
    content => @("CONF"),
      [Service]
      Environment="XRD_OPENVERIFY_METRICS_PATH=/var/spool/xrootd/openverify/${cert}.prom"
      Environment="XRD_OPENVERIFY_METRICS_INSTANCE=${cert}"
      | CONF
    require => File["/etc/systemd/system/xrootd@${instance_name}.service.d"],
    notify  => Exec['openverify-daemon-reload'],
  }

  exec { 'openverify-daemon-reload':
    command     => '/bin/systemctl daemon-reload',
    refreshonly => true,
    notify      => Service["xrootd@${instance_name}"],
  }

  service { "cmsd@${instance_name}":
    ensure  => running,
    enable  => true,
    require => [Package['xrootd-server'], File["/etc/xrootd/xrootd-${instance_name}.cfg"]],
  }

  service { "xrootd@${instance_name}":
    ensure  => running,
    enable  => true,
    require => [
      Service["cmsd@${instance_name}"],
      File["/etc/xrootd/xrootd-${instance_name}.cfg"],
      File['/etc/xrootd/config.d/openverify.cfg'],
      Exec['openverify-daemon-reload'],
    ],
  }
}
