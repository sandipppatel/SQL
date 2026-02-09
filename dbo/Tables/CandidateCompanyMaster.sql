CREATE TABLE [dbo].[CandidateCompanyMaster] (
    [CandidateCompanyID]         INT              IDENTITY (1, 1) NOT NULL,
    [CandidateID]                INT              NOT NULL,
    [CompanyID]                  INT              NOT NULL,
    [IsActive]                   BIT              CONSTRAINT [DF__Candidate__IsAct__31095AA4] DEFAULT ((1)) NOT NULL,
    [StatusID]                   INT              NOT NULL,
    [IsProviderEditMyProfile]    BIT              CONSTRAINT [DF__Candidate__IsPro__31FD7EDD] DEFAULT ((0)) NOT NULL,
    [CreatedDate]                DATETIME         CONSTRAINT [DF__Candidate__Creat__32F1A316] DEFAULT (getdate()) NOT NULL,
    [ModifiedDate]               DATETIME         NULL,
    [IsRestrictedToOrganization] BIT              NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    [SupportProviderID]          INT              NULL,
    CONSTRAINT [PK__Candidat__848DECC7CF1B5BD8] PRIMARY KEY CLUSTERED ([CandidateCompanyID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_CandidateCompany_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateCompany_CompanyMaster] FOREIGN KEY ([CompanyID]) REFERENCES [dbo].[CompanyMaster] ([CompanyID])
);


GO

