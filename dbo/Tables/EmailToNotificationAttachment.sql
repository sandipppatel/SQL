CREATE TABLE [dbo].[EmailToNotificationAttachment] (
    [EmailToNotificationAttachmentID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailNotificationToUserID]       INT              NOT NULL,
    [AttachmentName]                  VARCHAR (300)    NULL,
    [AttachedDocument]                VARBINARY (MAX)  NULL,
    [DocumentExtension]               VARCHAR (10)     NULL,
    [DocumentType]                    VARCHAR (255)    NULL,
    [CreatedModifiedDate]             DATETIME         NULL,
    [CompanyID]                       TINYINT          CONSTRAINT [DF_EmailToNotificationAttachment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK__EmailToNotification__1E256B9B] PRIMARY KEY CLUSTERED ([EmailToNotificationAttachmentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK__EmailToNoti__Email__2CA8951C] FOREIGN KEY ([EmailNotificationToUserID]) REFERENCES [dbo].[EmailNotificationToUser] ([EmailNotificationToUserID])
);


GO

