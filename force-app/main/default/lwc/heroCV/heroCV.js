import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
// import getRelevantEmail from '@salesforce/apex/CVController.getCandidateEmail';

export default class HeroCV extends NavigationMixin(LightningElement) {
	@api recordId;

	// Get mail adress from class CVController
	// @wire(getRelevantEmail, { candidateId: '$recordId' })
	// 	mailData

	// candidateId = 'a0AAZ000003YCcz2AG';
	
	navigateToHeroCVVFPage(event) {
		event.preventDefault();

		let preset_url = '/apex/HeroCV?tic_id=' + this.recordId;
		// let preset_url = '/apex/HeroCV?mail=' + this.mailData.data[0].cxsrec__E_mail_address__c;

		// Call VF page with the appropriate email address
		this[NavigationMixin.GenerateUrl]({
			type: 'standard__webPage',
			attributes: {
				// url: '/apex/HeroCV?mail=' + this.mailData.data[0].cxsrec__E_mail_address__c
				url: preset_url
			}
		})
		.then(generatedUrl => {
			window.open(preset_url);
			// window.open(generatedUrl);
		});
	}

	navigateToHeroCVDefensieVFPage(event) {
		event.preventDefault();

		let preset_url = '/apex/HeroDefensieCV?tic_id=' + this.recordId;
		// let preset_url = '/apex/HeroCV?mail=' + this.mailData.data[0].cxsrec__E_mail_address__c;

		// Call VF page with the appropriate email address
		this[NavigationMixin.GenerateUrl]({
			type: 'standard__webPage',
			attributes: {
				// url: '/apex/HeroCV?mail=' + this.mailData.data[0].cxsrec__E_mail_address__c
				url: preset_url
			}
		})
		.then(generatedUrl => {
			window.open(preset_url);
			// window.open(generatedUrl);
		});
	}
}