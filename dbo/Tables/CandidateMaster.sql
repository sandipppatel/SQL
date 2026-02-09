CREATE TABLE [dbo].[CandidateMaster] (
    [CandidateID]                         INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [Prefix]                              VARCHAR (10)     NULL,
    [FirstName]                           VARCHAR (50)     NULL,
    [MiddleName]                          VARCHAR (30)     NULL,
    [LastName]                            VARCHAR (50)     NULL,
    [SSN]                                 VARCHAR (250)    NULL,
    [Birthdate]                           DATETIME         NULL,
    [Email]                               VARCHAR (255)    NULL,
    [Relocation]                          BIT              CONSTRAINT [DF_CandidateMaster_Relocation] DEFAULT ((0)) NULL,
    [VerifiedByEmail]                     BIT              CONSTRAINT [DF_CandidateMaster_VerifiedByEmail] DEFAULT ((0)) NULL,
    [AdditionalInfo]                      VARCHAR (MAX)    NULL,
    [ProfileUpdatedOn]                    DATETIME         NULL,
    [Password]                            NVARCHAR (100)   NULL,
    [Fax]                                 VARCHAR (15)     NULL,
    [Mobile]                              VARCHAR (15)     NULL,
    [Home]                                VARCHAR (15)     NULL,
    [Work]                                VARCHAR (15)     NULL,
    [WorkExt]                             VARCHAR (10)     NULL,
    [CreatedBy]                           INT              NULL,
    [CreatedDate]                         DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                          INT              NULL,
    [ModifiedDate]                        DATETIME         NULL,
    [OtherPhoneNumber]                    VARCHAR (15)     NULL,
    [IsRAR]                               BIT              CONSTRAINT [DF_CandidateMaster_IsRAR] DEFAULT ((0)) NOT NULL,
    [CompanyID]                           TINYINT          CONSTRAINT [DF_CandidateMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ProfileUpdateDateByCandidate]        DATETIME         NULL,
    [EmployeeSID]                         VARCHAR (100)    NULL,
    [TenantMasterID]                      INT              NULL,
    [CandidateSourceMasterID]             INT              NULL,
    [AssignedJobCoach]                    INT              NULL,
    [ClientID]                            INT              NULL,
    [CandidateSourceTxnID]                INT              NULL,
    [OtherCandidateSource]                VARCHAR (200)    NULL,
    [OtherClientJobRestrictTime]          DATETIME         NULL,
    [WorkExperienceTypeID]                INT              NULL,
    [CandidateCode]                       VARCHAR (10)     NULL,
    [CountryID]                           INT              NULL,
    [CandidateRegistrationSourceMasterId] INT              NULL,
    [CityID]                              INT              DEFAULT ((0)) NULL,
    [CandidateJobLocationID]              INT              NULL,
    [Over18Age]                           BIT              NULL,
    [PasswordHashEncoded]                 NVARCHAR (2048)  NULL,
    [Salt]                                VARBINARY (32)   NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    [SSNText]                             VARCHAR (250)    NULL,
    [IsRangamDirectContact]               BIT              NULL,
    [IsMemberOfMedicalProgram]            BIT              NULL,
    [NewSSN]                              VARCHAR (250)    NULL,
    CONSTRAINT [PK_CandidateMaster] PRIMARY KEY CLUSTERED ([CandidateID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_CandidateMaster_CandidateSourceMaster] FOREIGN KEY ([CandidateSourceMasterID]) REFERENCES [dbo].[CandidateSourceMaster] ([CandidateSourceMasterID]),
    CONSTRAINT [FK_CandidateMaster_CandidateSourceTxn] FOREIGN KEY ([CandidateSourceTxnID]) REFERENCES [dbo].[CandidateSourceTxn] ([CandidateSourceTxnID]),
    CONSTRAINT [FK_CandidateMaster_ClientMaster] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_CandidateMaster_CountryMaster] FOREIGN KEY ([CountryID]) REFERENCES [dbo].[CountryMaster] ([CountryID]),
    CONSTRAINT [FK_CandidateMaster_TenantMaster] FOREIGN KEY ([TenantMasterID]) REFERENCES [dbo].[TenantMaster] ([TenantMasterID])
);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateMaster_CompanyID_CreatedDate]
    ON [dbo].[CandidateMaster]([CompanyID] ASC, [CreatedDate] ASC)
    INCLUDE([CandidateID], [ProfileUpdatedOn], [ModifiedDate]) WITH (FILLFACTOR = 85)
    ON [Index];


GO

CREATE NONCLUSTERED INDEX [Ix_LinkID]
    ON [dbo].[CandidateMaster]([LinkID] ASC) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateMaster_Email]
    ON [dbo].[CandidateMaster]([Email] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_CompanyI_CountryID]
    ON [dbo].[CandidateMaster]([CompanyID] ASC, [CountryID] ASC)
    INCLUDE([ProfileUpdatedOn], [CreatedDate], [ModifiedDate]) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [IX_CandidateMaster_Email_FirstName_lastName]
    ON [dbo].[CandidateMaster]([CandidateID] ASC, [Email] ASC, [FirstName] ASC, [LastName] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_Mobile]
    ON [dbo].[CandidateMaster]([Mobile] ASC) WITH (FILLFACTOR = 85);


GO

CREATE NONCLUSTERED INDEX [Ix_IsRAR_CompanyID_ProfileUpdatedOn]
    ON [dbo].[CandidateMaster]([IsRAR] ASC, [CompanyID] ASC, [ProfileUpdatedOn] ASC)
    INCLUDE([CandidateID], [CountryID], [CreatedDate], [ModifiedDate]) WITH (FILLFACTOR = 90);


GO

CREATE NONCLUSTERED INDEX [Ix_ProfileUpdatedOn]
    ON [dbo].[CandidateMaster]([ProfileUpdatedOn] ASC)
    INCLUDE([CompanyID]) WITH (FILLFACTOR = 85);


GO

CREATE FULLTEXT INDEX ON [dbo].[CandidateMaster]
    ([FirstName] LANGUAGE 1033, [LastName] LANGUAGE 1033, [SSN] LANGUAGE 1033, [Email] LANGUAGE 1033, [Fax] LANGUAGE 1033, [Mobile] LANGUAGE 1033, [Home] LANGUAGE 1033, [Work] LANGUAGE 1033, [WorkExt] LANGUAGE 1033)
    KEY INDEX [PK_CandidateMaster]
    ON [CandidateMasterCatalog];


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'RAR(Reasonable Accommodation Requested). This is for special needs – The Spectrum Careers', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CandidateMaster', @level2type = N'COLUMN', @level2name = N'IsRAR';


GO

EXECUTE sp_addextendedproperty @name = N'MS_Description', @value = N'It should be Nullable field as candidate is going to create from career site.', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'TABLE', @level1name = N'CandidateMaster', @level2type = N'COLUMN', @level2name = N'VerifiedByEmail';


GO

