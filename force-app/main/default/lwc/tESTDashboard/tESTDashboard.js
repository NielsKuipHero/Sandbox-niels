import { LightningElement, wire } from 'lwc';
import getSessionId from '@salesforce/apex/TESTDashboard.getSessionId';

export default class TESTDashboard extends LightningElement {

	@wire(getSessionId)
	sessionId;

	connectedCallback() {
		getSessionId().then(result => {
			console.log('sessionId', result);
		});
	}
}