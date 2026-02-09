CREATE TABLE [dbo].[CommunityEventStatusMaster] (
    [EventStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [EventStatusText] VARCHAR (50)     NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventStatusMaster] PRIMARY KEY CLUSTERED ([EventStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

