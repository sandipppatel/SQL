CREATE TABLE [dbo].[CandidateInfoTracetxn] (
    [CandidateInfoTracetxnID] INT              IDENTITY (1, 1) NOT NULL,
    [Candidateid]             INT              NOT NULL,
    [ClientID]                INT              NULL,
    [CandidateSourceMasterID] INT              NULL,
    [CandidateSourceTxnID]    INT              NULL,
    [AssignedJobCoach]        INT              NULL,
    [CompanyID]               INT              NULL,
    [CreatedBy]               INT              NULL,
    [CreatedDate]             DATETIME         NULL,
    [ModifiedBy]              INT              NULL,
    [ModifiedDate]            DATETIME         NULL,
    [SourceComment]           VARCHAR (100)    NULL,
    [OtherCandidateSource]    VARCHAR (200)    NULL,
    [LinkID]                  UNIQUEIDENTIFIER NULL
);


GO

