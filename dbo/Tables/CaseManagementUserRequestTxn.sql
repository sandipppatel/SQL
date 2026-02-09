CREATE TABLE [dbo].[CaseManagementUserRequestTxn] (
    [UserRequestTxnID] INT IDENTITY (1, 1) NOT NULL,
    [RequestID]        INT NOT NULL,
    [UserID]           INT NULL,
    [ClientID]         INT NULL,
    CONSTRAINT [PK_CaseManagementUserRequestTxn] PRIMARY KEY CLUSTERED ([UserRequestTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

