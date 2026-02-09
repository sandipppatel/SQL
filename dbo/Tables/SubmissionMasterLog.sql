CREATE TABLE [dbo].[SubmissionMasterLog] (
    [SubmissionLogid]    INT              IDENTITY (1, 1) NOT NULL,
    [Submissionid]       INT              NULL,
    [BillRateFromClient] NUMERIC (9, 2)   NOT NULL,
    [PayRateToCandidate] NUMERIC (9, 2)   NOT NULL,
    [PayRateTypeID]      INT              NOT NULL,
    [SubmissionStatus]   VARCHAR (100)    NOT NULL,
    [Availability]       VARCHAR (100)    NULL,
    [ResumeID]           INT              NULL,
    [IsRTS]              BIT              DEFAULT ((0)) NULL,
    [ShiftPreference]    INT              NULL,
    [CurrencyID]         INT              NULL,
    [IsCRAChecked]       BIT              NULL,
    [CreatedBy]          INT              NULL,
    [CreatedDate]        DATETIME         NULL,
    [ModifiedBy]         INT              NULL,
    [ModifiedDate]       DATETIME         NULL,
    [SourceComment]      VARCHAR (100)    NULL,
    [Candidateid]        INT              NULL,
    [Requirementid]      INT              NULL,
    [LinkID]             UNIQUEIDENTIFIER NULL
);


GO

