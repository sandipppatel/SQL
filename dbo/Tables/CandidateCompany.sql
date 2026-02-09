CREATE TABLE [dbo].[CandidateCompany] (
    [CandidateCompanyID]       INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [CandidateCompanyName]     VARCHAR (100)    NULL,
    [CompanyContactNumber]     VARCHAR (20)     NULL,
    [CompanyEIN]               VARCHAR (50)     NULL,
    [BackgroundAndDrugCheckID] INT              NOT NULL,
    [Address1]                 VARCHAR (200)    NULL,
    [ZIPCodeID]                INT              NULL,
    [CompanyID]                TINYINT          CONSTRAINT [DF_CandidateCompany_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                   UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_CandidateCompanyContactTxn] PRIMARY KEY CLUSTERED ([CandidateCompanyID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateCompany_HiringBackgroundAndDrugCheck] FOREIGN KEY ([BackgroundAndDrugCheckID]) REFERENCES [dbo].[HiringBackgroundAndDrugCheck] ([BackgroundAndDrugCheckID]),
    CONSTRAINT [FK_CandidateCompany_ZIPCodeMaster] FOREIGN KEY ([ZIPCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO
ALTER TABLE [dbo].[CandidateCompany] NOCHECK CONSTRAINT [FK_CandidateCompany_ZIPCodeMaster];


GO

