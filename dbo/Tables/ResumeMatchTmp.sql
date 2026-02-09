CREATE TABLE [dbo].[ResumeMatchTmp] (
    [ResumeMatchID] INT              IDENTITY (1, 1) NOT NULL,
    [RequirementID] INT              NULL,
    [CandidateID]   INT              NULL,
    [Score]         DECIMAL (5, 2)   NULL,
    [CreatedDate]   DATETIME         NULL,
    [Source]        CHAR (1)         NULL,
    [LinkID]        UNIQUEIDENTIFIER NULL
);


GO

