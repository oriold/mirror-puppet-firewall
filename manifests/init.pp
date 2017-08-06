# Firewall module

class firewall {

  package { 'squid' :
    ensure => present,
  }

  service { 'squid' :
    ensure => running,
  }

  file { '/etc/squid/squid.conf' :
    owner  => root,
    group  => _squid,
    mode   => '0644',
    source => 'puppet:///modules/firewall/squid.conf',
    notify => Service['squid'],
  }
  
}
