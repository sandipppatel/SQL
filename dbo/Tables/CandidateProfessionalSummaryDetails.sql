CREATE TABLE [dbo].[CandidateProfessionalSummaryDetails] (
    [CandidateProfessionalSummaryDetailsID] INT              IDENTITY (1, 1) NOT NULL,
    [ResumeSummary]                         VARCHAR (MAX)    NULL,
    [ExecutiveSummary]                      VARCHAR (MAX)    NULL,
    [ManagementSummary]                     VARCHAR (MAX)    NULL,
    [CandidateID]                           INT              NOT NULL,
    [UserID]                                INT              NULL,
    [CreatedOrModifiedDate]                 DATETIME         NULL,
    [CompanyID]                             TINYINT          NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateProfessionalSummaryDetails_1] PRIMARY KEY CLUSTERED ([CandidateProfessionalSummaryDetailsID] ASC) WITH (FILLFACTOR = 90)
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateProfessionalSummaryDetails_CandidateID]
    ON [dbo].[CandidateProfessionalSummaryDetails]([CandidateID] ASC)
    INCLUDE([CandidateProfessionalSummaryDetailsID], [ResumeSummary], [ExecutiveSummary], [ManagementSummary]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

