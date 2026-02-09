CREATE TABLE [dbo].[tracker] (
    [AccountManager]         NVARCHAR (255) NULL,
    [Client]                 NVARCHAR (255) NULL,
    [Candidate]              NVARCHAR (255) NULL,
    [EmploymentStartDate]    DATETIME2 (7)  NULL,
    [Year]                   INT            NULL,
    [IntialConnectDate]      DATETIME2 (7)  NULL,
    [30-Day Connect]         NVARCHAR (50)  NULL,
    [60-Day Connect]         NVARCHAR (50)  NULL,
    [90-Day Connect]         NVARCHAR (50)  NULL,
    [Ongoaing Connect Dates] NVARCHAR (MAX) NULL,
    [core_responsibilities]  NVARCHAR (MAX) NULL,
    [challenges_barriers]    NVARCHAR (MAX) NULL,
    [goal_set]               NVARCHAR (MAX) NULL,
    [goals_reviewed]         NVARCHAR (MAX) NULL,
    [team_goals]             NVARCHAR (MAX) NULL
);


GO

