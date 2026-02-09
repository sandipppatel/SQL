CREATE TABLE [dbo].[RiskAnalysis] (
    [RiskAnalyisID]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FeedbackID]          INT              NOT NULL,
    [UserID]              INT              NOT NULL,
    [Implementation]      INT              NULL,
    [UnitTesting]         INT              NULL,
    [RegressionTesting]   INT              NULL,
    [Migration]           INT              NULL,
    [RiskAnalysisComment] VARCHAR (MAX)    NULL,
    [FeedbackStatusID]    INT              NOT NULL,
    [NumberOfTeamMembers] INT              CONSTRAINT [DF_RiskAnalysis_NumberOfTeamMembers] DEFAULT ((1)) NOT NULL,
    [ExpectedStartDate]   DATETIME         NULL,
    [ExpectedEndDate]     DATETIME         NULL,
    [ExpectedGoLiveDate]  DATETIME         NULL,
    [ActualReleaseDate]   DATETIME         NULL,
    [Comments]            VARCHAR (MAX)    NULL,
    [IsReleaseOnTime]     BIT              CONSTRAINT [DF_RiskAnalysis_IsReleaseOnTime] DEFAULT ((1)) NOT NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_RiskAnalysis_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RiskAnalysis] PRIMARY KEY CLUSTERED ([RiskAnalyisID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [fk_RiskAnalysis_feedback] FOREIGN KEY ([FeedbackID]) REFERENCES [dbo].[Feedback] ([FeedbackID]),
    CONSTRAINT [fk_RiskAnalysis_FeedbackStatus] FOREIGN KEY ([FeedbackStatusID]) REFERENCES [dbo].[FeedbackStatus] ([FeedbackStatusID]),
    CONSTRAINT [fk_RiskAnalysis_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

