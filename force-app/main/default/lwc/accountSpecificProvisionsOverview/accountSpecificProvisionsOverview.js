import { LightningElement, api } from 'lwc';

export default class AccountSpecificProvisionsOverview extends LightningElement {
    @api recordId;
    layoutName = 'Account_specific_provisions_overview';

    mode = 'view';

    handleSave(event) {
        console.log('handle save in accountSpecificProvisions');
    }
}