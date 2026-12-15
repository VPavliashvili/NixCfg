{...}: {
  imports = [
    ../common/modules/work
  ];

  modules.work = {
    addTeams = true;
    addRemmina = true;
    noroot = false;
    trustBankCA = true;
    ntlm.enable = true;
  };
}
