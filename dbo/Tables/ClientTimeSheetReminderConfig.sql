CREATE TABLE [dbo].[ClientTimeSheetReminderConfig] (
    [ClientReminderID]                     INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                             INT              NOT NULL,
    [CandidatePendingTimeSheetReminderDay] NVARCHAR (50)    NULL,
    [HMApprovedTimeSheetReminderDay]       NVARCHAR (50)    NULL,
    [LinkID]                               UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ClientTimeSheetReminderConfig] PRIMARY KEY CLUSTERED ([ClientReminderID] ASC) WITH (FILLFACTOR = 90)
);


GO

