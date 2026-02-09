CREATE TABLE [dbo].[CommunityChatAttachment] (
    [CommunityChatAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [CommunityChatID]           INT              NOT NULL,
    [FileName]                  VARCHAR (300)    NULL,
    [FileExtension]             VARCHAR (10)     NULL,
    [FileType]                  VARCHAR (255)    NULL,
    [FileContent]               VARBINARY (MAX)  NULL,
    [CreatedDate]               DATETIME         CONSTRAINT [DF_CommunityChatAttachment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityChatAttachment] PRIMARY KEY CLUSTERED ([CommunityChatAttachmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityChatAttachment_CommunityChat] FOREIGN KEY ([CommunityChatID]) REFERENCES [dbo].[CommunityChat] ([CommunityChatID])
);


GO

