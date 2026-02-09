CREATE TABLE [dbo].[AnotherUserFileTXN] (
    [AnotherUserFileTXNID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FeedbackByAnotherUserID] INT              NOT NULL,
    [FeedbackFileTxnID]       INT              NOT NULL,
    [CompanyID]               TINYINT          CONSTRAINT [DF_AnotherUserFileTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_AnotherUserFileTXN] PRIMARY KEY CLUSTERED ([AnotherUserFileTXNID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

