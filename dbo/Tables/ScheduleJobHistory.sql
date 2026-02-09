CREATE TABLE [dbo].[ScheduleJobHistory] (
    [HistoryId]  INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [JobId]      INT              NOT NULL,
    [StartTime]  DATETIME         CONSTRAINT [DF_JobHistory_StartTime] DEFAULT (getdate()) NOT NULL,
    [EndTime]    DATETIME         NULL,
    [Status]     VARCHAR (50)     NULL,
    [ReturnText] TEXT             NULL,
    [CompanyID]  TINYINT          CONSTRAINT [DF_ScheduleJobHistory_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_JobHistory] PRIMARY KEY CLUSTERED ([HistoryId] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_JobHistory_Job] FOREIGN KEY ([JobId]) REFERENCES [dbo].[ScheduleJob] ([JobId]) ON DELETE CASCADE
);


GO

