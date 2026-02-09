CREATE TABLE [dbo].[RequirementEAIQuestion] (
    [RequirementEAIQuestionId] TINYINT          IDENTITY (1, 1) NOT NULL,
    [RequirementQuestionID]    INT              NOT NULL,
    [Yes]                      FLOAT (53)       NULL,
    [No]                       FLOAT (53)       NULL,
    [NA]                       FLOAT (53)       NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_RequirementEAIQuestion] PRIMARY KEY CLUSTERED ([RequirementEAIQuestionId] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_RequirementEAIQuestion_RequirementQuestionMaster] FOREIGN KEY ([RequirementQuestionID]) REFERENCES [dbo].[RequirementQuestionMaster] ([RequirementQuestionID])
);


GO

