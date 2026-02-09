CREATE TABLE [dbo].[ReleaseNotes] (
    [ReleaseID]     INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Description]   VARCHAR (MAX)    NOT NULL,
    [ReleaseDates]  DATETIME         NOT NULL,
    [ReleaseType]   INT              CONSTRAINT [DF_ReleaseNotes_Type] DEFAULT ((1)) NOT NULL,
    [CompanyID]     TINYINT          CONSTRAINT [DF_ReleaseNotes_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [VersionNumber] VARCHAR (50)     NULL,
    [UserID]        INT              NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ReleaseNotes] PRIMARY KEY CLUSTERED ([ReleaseID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'1 - Current release, 2 - Upcoming release, 3 - Completed and upload in live, 4 - Pending', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'ReleaseNotes', @level2type = N'COLUMN', @level2name = N'ReleaseType';


GO

