node 'client190' {
  file { '/root/test.yml':
    ensure => file,
    owner  => 'root',
    group  => 'root',
    mode   => '0644',
    source => 'puppet:///modules/demo/test.yml',
  }

  package { 'httpd':
    ensure => installed,
  }
}
