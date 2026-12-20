# KVM and libvirt

- QEMU system connection.
- Default NAT network with autostart.
- OVMF and software TPM support.
- Dedicated Btrfs subvolume @libvirt.
- Storage mounted at /var/lib/libvirt/images.
- NoCoW enabled for virtual disk storage.
- Local active-session Polkit authorization for nekki.

## Recovery

Create @libvirt at Btrfs top level.
Adapt libvirt-fstab.example to the actual filesystem UUID.
Verify the mount before starting virtual machines.

After restoring an older root snapshot, check that the
persistent libvirt mount is still configured.

VM disks require independent backups.
NoCoW disables data checksums and compression for
files inheriting the attribute.

Review the privileged libvirt authorization before restoring.
IOMMU is intentionally left disabled.

## Pending validation

Cold boot and actual guest installation.
