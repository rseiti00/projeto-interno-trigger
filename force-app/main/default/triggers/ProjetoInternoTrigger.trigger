trigger ProjetoInternoTrigger on Projeto_Interno__c (before insert, before update) {
    if (Trigger.isInsert) {
        ProjetoInternoTriggerHandler.antesDeInserir(Trigger.new);
    } else if (Trigger.isUpdate) {
        ProjetoInternoTriggerHandler.antesDeAtualizar(Trigger.new, Trigger.oldMap);
    }
}
