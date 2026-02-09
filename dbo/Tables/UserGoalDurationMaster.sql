CREATE TABLE [dbo].[UserGoalDurationMaster] (
    [UserGoalDurationID] INT              IDENTITY (1, 1) NOT NULL,
    [DisplayText]        NVARCHAR (255)   NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_UserGoalDurationMaster] PRIMARY KEY CLUSTERED ([UserGoalDurationID] ASC) WITH (FILLFACTOR = 90)
);


GO

