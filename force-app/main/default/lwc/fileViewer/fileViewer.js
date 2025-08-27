import { LightningElement, api } from 'lwc';
import { generateUrl } from "lightning/fileDownload";
import No_preview from '@salesforce/label/c.No_preview';
import PDFJS_VIEWER from '@salesforce/resourceUrl/pdfjs_internal';

const labels = {
    noPreview: No_preview
};

export default class FileViewer extends LightningElement {
    pdfData = null;
    fileType = null;
    
    isLoaded = false;
    isPdf = false;
    isPreviewable = false;
    isImage = false;
    imageUrl = null;
    pdfData = null;
    downloadUrl = null;
    contentDocumentId = null;
    orgUrl = null;

    _file;

    labels = labels;

    @api
    get file() {
        return _fileString;
    }
    set file(data) {
        this.fileType = data.fileType;
        if (this.fileType == 'application/pdf') {
            this.isPreviewable = true;
            this.isPdf = true;
            this.pdfData = data.fileString;
        } else if (this.fileType == 'image/jpeg' || this.fileType == 'image/jpg' || this.fileType == 'image/png') {
            this.isPreviewable = true;
            this.isImage = true;
            let blob = this.base64ToBlob(data.fileString, data.fileType);
            this.imageUrl = URL.createObjectURL(blob);
        } else {
            this.isPreviewable = false;
            this.downloadUrl = generateUrl(data.contentDocumentId);
        }

        this.isLoaded = true;
    }

    loadPdf(event){
        this.refs.pdfFrame.contentWindow.postMessage(this.pdfData,'*');	
    }

    base64ToBlob(b64Data, contentType, sliceSize = 512) {
        const byteCharacters = atob(b64Data);
        const byteArrays = [];

        for (let offset = 0; offset < byteCharacters.length; offset += sliceSize) {
            const slice = byteCharacters.slice(offset, offset + sliceSize);
            const byteNumbers = new Array(slice.length);
            
            for (let i = 0; i < slice.length; i++) {
                byteNumbers[i] = slice.charCodeAt(i);
            }

            const byteArray = new Uint8Array(byteNumbers);
            byteArrays.push(byteArray);
        }
            
        const blob = new Blob(byteArrays, {type: contentType});
        return blob;
    }

    get pdfViewerUrl() {
        return `${PDFJS_VIEWER}/web/viewer.html`;
    }
}