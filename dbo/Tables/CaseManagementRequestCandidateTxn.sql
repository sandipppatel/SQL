CREATE TABLE [dbo].[CaseManagementRequestCandidateTxn] (
    [CandidateRequestTxnID] INT     IDENTITY (1, 1) NOT NULL,
    [DataID]                INT     NULL,
    [RequestID]             INT     NOT NULL,
    [UserTypeID]            TINYINT NOT NULL,
    [CompanyID]             INT     NULL,
    CONSTRAINT [PK__CaseMana__89CAEA80362BCC4C] PRIMARY KEY CLUSTERED ([CandidateRequestTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CaseManagementRequestCandidateTxn_CaseManagementRequest] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID]),
    CONSTRAINT [FK_CaseManagementRequestCandidateTxn_UserTypeMaster] FOREIGN KEY ([UserTypeID]) REFERENCES [dbo].[UserTypeMaster] ([UserTypeID])
);


GO

