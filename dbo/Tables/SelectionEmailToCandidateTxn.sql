CREATE TABLE [dbo].[SelectionEmailToCandidateTxn] (
    [SelectionEmailToCandidateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailToCandidateID]             INT              NOT NULL,
    [SelectionID]                    INT              NOT NULL,
    [CRAStatus]                      INT              NULL,
    [CreatedDate]                    DATETIME         DEFAULT (getdate()) NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL
);


GO

