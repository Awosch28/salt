nfs-common:
  pkg.installed

/mnt/photos:
  mount.mounted:
    - device: 10.0.0.20:/tank/photos
    - fstype: nfs
    - opts: rw,hard
    - persist: True