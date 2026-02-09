CREATE TABLE [dbo].[InterviewTXN] (
    [InterviewTXNID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MultipleSelectionID] INT              NOT NULL,
    [InterviewID]         INT              NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_InterviewTXN_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InterviewTXN] PRIMARY KEY CLUSTERED ([InterviewTXNID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_InterviewTXN_InterviewMaster] FOREIGN KEY ([InterviewID]) REFERENCES [dbo].[InterviewMaster] ([InterviewID]),
    CONSTRAINT [FK_InterviewTXN_MultipleSelection] FOREIGN KEY ([MultipleSelectionID]) REFERENCES [dbo].[MultipleSelection] ([MultipleSelectionID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_MultipleSelectionID]
    ON [dbo].[InterviewTXN]([MultipleSelectionID] ASC)
    INCLUDE([InterviewID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_InterviewID]
    ON [dbo].[InterviewTXN]([InterviewID] ASC)
    INCLUDE([MultipleSelectionID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

