CREATE TABLE [dbo].[FeedbackCabStatusLog] (
    [FeedbackCabStatusLogID] INT              IDENTITY (1, 1) NOT NULL,
    [FeedbackID]             INT              NOT NULL,
    [FeedbackStatusID]       INT              NOT NULL,
    [CreatedBy]              INT              NOT NULL,
    [CreatedDate]            DATETIME         CONSTRAINT [DF_FeedbackCabStatusLog_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [CompanyID]              TINYINT          CONSTRAINT [DF_FeedbackCabStatusLog_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackCabStatusLog] PRIMARY KEY CLUSTERED ([FeedbackCabStatusLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

