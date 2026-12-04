@IsTest
private class NotificarProprietarioContaTest {
    @IsTest
    static void enviaEmailsEmLoteParaProprietarioDaConta() {
        List<Account> contas = new List<Account>{
            new Account(Name = 'Conta A'),
            new Account(Name = 'Conta B')
        };
        insert contas;

        List<Opportunity> oportunidades = new List<Opportunity>();
        for (Integer indice = 0; indice < 200; indice++) {
            oportunidades.add(new Opportunity(
                Name = 'Oportunidade ' + indice,
                AccountId = contas[Math.mod(indice, 2)].Id,
                StageName = 'Prospecting',
                CloseDate = Date.today()
            ));
        }

        Test.startTest();
        insert oportunidades;
        System.assertEquals(1, Limits.getEmailInvocations());
        Test.stopTest();
    }

    @IsTest
    static void naoEnviaEmailAoAtualizarOportunidade() {
        Account conta = new Account(Name = 'Conta existente');
        insert conta;

        Opportunity oportunidade = new Opportunity(
            Name = 'Oportunidade existente',
            AccountId = conta.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today()
        );
        insert oportunidade;

        Test.startTest();
        oportunidade.Name = 'Oportunidade atualizada';
        update oportunidade;
        System.assertEquals(0, Limits.getEmailInvocations());
        Test.stopTest();
    }
}