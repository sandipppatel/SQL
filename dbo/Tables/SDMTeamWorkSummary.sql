CREATE TABLE [dbo].[SDMTeamWorkSummary] (
    [SDMTeamWorkSummaryID] INT              IDENTITY (1, 1) NOT NULL,
    [UserID]               INT              NULL,
    [DisplayUserName]      VARCHAR (100)    NULL,
    [Submission]           INT              NULL,
    [Shortlisted]          INT              NULL,
    [Interview]            INT              NULL,
    [Hired]                INT              NULL,
    [Calls]                INT              NULL,
    [VoiceCalls]           INT              NULL,
    [Emails]               INT              NULL,
    [RequirementAssign]    INT              NULL,
    [TeamLead]             VARCHAR (100)    NULL,
    [UserRole]             VARCHAR (100)    NULL,
    [SDMUserID]            INT              NULL,
    [SDM]                  VARCHAR (100)    NULL,
    [StartDate]            DATETIME         NULL,
    [LinkID]               UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([SDMTeamWorkSummaryID] ASC) WITH (FILLFACTOR = 90)
);


GO

