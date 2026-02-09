CREATE TABLE [dbo].[ScheduleEmail_Backup25jun2020] (
    [ScheduleEmailID] INT              IDENTITY (1, 1) NOT NULL,
    [FromEmailID]     INT              NULL,
    [EmailTo]         VARCHAR (MAX)    NULL,
    [EmailCC]         VARCHAR (MAX)    NULL,
    [EmailBCC]        VARCHAR (MAX)    NULL,
    [SubjectLine]     VARCHAR (MAX)    NULL,
    [EmailBody]       VARCHAR (MAX)    NULL,
    [ScheduleId]      INT              NULL,
    [CompanyID]       TINYINT          NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL
);


GO

