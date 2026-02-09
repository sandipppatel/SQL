CREATE TABLE [dbo].[CandidateSkillAssessmentTxn] (
    [CandidateSkillAssessmentTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                   INT              NOT NULL,
    [SkillTypeID]                   INT              NOT NULL,
    [FileName]                      VARCHAR (100)    NOT NULL,
    [FileContent]                   VARBINARY (MAX)  NOT NULL,
    [FileType]                      VARCHAR (200)    NOT NULL,
    [FileExtention]                 VARCHAR (50)     NOT NULL,
    [CreatedDate]                   DATETIME         DEFAULT (getdate()) NOT NULL,
    [CreatedBy]                     INT              NOT NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [ModifiedBy]                    INT              NULL,
    [IsActive]                      BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([CandidateSkillAssessmentTxnID] ASC) WITH (FILLFACTOR = 90),
    FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    FOREIGN KEY ([SkillTypeID]) REFERENCES [dbo].[SkillTypeMaster] ([SkillTypeID])
);


GO

