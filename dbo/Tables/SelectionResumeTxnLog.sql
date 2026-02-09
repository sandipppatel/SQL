CREATE TABLE [dbo].[SelectionResumeTxnLog] (
    [SelectionResumeTxnLogID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionResumeTxnID]    INT              NULL,
    [SelectionID]             INT              NULL,
    [ResumeID]                INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SelectionResumeTxnLogID] PRIMARY KEY CLUSTERED ([SelectionResumeTxnLogID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

