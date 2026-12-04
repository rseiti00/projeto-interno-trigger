trigger NotifyAccountOwner on Opportunity (after insert) {
    Set<Id> contaIds = new Set<Id>();
    for (Opportunity oportunidade : Trigger.new) {
        if (oportunidade.AccountId != null) {
            contaIds.add(oportunidade.AccountId);
        }
    }

    if (!contaIds.isEmpty()) {
        Map<Id, Account> contas = new Map<Id, Account>([
            SELECT Id, Name, OwnerId FROM Account WHERE Id IN :contaIds WITH SYSTEM_MODE
        ]);
        String urlOrg = URL.getOrgDomainUrl().toExternalForm();
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Opportunity oportunidade : Trigger.new) {
            Account conta = contas.get(oportunidade.AccountId);
            if (conta == null) {
                continue;
            }

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setTargetObjectId(conta.OwnerId);
            email.setSaveAsActivity(false);
            email.setSubject('Nova oportunidade na conta ' + conta.Name);
            email.setPlainTextBody(
                'Uma nova oportunidade foi adicionada a sua conta.\n\n' +
                'Conta: ' + conta.Name + '\n' +
                'Oportunidade: ' + oportunidade.Name + '\n' +
                'Acessar oportunidade: ' + urlOrg + '/' + oportunidade.Id
            );
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}