CREATE TABLE [dbo].[SurveyReviewPeriod] (
    [ReviewPeriodID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ReviewPeriodText] VARCHAR (500)    NOT NULL,
    [StartDate]        DATETIME         NOT NULL,
    [EndDate]          DATETIME         NOT NULL,
    [ReviewStartFrom]  DATETIME         NOT NULL,
    [ReviewEndTo]      DATETIME         NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_SurveyReviewPeriod_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_SurveyReviewPeriod] PRIMARY KEY CLUSTERED ([ReviewPeriodID] ASC) WITH (FILLFACTOR = 90)
);


GO

