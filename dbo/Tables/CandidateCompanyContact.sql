CREATE TABLE [dbo].[CandidateCompanyContact] (
    [CandidateCompanyContactID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [ContactName]               VARCHAR (100)    NULL,
    [Designation]               VARCHAR (50)     NULL,
    [ContactNumber]             VARCHAR (20)     NULL,
    [ContactEmail]              VARCHAR (255)    NULL,
    [CandidateCompanyID]        INT              NOT NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_CandidateCompanyContact_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCompanyContact] PRIMARY KEY CLUSTERED ([CandidateCompanyContactID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateCompanyContact_CandidateCompany] FOREIGN KEY ([CandidateCompanyID]) REFERENCES [dbo].[CandidateCompany] ([CandidateCompanyID])
);


GO

