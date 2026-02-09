CREATE TABLE [dbo].[CommunityGroupConfiguration] (
    [CommunityGroupConfigurationID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityGroupID]              INT              NOT NULL,
    [GroupIcon]                     VARBINARY (MAX)  NULL,
    [GroupTag]                      VARCHAR (1000)   NULL,
    [GroupImage]                    VARBINARY (MAX)  NULL,
    [MaxMember]                     INT              NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [FileName]                      VARCHAR (300)    NULL,
    [FileExtension]                 VARCHAR (10)     NULL,
    [FileType]                      VARCHAR (255)    NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityGroupConfiguration] PRIMARY KEY CLUSTERED ([CommunityGroupConfigurationID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityGroupConfiguration_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID])
);


GO

