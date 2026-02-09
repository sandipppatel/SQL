CREATE TABLE [dbo].[RequirementQuestion] (
    [RequirementQuestionID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]         INT              NOT NULL,
    [TimeDuration]          INT              NOT NULL,
    [IsActive]              BIT              NOT NULL,
    [CompanyID]             TINYINT          NOT NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementQuestion] PRIMARY KEY CLUSTERED ([RequirementQuestionID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementQuestion_RequirementMaster] FOREIGN KEY ([RequirementID]) REFERENCES [dbo].[RequirementMaster] ([RequirementID])
);


GO

