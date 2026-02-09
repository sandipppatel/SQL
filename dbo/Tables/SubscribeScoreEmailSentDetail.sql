CREATE TABLE [dbo].[SubscribeScoreEmailSentDetail] (
    [SubscribeScoreEmailSentDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [JobScrapingCompanyID]            INT              NOT NULL,
    [SenderEmail]                     VARCHAR (150)    NOT NULL,
    [JVID]                            VARCHAR (200)    NOT NULL,
    [CreatedDate]                     DATETIME         DEFAULT (getdate()) NOT NULL,
    [ClientID]                        INT              NULL,
    [SourceID]                        INT              NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SubscribeScoreEmailSentDetailID] ASC) WITH (FILLFACTOR = 90)
);


GO

