public with sharing class BuscaConta {
    public List<Account> contas { get; set; }

    public BuscaConta() {
        contas = [SELECT Id, Name FROM Account];
    }

    public void printContas() {
        for (Account conta : contas) {
            System.debug(conta.Name);
        }
    }
    
}