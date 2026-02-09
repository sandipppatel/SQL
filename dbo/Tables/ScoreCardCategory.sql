CREATE TABLE [dbo].[ScoreCardCategory] (
    [ScoreCardCategoryID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ClientID]            INT              NOT NULL,
    [SCCategory]          VARCHAR (100)    NOT NULL,
    [SCCDescription]      VARCHAR (MAX)    NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ScoreCardCategory_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScoreCardCategory] PRIMARY KEY CLUSTERED ([ScoreCardCategoryID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ScoreCardCategory_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

