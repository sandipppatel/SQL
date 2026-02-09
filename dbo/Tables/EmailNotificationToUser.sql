CREATE TABLE [dbo].[EmailNotificationToUser] (
    [EmailNotificationToUserID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailTo]                   VARCHAR (1000)   NULL,
    [EmailBCC]                  VARCHAR (1000)   NULL,
    [EmailCC]                   VARCHAR (1000)   NULL,
    [EmailSubject]              VARCHAR (1000)   NULL,
    [EmailBody]                 NVARCHAR (MAX)   NULL,
    [SentDate]                  DATETIME         CONSTRAINT [DF_EmailNotificationToUser_SentDate] DEFAULT (getdate()) NULL,
    [FromEmailID]               INT              NULL,
    [SenderUserID]              INT              NULL,
    [IsMailSent]                BIT              CONSTRAINT [DF_EmailNotificationToUser_IsMailSent] DEFAULT ((0)) NULL,
    [MailAttempt]               TINYINT          CONSTRAINT [DF_EmailNotificationToUser_MailAttempt] DEFAULT ((0)) NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_EmailNotificationToUser_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [RequirementID]             INT              NULL,
    [CandidateID]               INT              NULL,
    [EmailSentTypeID]           INT              NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailNotificationToUser] PRIMARY KEY CLUSTERED ([EmailNotificationToUserID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

CREATE NONCLUSTERED INDEX [IX_EmailNotificationToUser_IsMailSent]
    ON [dbo].[EmailNotificationToUser]([IsMailSent] ASC, [MailAttempt] ASC)
    INCLUDE([EmailNotificationToUserID], [SentDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_EmailNotificationToUserID]
    ON [dbo].[EmailNotificationToUser]([EmailNotificationToUserID] ASC)
    INCLUDE([SentDate], [IsMailSent], [MailAttempt]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID]
    ON [dbo].[EmailNotificationToUser]([RequirementID] ASC)
    INCLUDE([EmailNotificationToUserID], [SentDate], [SenderUserID], [CandidateID]) WITH (FILLFACTOR = 90);


GO

