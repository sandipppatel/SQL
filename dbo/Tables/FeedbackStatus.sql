CREATE TABLE [dbo].[FeedbackStatus] (
    [FeedbackStatusID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FeedbackStatus]   VARCHAR (100)    NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_FeedbackStatus_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackStatus] PRIMARY KEY CLUSTERED ([FeedbackStatusID] ASC) WITH (FILLFACTOR = 90)
);


GO

