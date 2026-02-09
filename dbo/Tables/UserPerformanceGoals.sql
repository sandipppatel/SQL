CREATE TABLE [dbo].[UserPerformanceGoals] (
    [UserGoalID]     INT              IDENTITY (1, 1) NOT NULL,
    [UserID]         INT              NULL,
    [GoalStartDate]  DATETIME         NULL,
    [GoalEndDate]    DATETIME         NULL,
    [GoalDuration]   INT              NULL,
    [SubmissionGoal] DECIMAL (5, 1)   NULL,
    [InterviewGoal]  DECIMAL (5, 1)   NULL,
    [StartGoal]      DECIMAL (5, 1)   NULL,
    [GPGoal]         DECIMAL (5, 1)   NULL,
    [CreatedBy]      INT              NULL,
    [CreatedDate]    DATETIME         NULL,
    [ModifiedBy]     INT              NULL,
    [ModifiedDate]   DATETIME         NULL,
    [CompanyID]      TINYINT          NULL,
    [LinkID]         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserGoals] PRIMARY KEY CLUSTERED ([UserGoalID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_UserGoals_UserMaster] FOREIGN KEY ([UserID]) REFERENCES [dbo].[UserMaster] ([UserID])
);


GO

