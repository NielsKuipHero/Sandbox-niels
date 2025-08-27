import { LightningElement, api, track } from 'lwc';
import sendDocument from '@salesforce/apex/DocumentService.sendDocument';
import retrieveAndExtractOutput from '@salesforce/apex/DocumentService.retrieveAndExtractOutput';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';

export default class DocumentTextExtract extends LightningElement {
    // input
    @api contentDocId;
    @api endpoint;
    @api modelType;
    @api retries = 15;
    @api initialWaitTime = 5000; // 5 seconds default
    @api waitTimeBetweenRetries = 1500; // 1.5 seconds default
    
    // output
    @api outputJson;

    // spinner
    @track isLoading = false;

    handleButtonClick() {
        console.log('handleButtonClick');
        console.log('contentDocId ' + this.contentDocId);
        this.callFirstMethod();
    }

    @api
    handleGoNext() {
        console.log('goNext');
        const nextNavigationEvent = new FlowNavigationNextEvent();
        this.dispatchEvent(nextNavigationEvent);
    }

    connectedCallback(){
        console.log('connectedCallback');
        console.log('retries: ' + this.retries + ' initialWaitTime: ' + this.initialWaitTime + ' waitTimebetweenretries: ' + this.waitTimeBetweenRetries);
        this.callFirstMethod();
    }

    callFirstMethod() {
        console.log('callFirstMethod');
        this.isLoading = true;
        sendDocument({ contentDocId: this.contentDocId, modelType: this.modelType }) 
            .then(result => {
                if (result !== 'bad response') {
                    this.endpoint = result; 
                    this.delay(this.initialWaitTime)
                        .then(() => {
                            this.callSecondMethodWithRetries(this.retries); 
                        });
                } else {
                    console.log('Invalid response:', result);
                    this.isLoading = false;
                }
            })
            .catch(error => {
                console.error('Error calling first method:', error);
                this.isLoading = false;
            });
    }
    

    callSecondMethodWithRetries(retries) {
        this.callSecondMethod()
            .then(result => {
                if (result === 'retry' && retries > 0) {
                    this.delay(this.waitTimeBetweenRetries)
                        .then(() => {
                            this.callSecondMethodWithRetries(retries - 1);
                        });
                } else if (result === 'bad response') {
                    console.log('Received bad response');
                    this.isLoading = false;
                } else {
                    try {
                        const data = JSON.parse(result);
                        // Assign the data to component variables
                        this.outputJson = JSON.stringify(data.analyzeResult.documents[0].fields);
                        this.isLoading = false;
                        this.handleGoNext();
                    } catch (e) {
                        console.error('Failed to parse JSON response:', e);
                        this.isLoading = false;
                    }
                }
            })
            .catch(error => {
                console.error('Error calling second method:', error);
                this.isLoading = false;
            });
    }

    callSecondMethod() {
        return retrieveAndExtractOutput({ endpoint: this.endpoint, modelType: this.modelType  });
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }
}