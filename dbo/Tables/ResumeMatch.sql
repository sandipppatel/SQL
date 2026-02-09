CREATE TABLE [dbo].[ResumeMatch] (
    [ResumeMatchID]       INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID]       INT              NULL,
    [CandidateID]         INT              NULL,
    [Score]               DECIMAL (5, 2)   NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_ResumeMatch_CreatedDate] DEFAULT (getdate()) NULL,
    [Source]              VARCHAR (2)      NULL,
    [UserID]              INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [RequirementSourceID] INT              NULL
);


GO

CREATE NONCLUSTERED INDEX [iX_RequirementID_Source_UserID_Score]
    ON [dbo].[ResumeMatch]([RequirementID] ASC, [Source] ASC, [UserID] ASC, [Score] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_ResumeMatch_CandidateID_Source]
    ON [dbo].[ResumeMatch]([CandidateID] ASC, [Source] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [IX_ResumeMatch_RequirementID_CandidateID_Score]
    ON [dbo].[ResumeMatch]([RequirementID] ASC, [CandidateID] ASC, [Score] ASC) WITH (FILLFACTOR = 90);


GO

