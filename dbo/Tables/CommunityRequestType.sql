CREATE TABLE [dbo].[CommunityRequestType] (
    [CommunityRequestTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [CommunityRequestTypeText] VARCHAR (50)     NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityRequestType] PRIMARY KEY CLUSTERED ([CommunityRequestTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

