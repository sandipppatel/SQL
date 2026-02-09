CREATE TABLE [dbo].[TempResumeMatch] (
    [ResumeMatchID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID] INT              NULL,
    [CandidateID]   INT              NULL,
    [Score]         DECIMAL (5, 2)   NULL,
    [CreatedDate]   DATETIME         CONSTRAINT [DF_TempResumeMatch_CreatedDate] DEFAULT (getdate()) NULL,
    [Source]        CHAR (1)         NULL,
    [UserID]        INT              NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_TempResumeMatch] PRIMARY KEY CLUSTERED ([ResumeMatchID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [Ix_RequirementID_Source]
    ON [dbo].[TempResumeMatch]([RequirementID] ASC, [Source] ASC)
    INCLUDE([CandidateID]) WITH (FILLFACTOR = 85);


GO

