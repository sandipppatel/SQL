CREATE TABLE [dbo].[DailyReportLog] (
    [DailyReportLogID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [MailDate]         DATETIME         NULL,
    [MailTo]           VARCHAR (500)    NULL,
    [RCID]             INT              NULL,
    [ACID]             INT              NULL,
    [CompanyID]        TINYINT          CONSTRAINT [DF_DailyReportLog_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]           UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_DailyReportLog] PRIMARY KEY CLUSTERED ([DailyReportLogID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

