public with sharing class BigOpportunities {

    public list<Opportunity> bigOpportunities { get; set; }
    
    public BigOpportunities() {
        bigOpportunities = [SELECT Id, Name, Amount FROM Opportunity WHERE Amount > 100000];
    }

    public void printOpportunities() {
        for (Opportunity opp : bigOpportunities) {
            System.debug(
                'A oportunidade ' + opp.Name + ' tem o valor ' + opp.Amount
            );
        }
    }
}