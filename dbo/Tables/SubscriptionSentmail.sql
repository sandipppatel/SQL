CREATE TABLE [dbo].[SubscriptionSentmail] (
    [SubscriptionSentmailId] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmailId]                INT              NOT NULL,
    [UserId]                 INT              NOT NULL,
    [SentDate]               DATETIME         NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_SubscriptionSentmail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscriptionSentmail] PRIMARY KEY CLUSTERED ([SubscriptionSentmailId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

