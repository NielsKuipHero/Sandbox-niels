import { LightningElement, api, track } from 'lwc';

export default class FlowModal extends LightningElement {
		// Public properties to be passed in by the parent component
		@api flowApiName;
		@api flowInputVariables;
		@api finishBehavior = 'NONE';

		// Controls modal visibility
		isModalOpen = true;

		// Close modal method triggered by the close button or flow completion
		closeModal() {
				this.isModalOpen = false;
				// Dispatch a close event that the parent can listen to
				this.dispatchEvent(new CustomEvent('close'));
		}
		
		connectedCallback() {
			console.log('flowApiName', this.flowApiName);
			console.log('flowInputVariables', JSON.stringify(this.flowInputVariables, null, 2));
			console.log('finishBehavior', this.finishBehavior);
		}

		// // Handler for flow status change event
		// handleStatusChange(event) {
		//     // Close the modal when the flow has finished
		//     if (event.detail.status === 'FINISHED' || event.detail.status === 'FINISHED_SCREEN') {
		//         this.dispatchEvent(new CustomEvent('statuschange', {
		//             detail: event.detail
		//         }));

		//         this.closeModal();
		//     }
		// }

		// myComponent.js
	handleStatusChange(event) {
		if (event.detail.status === "FINISHED") {
			const outputVariables = event.detail.outputVariables;
			
			for (let i = 0; i < outputVariables.length; i++) {
				const outputVar = outputVariables[i];

				if (outputVar.name == "Recall_Status") {
					const status = outputVar.value;
					console.log('recallStatus', status);

					this.dispatchEvent(new CustomEvent('statuschange', {
						detail: status
					}));
				}
			}
		}
	}

}