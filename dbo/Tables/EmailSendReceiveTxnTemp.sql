CREATE TABLE [dbo].[EmailSendReceiveTxnTemp] (
    [EmailSendReceiveTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailReceiveFromSvcID] INT              NULL,
    [EmailToCandidateID]    INT              NULL,
    [EmailStatusID]         INT              NULL,
    [EmailSendRcvTxnDate]   DATETIME         NOT NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_EmailSendReceiveTxnTemp_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL
);


GO

