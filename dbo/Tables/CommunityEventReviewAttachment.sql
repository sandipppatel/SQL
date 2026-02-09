CREATE TABLE [dbo].[CommunityEventReviewAttachment] (
    [ReviewAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [EventID]            INT              NOT NULL,
    [CommunityMemberID]  INT              NOT NULL,
    [FileName]           VARCHAR (300)    NULL,
    [FileExtension]      VARCHAR (10)     NULL,
    [FileType]           VARCHAR (255)    NULL,
    [FileContent]        VARBINARY (MAX)  NULL,
    [CreatedDate]        DATETIME         CONSTRAINT [DF_CommunityEventReviewAttachment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]       DATETIME         NULL,
    [IsActive]           BIT              CONSTRAINT [DF_CommunityEventReviewAttachment_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventReviewAttachment] PRIMARY KEY CLUSTERED ([ReviewAttachmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CommunityEventReviewAttachment_EventID] FOREIGN KEY ([EventID]) REFERENCES [dbo].[CommunityEventMaster] ([CommunityEventID]) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT [FK_CommunityMemberMaster_CommunityMemberID] FOREIGN KEY ([CommunityMemberID]) REFERENCES [dbo].[CommunityMemberMaster] ([CommunityMemberID]) ON DELETE CASCADE ON UPDATE CASCADE
);


GO

