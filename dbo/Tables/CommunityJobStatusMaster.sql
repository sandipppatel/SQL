CREATE TABLE [dbo].[CommunityJobStatusMaster] (
    [JobStatusID]   INT              IDENTITY (1, 1) NOT NULL,
    [JobStatusText] VARCHAR (50)     NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityJobStatusMaster] PRIMARY KEY CLUSTERED ([JobStatusID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

