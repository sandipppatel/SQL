CREATE TABLE [dbo].[CommunityEventAttachment] (
    [EventAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [EventID]           INT              NOT NULL,
    [CommunityMemberID] INT              NOT NULL,
    [FileName]          VARCHAR (300)    NULL,
    [FileExtension]     VARCHAR (10)     NULL,
    [FileType]          VARCHAR (255)    NULL,
    [FileContent]       VARBINARY (MAX)  NULL,
    [CreatedDate]       DATETIME         CONSTRAINT [DF_CommunityEventAttachment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]         INT              CONSTRAINT [DF_CommunityEventAttachment_CompanyID] DEFAULT ((1)) NOT NULL,
    [ModifiedDate]      DATETIME         NULL,
    [IsActive]          BIT              CONSTRAINT [DF_CommunityEventAttachment_IsActive] DEFAULT ((1)) NOT NULL,
    [LinkID]            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CommunityEventAttachment] PRIMARY KEY CLUSTERED ([EventAttachmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

