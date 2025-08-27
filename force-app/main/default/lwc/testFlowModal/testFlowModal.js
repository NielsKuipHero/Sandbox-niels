import { LightningElement, track } from 'lwc';

export default class TestFlowModal extends LightningElement {
    @track isFlowModalOpen = false;

    // Example input variables for the flow (adjust as needed)
    flowInputVars = [
        {
            name: 'recordId',
            type: 'String',
            value: 'a5TAW00000DqPnh2AF'
        }
    ];

    // Method to open the flow modal
    openFlowModal() {
        this.isFlowModalOpen = true;
    }
}