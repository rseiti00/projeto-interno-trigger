trigger OpportunityTrigger on Opportunity (after insert) {
    ExerciciosTrigger.atualizarDataUltimaOportunidade(Trigger.new);
}