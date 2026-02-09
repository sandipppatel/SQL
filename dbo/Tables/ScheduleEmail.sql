CREATE TABLE [dbo].[ScheduleEmail] (
    [ScheduleEmailID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [FromEmailID]     INT              NULL,
    [EmailTo]         VARCHAR (MAX)    NULL,
    [EmailCC]         VARCHAR (MAX)    NULL,
    [EmailBCC]        VARCHAR (MAX)    NULL,
    [SubjectLine]     VARCHAR (MAX)    NULL,
    [EmailBody]       VARCHAR (MAX)    NULL,
    [ScheduleId]      INT              NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_ScheduleEmail_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ScheduleEmail] PRIMARY KEY CLUSTERED ([ScheduleEmailID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_ScheduleEmail_FromEmailMaster] FOREIGN KEY ([FromEmailID]) REFERENCES [dbo].[FromEmailMaster] ([FromEmailID])
);


GO

CREATE NONCLUSTERED INDEX [IX_ScheduleEmail_ScheduleId]
    ON [dbo].[ScheduleEmail]([ScheduleId] ASC)
    INCLUDE([FromEmailID], [EmailTo], [EmailCC], [EmailBCC], [SubjectLine], [EmailBody]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

