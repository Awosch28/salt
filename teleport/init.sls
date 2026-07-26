{% set teleport = salt['pillar.get']('teleport', {}) %}
{% set version = teleport.get('version', '25.0.0') %}
{% set repo_channel = 'stable/v' + version.split('.')[0] %}
{% set codename = grains.get('lsb_distrib_codename', 'jammy') %}

teleport-archive-keyring:
  file.managed:
    - name: /usr/share/keyrings/teleport-archive-keyring.gpg
    - source: https://apt.releases.teleport.dev/gpg
    - makedirs: True

teleport-apt-repo:
  pkgrepo.managed:
    - humanname: Teleport APT repository
    - name: deb [signed-by=/usr/share/keyrings/teleport-archive-keyring.gpg] https://apt.releases.teleport.dev/ubuntu {{ codename }} {{ repo_channel }}
    - file: /etc/apt/sources.list.d/teleport.list
    - key_url: https://apt.releases.teleport.dev/gpg
    - refresh: True
    - require:
      - file: teleport-archive-keyring

teleport-package:
  pkg.installed:
    - name: teleport
    - require:
      - pkgrepo: teleport-apt-repo

/etc/teleport.yaml:
  file.managed:
    - user: root
    - group: root
    - mode: 600
    - contents: |
        auth_token: {{ teleport.get('auth_token', 'YOUR_NODE_TOKEN_HERE') }}
        auth_servers:
          - {{ teleport.get('auth_server', 'teleport.example.com:3025') }}
        proxy_server: {{ teleport.get('proxy_server', 'teleport.example.com:3080') }}
        node_name: {{ grains['id'] }}
        ssh_service:
          enabled: true
    - require:
      - pkg: teleport-package

teleport-service:
  service.running:
    - name: teleport
    - enable: True
    - watch:
      - file: /etc/teleport.yaml
    - require:
      - pkg: teleport-package