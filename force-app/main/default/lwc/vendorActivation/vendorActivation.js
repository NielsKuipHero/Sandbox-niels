import { LightningElement, api } from "lwc";
import activateVendor from '@salesforce/apex/VendorActivationController.activateVendor';

export default class HeadlessSimple extends LightningElement {
	@api recordId;
	
	@api invoke() {
	activateVendor({ vendorId: this.recordId })
		.then(() => {
			console.log("Started vendor activation");
		})
		.catch((error) => {
			console.error("Error activating vendor", error);
		});
	}
}