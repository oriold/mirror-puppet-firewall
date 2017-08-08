# Firewall module

class firewall (

  $squid_debug         = undef,
  $squid_cache_size    = '2048',
  $squid_outgoing_ipv4 = undef,
  $squid_outgoing_ipv6 = undef,

) {

  package { 'squid' :
    ensure => present,
  }

  service { 'squid' :
    ensure => running,
  }

  file { '/etc/squid/squid.conf' :
    owner   => root,
    group   => _squid,
    mode    => '0644',
    content => template('firewall/squid.conf.erb'),
    notify  => Service['squid'],
  }
  
}
