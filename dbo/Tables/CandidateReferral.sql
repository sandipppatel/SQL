CREATE TABLE [dbo].[CandidateReferral] (
    [CandidateReferredByID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateID]           INT              NOT NULL,
    [ReferredName]          VARCHAR (250)    NULL,
    [ReferredEmail]         VARCHAR (250)    NULL,
    [ReferredPhone]         VARCHAR (100)    NULL,
    [ReferredRelationship]  VARCHAR (50)     NULL,
    [ClientID]              INT              NULL,
    [IsRCIEmployee]         BIT              NULL,
    [CompanyID]             TINYINT          CONSTRAINT [DF_CandidateReferral_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [BankAccountName]       VARCHAR (250)    NULL,
    [BankAccountNumber]     VARCHAR (250)    NULL,
    [IFSCCode]              VARCHAR (250)    NULL,
    [LinkID]                UNIQUEIDENTIFIER NULL,
    [CreatedDate]           DATETIME         NULL,
    [CreatedBy]             INT              NULL,
    [ModifiedDate]          DATETIME         NULL,
    [ModifiedBy]            INT              NULL,
    CONSTRAINT [PK_CandidateReferral] PRIMARY KEY CLUSTERED ([CandidateReferredByID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateReferral_CandidateMaster] FOREIGN KEY ([CandidateID]) REFERENCES [dbo].[CandidateMaster] ([CandidateID]),
    CONSTRAINT [FK_CandidateReferral_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID])
);


GO

