CREATE TABLE [dbo].[SubscribeScore] (
    [SubscribeScoreID]     INT              IDENTITY (1, 1) NOT NULL,
    [EmailTo]              VARCHAR (MAX)    NOT NULL,
    [JobScrapingCompanyID] INT              NOT NULL,
    [JAIScore]             INT              NOT NULL,
    [LAIScore]             INT              NOT NULL,
    [NoofJobs]             INT              NOT NULL,
    [Time]                 VARCHAR (8)      NOT NULL,
    [IsActive]             BIT              CONSTRAINT [DF_SubscribeScore_IsActive] DEFAULT ((1)) NOT NULL,
    [CreatedBy]            INT              NOT NULL,
    [CreatedDate]          DATETIME         CONSTRAINT [DF_SubscribeScore_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]           INT              NULL,
    [ModifiedDate]         DATETIME         NULL,
    [TimeZone]             VARCHAR (100)    DEFAULT ('EST') NULL,
    [Hours]                INT              NULL,
    [Minutes]              INT              NULL,
    [Meridiem]             CHAR (2)         NULL,
    [Source]               VARCHAR (50)     NULL,
    [IsSubscribed]         BIT              DEFAULT ((1)) NOT NULL,
    [SourceID]             INT              NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SubscribeScore] PRIMARY KEY CLUSTERED ([SubscribeScoreID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_SubscribeScore_JobScrapingCompanyID] FOREIGN KEY ([JobScrapingCompanyID]) REFERENCES [dbo].[JobScrapingCompany] ([JobScrapingCompanyID])
);


GO

