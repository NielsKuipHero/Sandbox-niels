import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import USER_ID from '@salesforce/user/Id';
import hasPlacementsForUpsell from '@salesforce/apex/UpsellingFlowPortalController.hasPlacementsForUpsell';

export default class portalUpsellingFlow extends LightningElement {
    userId = USER_ID;
    showFlow = false;
    wiredPlacementsResult;

    @wire(hasPlacementsForUpsell, { userId: '$userId' })
    wiredPlacements(result) {
        this.wiredPlacementsResult = result;
        const { error, data } = result;
        console.log('data', data);
        console.log('error', error);
        console.log('userId', this.userId);
        if (data) {
            this.showFlow = data;
        } else {
            this.showFlow = false;
        }
    }

    handleFlowStatusChange(event) {
        if (event.detail.status === 'FINISHED') {
            // Refresh the component by calling the wire adapter again
            refreshApex(this.wiredPlacementsResult);
        }
    }
}