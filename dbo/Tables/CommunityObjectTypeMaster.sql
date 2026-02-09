CREATE TABLE [dbo].[CommunityObjectTypeMaster] (
    [ObjectTypeID]   INT              IDENTITY (1, 1) NOT NULL,
    [ObjectTypeName] VARCHAR (250)    NOT NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityObjectTypeMaster] PRIMARY KEY CLUSTERED ([ObjectTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

