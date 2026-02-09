CREATE TABLE [dbo].[SubmissionTXN] (
    [SubmissionTXNID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [SubmissionID]        INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_SubmissionTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubmissionTXN] PRIMARY KEY CLUSTERED ([SubmissionTXNID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_SubmissionTXN_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID]),
    CONSTRAINT [FK_SubmissionTXN_SubmissionMaster] FOREIGN KEY ([SubmissionID]) REFERENCES [dbo].[SubmissionMaster] ([SubmissionID])
);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionTXN_MultipleSelectionID]
    ON [dbo].[SubmissionTXN]([MultipleSelectionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_SubmissionTXN_SubmissionID]
    ON [dbo].[SubmissionTXN]([SubmissionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

