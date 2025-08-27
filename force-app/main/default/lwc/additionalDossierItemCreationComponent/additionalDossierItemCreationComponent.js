import { LightningElement, api, wire } from 'lwc';
import LightningModal from 'lightning/modal';
import createDossierItem from '@salesforce/apex/AdditionalDossierItemCreationController.createDossierItem';
import getDossierItemDefinitions from '@salesforce/apex/AdditionalDossierItemCreationController.getDossierItemDefinitions';

export default class AdditionalDossierItemCreationComponent extends LightningModal {
	@api placementId;
    dossierItemDefinitions;

    selectedDefinitionId;

	connectedCallback() {
		getDossierItemDefinitions()
        .then(result => {
            console.log('result: ' + JSON.stringify(result));
			this.dossierItemDefinitions = result.map(definition => ({
				label: definition.Name,
				value: definition.Id
			}));
		})
        .catch(error => {
            console.error('Error fetching dossier item definitions:', error);
        });
	}

	handleDefinitionChange(event) {
		this.selectedDefinitionId = event.target.value;
	}

    async handleCreateDossierItem() {
        if (this.selectedDefinitionId) {
            try {
                await createDossierItem({ 
                    placementId: this.placementId, 
                    definitionId: this.selectedDefinitionId 
                });
                // Pass true to indicate successful creation
                this.close('success');
            } catch (error) {
                console.error('Error creating dossier item:', error);
            }
        }
    }

	handleCancel() {
		this.close('cancel');
	}
}