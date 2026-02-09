CREATE TABLE [dbo].[SelectionUserLogTxnLog] (
    [SelectionUserLogTxnLogID] INT              IDENTITY (1, 1) NOT NULL,
    [SelectionUserLogTxnID]    INT              NULL,
    [SelectionID]              INT              NULL,
    [UserID]                   INT              NULL,
    [ActionID]                 TINYINT          NULL,
    [HiringStatusID]           TINYINT          NULL,
    [ActionTakenDate]          DATETIME         NULL,
    [CompanyID]                TINYINT          NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SelectionUserLogTxnLog] PRIMARY KEY CLUSTERED ([SelectionUserLogTxnLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

