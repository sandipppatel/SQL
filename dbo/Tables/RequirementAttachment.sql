CREATE TABLE [dbo].[RequirementAttachment] (
    [RequirementAttachmentID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]           INT              NOT NULL,
    [MediaName]               VARCHAR (250)    NULL,
    [FileExtension]           VARCHAR (250)    NULL,
    [MediaType]               VARCHAR (250)    NULL,
    [MediaContent]            VARBINARY (MAX)  NULL,
    [IsActive]                BIT              CONSTRAINT [DF_RequirementAttachment_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedDate]             DATETIME         CONSTRAINT [DF_RequirementAttachment_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CreatedBy]               INT              NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementAttachment] PRIMARY KEY CLUSTERED ([RequirementAttachmentID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [PK_RequirementAttachment_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

