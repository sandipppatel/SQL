CREATE TABLE [dbo].[CommunityModuleMaster] (
    [CommunityModuleMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [ModuleName]              VARCHAR (50)     NOT NULL,
    [CreatedDate]             DATETIME         DEFAULT (getdate()) NOT NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityModuleMaster] PRIMARY KEY CLUSTERED ([CommunityModuleMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

