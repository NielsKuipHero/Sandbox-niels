public without sharing class ApprovalHandler {
	public class ApprovalException extends Exception {}

	private static void submitApprovalRequestInner(Id recordId, String comment) {
		Approval.ProcessSubmitRequest approvalReq = new Approval.ProcessSubmitRequest();
		approvalReq.setComments(comment);
		approvalReq.setObjectId(recordId);
		approvalReq.setSubmitterId(UserInfo.getUserId());

		Approval.ProcessResult result = Approval.process(approvalReq);

		if (!result.isSuccess()) {
			String error = 'Could not submit ' + SchemaUtils.getObjectNameFromRecordId(recordId) + ' record with Id ' + recordId + ' for approval on behalf of User with Id ' + UserInfo.getUserId();
			for (Database.Error err: result.getErrors()) {
				error += err + '\n';
			}
			throw new ApprovalException(error);
		}
	}

	private static void submitApprovalRequestInnerBulk(List<Map<String, String>> inputList) {
		List<Approval.ProcessSubmitRequest> approvalReqs = new List<Approval.ProcessSubmitRequest>();

		for(Map<String, String> input : inputList) {
			Approval.ProcessSubmitRequest approvalReq = new Approval.ProcessSubmitRequest();
			approvalReq.setComments(input.get('comment'));
			approvalReq.setObjectId(input.get('recordId'));
			approvalReq.setSubmitterId(UserInfo.getUserId());

			approvalReqs.add(approvalReq);
		}

		List<Approval.ProcessResult> results = Approval.process(approvalReqs);

		for(Approval.ProcessResult result : results) {
			if (!result.isSuccess()) {
				String error = 'Could not submit ' + SchemaUtils.getObjectNameFromRecordId(result.getEntityId()) + ' record with Id ' + result.getEntityId() + ' for approval on behalf of User with Id ' + UserInfo.getUserId();
				
				for (Database.Error err: result.getErrors()) {
					error += err + '\n';
				}

				throw new ApprovalException(error);
			}
		}
	}

	@AuraEnabled
	public static void submitApprovalRequest(Id recordId, String comment) {
		submitApprovalRequestInner(recordId, comment);
	}

	public static void submitApprovalRequest(Id recordId) {
		submitApprovalRequest(recordId, '');
	}

	@AuraEnabled
	public static void submitApprovalRequestBulk(List<Map<String, String>> inputList) {
		System.debug('method reached');
		submitApprovalRequestInnerBulk(inputList);
	}

	public static Map<Id, List<ProcessInstanceWorkitem>> getPendingApprovalRequestsWithTargetIds(Set<Id> recordIds) {
		List<ProcessInstanceWorkitem> piwis = [
			SELECT Id, ActorId, OriginalActorId, ProcessInstance.TargetObjectId, ProcessInstance.ProcessDefinitionId, ProcessInstance.Status, ProcessInstanceId, ProcessInstance.ProcessDefinition.Name, 
			ProcessInstance.ProcessDefinition.DeveloperName, ProcessInstance.SubmittedById
			FROM ProcessInstanceWorkitem 
			WHERE ProcessInstance.TargetObjectId IN :recordIds
		];

		Map<Id, List<ProcessInstanceWorkitem>> piwisByTargetObjectId = new Map<Id, List<ProcessInstanceWorkitem>>();

		for (ProcessInstanceWorkitem piwi: piwis) {
			if (!piwisByTargetObjectId.containsKey(piwi.ProcessInstance.TargetObjectId)) {
				piwisByTargetObjectId.put(piwi.ProcessInstance.TargetObjectId, new List<ProcessInstanceWorkitem>{piwi});
			} else {
				piwisByTargetObjectId.get(piwi.ProcessInstance.TargetObjectId).add(piwi);
			}
		}

		return piwisByTargetObjectId;
	}

	public static List<ProcessInstanceWorkitem> getPendingApprovalRequestsWithTargetId(Id recordId) {
		return [
			SELECT Id, ActorId, OriginalActorId, ProcessInstance.TargetObjectId, ProcessInstance.ProcessDefinitionId, ProcessInstance.Status, ProcessInstanceId, ProcessInstance.ProcessDefinition.Name, 
			ProcessInstance.ProcessDefinition.DeveloperName, ProcessInstance.SubmittedById
			FROM ProcessInstanceWorkitem 
			WHERE ProcessInstance.TargetObjectId = :recordId
		];
	}

	public class ApprovalProcessingWrapper {
		public Id processInstanceWorkItemId;
		public String action;
		public String comment;

		public ApprovalProcessingWrapper(Id processInstanceWorkItemId, String action, String comment) {
			this.processInstanceWorkItemId = processInstanceWorkItemId;
			this.action = action;
			this.comment = comment;
		}

		public ApprovalProcessingWrapper() {}
	}

	public static void processApprovalRequests(List<ApprovalProcessingWrapper> wrappers) {
		Boolean errorsEncountered = false;
		List<Approval.ProcessWorkitemRequest> requests = new List<Approval.ProcessWorkitemRequest>();

		for (ApprovalProcessingWrapper wr: wrappers) {
			Approval.ProcessWorkitemRequest req = new Approval.ProcessWorkitemRequest();
 
			req.setWorkitemId(wr.processInstanceWorkItemId);
			req.setAction(wr.action);
			req.setComments(wr.comment);
			requests.add(req);
		}

		Approval.ProcessResult[] results = Approval.process(requests);

		for (Approval.ProcessResult res: results) {
			if (!res.isSuccess()) {
				errorsEncountered = true;
				String error = 'Could not process approval';
				System.debug(LoggingLevel.ERROR, error);

				for (Database.Error err: res.getErrors()) {
					System.debug(LoggingLevel.ERROR, err);
				}
			}
		}

		if (errorsEncountered) {
			throw new ApprovalException('Could not process approvals, contact your System administrator!');
		}
	}

	public class ApprovalRecordWrapper {
		@InvocableVariable(required=true) public Id recordId;
		@InvocableVariable(required=true) public String action;
		@InvocableVariable public String comment;
	}

	@InvocableMethod(label = 'Approval action' description='Not for lists!' category='Custom Approvals')
	public static void startApprovalActionFromFlow(List<ApprovalRecordWrapper> records) {
		for (ApprovalRecordWrapper r: records) {
			process(r);
		}
	}

	public static void process(ApprovalRecordWrapper w) {
		List<ProcessInstanceWorkItem> piwis = null;
		Id userId = UserInfo.getUserId();

		switch on w.action {
			when 'Removed' {
				// Get piwis with submitted by and target
				piwis = [SELECT Id
				FROM ProcessInstanceWorkitem 
				WHERE ProcessInstance.TargetObjectId = :w.recordId 
				AND ProcessInstance.SubmittedById = :userId];
			}
			when else {
				// Get pending with assignee is rejectedApprovedBy and targetId
				Set<Id> validActorIds = SchemaUtils.getValidActorIds(userId);
				validActorIds.add(userId);

				piwis = [SELECT Id
				FROM ProcessInstanceWorkitem 
				WHERE ProcessInstance.TargetObjectId = :w.recordId 
				AND ActorId IN :validActorIds];

			}
		}

		List<ApprovalProcessingWrapper> wrappers = new List<ApprovalProcessingWrapper>();
		for (ProcessInstanceWorkItem piwi: piwis) {
			ApprovalProcessingWrapper wrapper = new ApprovalProcessingWrapper();
			wrapper.processInstanceWorkItemId = piwi.Id;
			wrapper.action = w.action;
			wrapper.comment = w.comment;

			wrappers.add(wrapper);
		}
		
		processApprovalRequests(wrappers);
	}

	public static void process(List<ApprovalRecordWrapper> wrappers) {
		// TODO: remove loop query (see above)
		for (ApprovalRecordWrapper w: wrappers) {
			process(w);
		}
	}

	public static void approve(Id recordId, String comment) {
		Set<Id> validActorIds = SchemaUtils.getValidActorIds(UserInfo.getUserId());
		List<ProcessInstanceWorkItem> piwis = [SELECT Id
		FROM ProcessInstanceWorkitem 
		WHERE ProcessInstance.TargetObjectId = :recordId
		AND ActorId IN :validActorIds];

		if (piwis.isEmpty()) {
			throw new ApprovalException('No approval requests found for record with Id that user can approve: ' + recordId);
		}

		List<ApprovalProcessingWrapper> wrappers = new List<ApprovalProcessingWrapper>();
		for (ProcessInstanceWorkItem piwi: piwis) {
			ApprovalProcessingWrapper wrapper = new ApprovalProcessingWrapper();
			wrapper.processInstanceWorkItemId = piwi.Id;
			wrapper.action = 'Approve';
			wrapper.comment = comment;

			wrappers.add(wrapper);
		}

		processApprovalRequests(wrappers);
	}

	public static void approve(Id recordId) {
		approve(recordId, '');
	}

	public static void reject(Id recordId, String comment) {
		Set<Id> validActorIds = SchemaUtils.getValidActorIds(UserInfo.getUserId());
		List<ProcessInstanceWorkItem> piwis = [SELECT Id
		FROM ProcessInstanceWorkitem 
		WHERE ProcessInstance.TargetObjectId = :recordId
		AND ActorId IN :validActorIds];

		if (piwis.isEmpty()) {
			throw new ApprovalException('No approval requests found for record with Id that user can reject/approve: ' + recordId);
		}

		List<ApprovalProcessingWrapper> wrappers = new List<ApprovalProcessingWrapper>();
		for (ProcessInstanceWorkItem piwi: piwis) {
			ApprovalProcessingWrapper wrapper = new ApprovalProcessingWrapper();
			wrapper.processInstanceWorkItemId = piwi.Id;
			wrapper.action = 'Reject';
			wrapper.comment = comment;

			wrappers.add(wrapper);
		}

		processApprovalRequests(wrappers);
	}

	public static void reject(Id recordId) {
		reject(recordId, '');
	}

	@AuraEnabled
	public static void recall(Id recordId, String comment) {
		Set<Id> validActorIds = SchemaUtils.getGroupsUserIsPartOf(UserInfo.getUserId());
		validActorIds.add(UserInfo.getUserId());
		List<ProcessInstanceWorkItem> piwis = [SELECT Id
		FROM ProcessInstanceWorkitem
		WHERE ProcessInstance.TargetObjectId = :recordId
		AND ProcessInstance.SubmittedById IN :validActorIds];

		if (piwis.isEmpty()) {
			throw new ApprovalException('No approval requests found for record with Id that user can withdraw: ' + recordId);
		}

		List<ApprovalProcessingWrapper> wrappers = new List<ApprovalProcessingWrapper>();
		for (ProcessInstanceWorkItem piwi: piwis) {
			ApprovalProcessingWrapper wrapper = new ApprovalProcessingWrapper();
			wrapper.processInstanceWorkItemId = piwi.Id;
			wrapper.action = 'Removed';
			wrapper.comment = comment;

			wrappers.add(wrapper);
		}

		processApprovalRequests(wrappers);
	}

	public static void recall(Id recordId) {
		recall(recordId, '');
	}
}