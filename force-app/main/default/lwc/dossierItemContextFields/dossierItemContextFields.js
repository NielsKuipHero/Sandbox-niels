import { LightningElement, api, wire } from 'lwc';
import getDefinitionName from '@salesforce/apex/DossierItemContextController.getDefinitionName';

export default class DossierItemContextFields extends LightningElement {
    @api dossierItemId;
    get recordIdsByRelationshipToBaseObject() {
        return this._recordIdsByRelationshipToBaseObject;
    }
    set recordIdsByRelationshipToBaseObject(value) {
        this._recordIdsByRelationshipToBaseObject = value;
    }

    objectApiName = 'Dossier_item__c';
    layoutName = 'Dossier_item_context_fields';

    @api
    get placementId() {
        return this._placementId;
    }
    set placementId(value) {
        if (value) {
            this.recordIdsByRelationshipToBaseObject = {
                'Dossier__r.NPlacement__c': value
            };
        }
        this._placementId = value;
    }
    mode = 'default';

    @wire(getDefinitionName, {dossierItemId: '$dossierItemId'}) 
    wiredDefinitionName({data, error}) {
        if (data) {
            this.definitionName = data;
        } else if (error) {
            console.error('Error fetching definition name:', error);
        }
    } 
}