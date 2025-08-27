import { LightningElement } from 'lwc';
import enqueueValidationRuleProcessing from '@salesforce/apex/ValidationRule.enqueueValidationRuleProcessing';

export default class ValidationRuleUpsertComponent extends LightningElement {
    objectApiName;

    
    handleObjectNameChange(event) {
        this.objectApiName = event.target.value;
    }

    handleSaveClick() {
        console.log('handleSaveClick');

    // Call Apex method to enqueue the validation rule processing
    let objectName = this.refs.objectNameInput.value;
    console.log('objectName', objectName);
    enqueueValidationRuleProcessing({ objectApiName: objectName })
        .then(result => {
            console.log('Validation rule processing enqueued successfully:', result);
            // Handle success (e.g., show a success message, update UI, etc.)
        })
        .catch(error => {
            console.error('Error enqueuing validation rule processing:', error);
            // Handle error (e.g., show an error message, update UI, etc.)
        });
    }
}