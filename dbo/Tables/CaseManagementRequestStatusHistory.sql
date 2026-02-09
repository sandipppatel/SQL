CREATE TABLE [dbo].[CaseManagementRequestStatusHistory] (
    [RequestStatusHistoryID] INT      IDENTITY (1, 1) NOT NULL,
    [RequestID]              INT      NOT NULL,
    [StatusID]               INT      NOT NULL,
    [CreatedBy]              INT      NOT NULL,
    [CreatedOn]              DATETIME CONSTRAINT [DF_RequestStatusHistory_CreatedOn] DEFAULT (getdate()) NOT NULL,
    [TenantTemplateTxnID]    INT      NULL,
    [EmailToCandidateID]     INT      NULL,
    CONSTRAINT [PK_CaseManagementRequestStatusHistory] PRIMARY KEY CLUSTERED ([RequestStatusHistoryID] ASC) WITH (FILLFACTOR = 95, PAD_INDEX = ON),
    CONSTRAINT [FK_Casemanagementrequeststatushistory_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID]),
    CONSTRAINT [FK_Casemanagementrequeststatushistory_TenantTemplateTxn] FOREIGN KEY ([TenantTemplateTxnID]) REFERENCES [dbo].[TenantTemplateTxn] ([TenantTemplateTxnId]),
    CONSTRAINT [FK_CaseManagementTicketCategoryMaster_CaseManagementRequest] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID]),
    CONSTRAINT [FK_RequestStatusHistory_MasterList] FOREIGN KEY ([StatusID]) REFERENCES [dbo].[CaseManagementMasterList] ([MasterListID]),
    CONSTRAINT [FK_RequestStatusHistory_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

