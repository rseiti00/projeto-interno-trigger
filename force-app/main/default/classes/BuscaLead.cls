public with sharing class BuscaLead {
    
    public List<Lead> leads { get; set; } //variable to store queried leads. get e set transformam a variável em uma propriedade acessível externamente.

    public BuscaLead( String status) { //constructor that queries leads based on the given status
        leads = new List<Lead>(); //initialize the list to store queried leads
        String soql = 'SELECT Id, FirstName, LastName, Company, Status FROM Lead WHERE Status = :status'; //build the dynamic SOQL query
        leads = Database.query(soql); //Executa a string como uma consulta real no banco de dados (Dynamic SOQL) e guarda os resultados na sua lista leads

    }

    public void printLeads() {
        for (Lead lead : leads) {
            System.debug('Lead Id: ' + lead.Id);
            System.debug('Lead Name: ' + lead.FirstName + ' ' + lead.LastName);
            System.debug('Lead Company: ' + lead.Company);
            System.debug('Lead Status: ' + lead.Status);
        }
    }
}