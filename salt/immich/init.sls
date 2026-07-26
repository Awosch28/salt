/opt/immich:
  file.directory:
    - makedirs: True

/opt/immich/docker-compose.yml:
  file.managed:
    - source: salt://immich/docker-compose.yml

immich-up:
  cmd.run:
    - cwd: /opt/immich
    - name: docker compose up -d
    - require:
      - file: /opt/immich/docker-compose.yml
      - mount: /mnt/photos