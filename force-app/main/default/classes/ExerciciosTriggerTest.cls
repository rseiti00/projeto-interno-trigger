@IsTest
private class ExerciciosTriggerTest {
    @IsTest
    static void atualizaContasEmLote() {
        List<Account> contas = new List<Account>{
            new Account(Name = 'Conta A'),
            new Account(Name = 'Conta B'),
            new Account(Name = 'Conta sem oportunidade')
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
        Test.stopTest();

        Map<Id, Datetime> datasPorConta = new Map<Id, Datetime>();
        for (Opportunity oportunidade : [
            SELECT AccountId, CreatedDate FROM Opportunity WHERE Id IN :oportunidades
        ]) {
            Datetime dataAnterior = datasPorConta.get(oportunidade.AccountId);
            if (dataAnterior == null || oportunidade.CreatedDate > dataAnterior) {
                datasPorConta.put(oportunidade.AccountId, oportunidade.CreatedDate);
            }
        }

        for (Account conta : [
            SELECT Last_Opportunity_Date__c FROM Account WHERE Id IN :contas WITH SYSTEM_MODE
        ]) {
            System.assertEquals(datasPorConta.get(conta.Id), conta.Last_Opportunity_Date__c);
        }
    }

    @IsTest
    static void substituiDataAnterior() {
        Account conta = new Account(
            Name = 'Conta existente',
            Last_Opportunity_Date__c = System.now().addDays(-1)
        );
        insert as system conta;

        Opportunity oportunidade = new Opportunity(
            Name = 'Nova oportunidade',
            AccountId = conta.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today()
        );

        Test.startTest();
        insert oportunidade;
        Test.stopTest();

        conta = [SELECT Last_Opportunity_Date__c FROM Account WHERE Id = :conta.Id WITH SYSTEM_MODE];
        oportunidade = [SELECT CreatedDate FROM Opportunity WHERE Id = :oportunidade.Id];
        System.assertEquals(oportunidade.CreatedDate, conta.Last_Opportunity_Date__c);
    }

    @IsTest
    static void permiteOportunidadeSemConta() {
        Opportunity oportunidade = new Opportunity(
            Name = 'Sem conta',
            StageName = 'Prospecting',
            CloseDate = Date.today()
        );

        Test.startTest();
        insert oportunidade;
        Test.stopTest();

        System.assertNotEquals(null, oportunidade.Id);
    }
}