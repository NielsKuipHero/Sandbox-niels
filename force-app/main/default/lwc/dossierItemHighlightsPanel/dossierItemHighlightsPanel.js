import { LightningElement, wire, api } from 'lwc';
import getPlacement from '@salesforce/apex/DossiertemHighlightsPanelController.getPlacement';
import getIconName from '@salesforce/apex/LWCUtils.getIconName';
import Start_date from '@salesforce/label/c.Start_date';
import Expected_end_date from '@salesforce/label/c.Expected_end_date';
import Customer from '@salesforce/label/c.Customer';
import Vendor from '@salesforce/label/c.Vendor';
import Professional from '@salesforce/label/c.Professional';

const labels = {
    startDate: Start_date,
    expectedEndDate: Expected_end_date,
    customer: Customer,
    vendor: Vendor,
    professional: Professional
};

export default class DossierItemHighlightsPanel extends LightningElement {
    @api recordId;
    loading = true;

    placement;
    iconName;

    labels = labels;

    connectedCallback() {
		getIconName({'sobjectApiName': 'Placement__c' })
		.then(response => {
			this.iconName = response;
		})
		.catch(error => {
			console.error(error);
		});
	}

    @wire(getPlacement, { recordId: '$recordId' })
    placementHandler({ error, data }) {
        if (data) {
            this.placement = data;
            this.loading = false;
        } else if (error) {
            console.error('Error: ' + JSON.stringify(error));
            this.loading = false;
        }
    }
}