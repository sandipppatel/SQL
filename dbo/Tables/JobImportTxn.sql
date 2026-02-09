CREATE TABLE [dbo].[JobImportTxn] (
    [JobImportTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]  INT              NULL,
    [ImportStatusID] INT              NULL,
    [ActionDatetime] DATETIME         CONSTRAINT [DF_JobImportTxn_ActionDatetime] DEFAULT (getdate()) NULL,
    [ActionTakenBy]  INT              NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobImportTxn] PRIMARY KEY CLUSTERED ([JobImportTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

