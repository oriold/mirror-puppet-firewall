# Firewall module

class firewall () {

  package { 'squid' :
    ensure => present,
  }
  
}
