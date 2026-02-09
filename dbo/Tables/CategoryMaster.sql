CREATE TABLE [dbo].[CategoryMaster] (
    [CategoryID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CategoryName]      VARCHAR (100)    NOT NULL,
    [CompanyID]         TINYINT          CONSTRAINT [DF_CategoryMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [CategoryShortName] VARCHAR (100)    NULL,
    [ClubID]            INT              NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    [CategoryGroupID]   INT              NULL,
    [Icon]              VARCHAR (MAX)    NULL,
    CONSTRAINT [PK_CategoryMaster] PRIMARY KEY CLUSTERED ([CategoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CategoryMaster_ClubMaster] FOREIGN KEY ([ClubID]) REFERENCES [dbo].[ClubMaster] ([ClubID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_CategoryMaster_CategoryID]
    ON [dbo].[CategoryMaster]([CategoryID] DESC)
    INCLUDE([CategoryName]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

