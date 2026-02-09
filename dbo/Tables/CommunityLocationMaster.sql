CREATE TABLE [dbo].[CommunityLocationMaster] (
    [CommunityLocationID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityLocationName] VARCHAR (50)     NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityLocationMaster] PRIMARY KEY CLUSTERED ([CommunityLocationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

