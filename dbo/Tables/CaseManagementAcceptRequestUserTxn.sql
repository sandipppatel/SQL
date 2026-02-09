CREATE TABLE [dbo].[CaseManagementAcceptRequestUserTxn] (
    [AcceptRequestUserTxnID] INT IDENTITY (1, 1) NOT NULL,
    [RequestID]              INT NOT NULL,
    [AcceptedUserID]         INT NOT NULL,
    CONSTRAINT [PK__CaseMana__3E2E531CB94F9B0F] PRIMARY KEY CLUSTERED ([AcceptRequestUserTxnID] ASC),
    CONSTRAINT [FK_CMARU_Request] FOREIGN KEY ([RequestID]) REFERENCES [dbo].[CaseManagementRequest] ([RequestID])
);


GO

