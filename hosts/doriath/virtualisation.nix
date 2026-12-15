{...}: {
  imports = [
    ../common/modules/virtualisation/libvirt
    ../common/modules/virtualisation/vfio
    ../common/modules/virtualisation/looking-glass
    ../common/modules/virtualisation/sriov
    ../common/modules/virtualisation/vmshare
  ];

  virtualisation = {
    libvirtd.deviceACL = [
      "/dev/ptmx"
      "/dev/kvm"
      "/dev/kvmfr0"
      "/dev/vfio/vfio"
    ];
    vfio = {
      kernelModules = ["vfio_pci" "vfio_iommu_type1" "vfio" "kvm_intel" "vhost_vsock"];
      initrdModules = ["vfio_pci" "vfio_iommu_type1" "vfio"];
    };
    looking-glass = {
      enable = true;
      kvmfr = {
        enable = true;
        size = 64;
      };
    };
    vmshare.enable = true;
  };

  # libvirt's NAT network turns on ip_forward. Never route between the bank side (enp1s0) and home (wg0);
  # only the VM subnet (virbr0) may be forwarded, which libvirt handles with its own chains.
  networking.firewall.extraCommands = ''
    iptables -I FORWARD -i wg0 -o enp1s0 -j DROP
    iptables -I FORWARD -i enp1s0 -o wg0 -j DROP
  '';
  networking.firewall.extraStopCommands = ''
    iptables -D FORWARD -i wg0 -o enp1s0 -j DROP || true
    iptables -D FORWARD -i enp1s0 -o wg0 -j DROP || true
  '';
}
