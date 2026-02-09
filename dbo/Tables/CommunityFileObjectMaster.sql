CREATE TABLE [dbo].[CommunityFileObjectMaster] (
    [CommunityFileObjectID] INT              IDENTITY (1, 1) NOT NULL,
    [ObjectTypeID]          INT              NOT NULL,
    [ObjectFileName]        VARCHAR (250)    NULL,
    [ObjectFileType]        VARCHAR (250)    NULL,
    [ObjectFileExtension]   VARCHAR (250)    NULL,
    [ObjectFileContent]     VARBINARY (MAX)  NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityFileObjectMaster] PRIMARY KEY CLUSTERED ([CommunityFileObjectID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityFileObjectMaster_CommunityObjectTypeMaster] FOREIGN KEY ([ObjectTypeID]) REFERENCES [dbo].[CommunityObjectTypeMaster] ([ObjectTypeID])
);


GO

