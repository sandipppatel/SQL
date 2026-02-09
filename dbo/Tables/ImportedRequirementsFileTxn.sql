CREATE TABLE [dbo].[ImportedRequirementsFileTxn] (
    [ImportedRequirementsFileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ImportedRequirementsFileID]    INT              NOT NULL,
    [IsComplete]                    BIT              DEFAULT ((0)) NULL,
    [CreatedDate]                   DATETIME         NOT NULL,
    [CreatedBy]                     INT              NOT NULL,
    [CompletedDate]                 DATETIME         NULL,
    [CompletedBy]                   INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PKImportedRequirementsFileTxn] PRIMARY KEY CLUSTERED ([ImportedRequirementsFileTxnID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ImportedRequirementsFileTxn_ImportedRequirementsFile] FOREIGN KEY ([ImportedRequirementsFileID]) REFERENCES [dbo].[ImportedRequirementsFile] ([ImportedRequirementsFileID])
);


GO

