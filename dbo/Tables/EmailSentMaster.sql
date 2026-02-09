CREATE TABLE [dbo].[EmailSentMaster] (
    [EmailSentMasterId]         INT              IDENTITY (1, 1) NOT NULL,
    [Subject]                   VARCHAR (200)    NULL,
    [MessageBody]               NVARCHAR (MAX)   NULL,
    [FromEmail]                 VARCHAR (255)    NULL,
    [ToEmail]                   VARCHAR (255)    NULL,
    [IsSent]                    BIT              CONSTRAINT [DF_EmailSentMasterId_IsSend] DEFAULT ((0)) NOT NULL,
    [DateCreated]               DATETIME         CONSTRAINT [DF_EmailLeaveTxnId_DateCreated] DEFAULT (getdate()) NOT NULL,
    [IsOpen]                    BIT              CONSTRAINT [DF_EmailSentMasterId_IsOpen] DEFAULT ((0)) NOT NULL,
    [OpenDate]                  DATETIME         NULL,
    [EmailNotificationToUserID] INT              NULL,
    [EmailToCandidateID]        INT              NULL,
    [IsReplied]                 BIT              DEFAULT ((0)) NULL,
    [SecureEmailValidity]       DATETIME         NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailSentMasterId] PRIMARY KEY CLUSTERED ([EmailSentMasterId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailSentMaster_EmailNotificationToUser_EmailNotificationToUserID] FOREIGN KEY ([EmailNotificationToUserID]) REFERENCES [dbo].[EmailNotificationToUser] ([EmailNotificationToUserID]),
    CONSTRAINT [FK_EmailSentMaster_EmailToCandidate_EmailToCandidateID] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID])
);


GO

