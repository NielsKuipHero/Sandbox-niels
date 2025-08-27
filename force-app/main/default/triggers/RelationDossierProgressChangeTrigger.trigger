trigger RelationDossierProgressChangeTrigger on Relation_dossier_progress_change__e (after insert) {
    RelationDossierProgressTriggerHandler handler = new RelationDossierProgressTriggerHandler(Trigger.new);
    handler.execute();
}