import { LightningElement, api } from 'lwc';

export default class FlexiPageFieldDisplay extends LightningElement {
    _fieldType;
    @api set fieldType(value) {
        this._fieldType = value;
    }
    get fieldType() {
        return this._fieldType;
    }
    @api value

    get isTextarea() {
        return this.fieldType === 'TEXTAREA';
    }

    get isCurrency() {
        return this.fieldType === 'CURRENCY';
    }

    get isAddress() {
        return this.fieldType === 'ADDRESS';
    }

    get isBoolean() {
        return this.fieldType === 'BOOLEAN';
    }
}