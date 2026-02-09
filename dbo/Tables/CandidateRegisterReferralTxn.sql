CREATE TABLE [dbo].[CandidateRegisterReferralTxn] (
    [CandidateRegisterReferralTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                    INT              NOT NULL,
    [RegisterReferralMasterID]       INT              NOT NULL,
    [OtherReferral]                  NVARCHAR (500)   NULL,
    [ReferralName]                   NVARCHAR (500)   NULL,
    [ReferralSocialMediaMasterID]    INT              NULL,
    [OtherReferralSocialMedia]       NVARCHAR (500)   NULL,
    [ReferralJobFairMasterID]        INT              NULL,
    [OtherReferralJobFair]           NVARCHAR (500)   NULL,
    [ReferralJobBoardMasterID]       INT              NULL,
    [OtherReferralJobBoard]          NVARCHAR (500)   NULL,
    [SupportProviderName]            NVARCHAR (500)   NULL,
    [UniversityName]                 NVARCHAR (500)   NULL,
    [EmployerName]                   NVARCHAR (500)   NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRegisterReferralTxn] PRIMARY KEY CLUSTERED ([CandidateRegisterReferralTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

