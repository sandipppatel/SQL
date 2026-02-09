CREATE TABLE [dbo].[CandidateRegistrationCodeTxn] (
    [CandidateRegistrationCodeTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [SchoolRegistrationCode]         VARCHAR (255)    NULL,
    [CandidateID]                    INT              NULL,
    [CompanyID]                      TINYINT          CONSTRAINT [DF_CandidateRegistrationCodeTxn_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                         UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateRegistrationCodeTxn] PRIMARY KEY CLUSTERED ([CandidateRegistrationCodeTxnID] DESC) WITH (FILLFACTOR = 80),
    CONSTRAINT [FK_CandidateRegistrationCodeTxn_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID])
);


GO

