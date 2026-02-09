CREATE TABLE [dbo].[EmailToCandidateClientChecklist] (
    [EmailToCandidateClientChecklistID] INT              IDENTITY (1, 1) NOT NULL,
    [EmailToCandidateID]                INT              NOT NULL,
    [ProcessTXNID]                      INT              NOT NULL,
    [CompanyID]                         TINYINT          NOT NULL,
    [LinkID]                            UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmailToCandidateClientChecklist] PRIMARY KEY CLUSTERED ([EmailToCandidateClientChecklistID] ASC, [CompanyID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmailToCandidateClientChecklist_EmailToCandidate] FOREIGN KEY ([EmailToCandidateID]) REFERENCES [dbo].[EmailToCandidate] ([EmailToCandidateID])
);


GO

