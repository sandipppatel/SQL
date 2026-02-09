CREATE TABLE [dbo].[CandidateCRA] (
    [CRAID]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [SelectionID] INT              NOT NULL,
    [FileContent] VARCHAR (MAX)    NOT NULL,
    [CompanyID]   TINYINT          CONSTRAINT [DF_CandidateCRA_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCRA] PRIMARY KEY CLUSTERED ([CRAID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateCRA_Selection] FOREIGN KEY ([SelectionID]) REFERENCES [dbo].[Selection] ([SelectionID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_SelectionID]
    ON [dbo].[CandidateCRA]([SelectionID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

