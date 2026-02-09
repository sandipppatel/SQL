CREATE TABLE [dbo].[FeedbackTypeMaster] (
    [FeedbackTypeID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FeedbackTypeText] VARCHAR (100)    NOT NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_FeedbackTypeMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_FeedbackTypeMaster] PRIMARY KEY CLUSTERED ([FeedbackTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

