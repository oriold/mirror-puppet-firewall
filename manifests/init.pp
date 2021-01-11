# Firewall module

class firewall (

  $sockd_internal      = undef,
  $sockd_external      = undef,
  $squid_debug         = undef,
  $squid_cache_size    = '2048',
  $squid_outgoing_ipv4 = undef,
  $squid_outgoing_ipv6 = undef,

) {

  # Other packages
  package { 'dnsmasq' :
    ensure => installed,
  }

  # HTTP proxy
  package { 'squid' :
    ensure => installed,
  }

  service { 'squid' :
    ensure => running,
    enable => true,
    require => File['/var/squid/cache/00'],
  }

  file { '/etc/squid/squid.conf' :
    owner   => root,
    group   => _squid,
    mode    => '0644',
    content => template('firewall/squid.conf.erb'),
    notify  => Service['squid'],
  }

  file { '/var/squid/cache/00' :
    ensure  => directory,
    owner   => _squid,
    group   => _squid,
    mode    => '0750',
    require => [
      Package['squid'],
      File['/etc/squid/squid.conf'],
    ],
  }

  exec { 'create_squid_cache' :
    command => '/usr/local/sbin/squid -z > /dev/null 2>&1',
    creates => '/var/squid/cache/00',
    cwd     => '/root',
  }

  # Socks proxy
  if ( $sockd_internal ) {

    package { 'dante' :
      ensure => installed,
    }

    service { 'sockd' :
      ensure  => running,
      enable  => true,
      require => [
        Package['dante'],
        File['/etc/sockd.conf'],
      ],
    }

    file { '/etc/sockd.conf' :
      owner   => root,
      group   => wheel,
      mode    => '0644',
      content => template('firewall/sockd.conf.erb'),
      notify  => Service['sockd'],
    }

    file { '/etc/monit.d/sockd' :
      owner  => root,
      group  => wheel,
      mode   => '0644',
      source => 'puppet:///modules/firewall/monit.sockd',
      notify => Service['monit'],
    }
  }
  
}
