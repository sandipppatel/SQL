CREATE TABLE [dbo].[RequirementInterviewDates] (
    [InterviewDateID]    INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InterviewStartDate] DATETIME         NOT NULL,
    [InterviewEndDate]   DATETIME         NULL,
    [RequirementID]      INT              NOT NULL,
    [CompanyID]          TINYINT          CONSTRAINT [DF_RequirementInterviewDates_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementInterviewDates] PRIMARY KEY CLUSTERED ([InterviewDateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_RequirementInterviewDates_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

CREATE NONCLUSTERED INDEX [IX_RequirementInterviewDates_RequirementID]
    ON [dbo].[RequirementInterviewDates]([RequirementID] ASC)
    INCLUDE([InterviewStartDate], [InterviewEndDate]) WITH (FILLFACTOR = 90);


GO

