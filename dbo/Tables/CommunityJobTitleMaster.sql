CREATE TABLE [dbo].[CommunityJobTitleMaster] (
    [CommunityJobTitleID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityJobTitleName] VARCHAR (50)     NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityJobTitleMaster] PRIMARY KEY CLUSTERED ([CommunityJobTitleID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

