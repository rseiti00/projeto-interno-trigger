trigger UpdateLastOpporunityDate on Opportunity (after insert) {
    
    
       Set <Id> contasParaAtualizarIds = new Set<Id>();
    for (SObject registro : Trigger.new) {
     Opportunity oportunidade = (Opportunity) registro;
        contasParaAtualizarIds.add(oportunidade.AccountId);
       }

       List<Account> contasParaAtualizar = new List<Account>();
       for(AggregateResult ar : [SELECT AccountId, MAX(CloseDate) maxCloseDate FROM Opportunity WHERE AccountId IN :contasParaAtualizarIds GROUP BY AccountId]) {
        Account conta = new Account(
            Id = (Id) ar.get('AccountId'),
            Last_Opportunity_Date__c = (Date) ar.get('maxCloseDate')
        );
        contasParaAtualizar.add(conta);
       }
       
           update contasParaAtualizar;
       
    

}