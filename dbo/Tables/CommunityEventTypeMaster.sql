CREATE TABLE [dbo].[CommunityEventTypeMaster] (
    [Id]     INT              NOT NULL,
    [Name]   NVARCHAR (50)    NOT NULL,
    [LinkID] UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventTypeMaster] PRIMARY KEY CLUSTERED ([Id] ASC) WITH (FILLFACTOR = 90)
);


GO

