{...}: {
  imports = [
    ../common/modules/work
  ];

  modules.work = {
    addTeams = true;
    noroot = false;
    trustBankCA = true;
    ntlm.enable = true;
  };
}
