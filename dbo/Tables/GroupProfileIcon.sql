CREATE TABLE [dbo].[GroupProfileIcon] (
    [GroupProfileIconID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityGroupID]   INT              NOT NULL,
    [FileName]           VARCHAR (300)    NULL,
    [FileExtension]      VARCHAR (10)     NULL,
    [FileType]           VARCHAR (255)    NULL,
    [FileContent]        VARBINARY (MAX)  NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_GroupProfileIcon_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [FilePath]           VARCHAR (500)    NULL,
    [CompanyID]          INT              CONSTRAINT [DF_GroupProfileIcon_CompanyID] DEFAULT ((1)) NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_GroupProfileIcon] PRIMARY KEY CLUSTERED ([GroupProfileIconID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_GroupProfileIcon_CommunityGroupMaster] FOREIGN KEY ([CommunityGroupID]) REFERENCES [dbo].[CommunityGroupMaster] ([CommunityGroupID])
);


GO

