CREATE TABLE [dbo].[OnboardingCheckListClientMappingTxn] (
    [OnboardingCheckListClientMappingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                              INT              NOT NULL,
    [DepartmentID]                          INT              NOT NULL,
    [ZipCodeID]                             INT              NOT NULL,
    [OnboardingCheckListMasterID]           INT              NOT NULL,
    [CreatedBy]                             INT              NOT NULL,
    [CreatedDate]                           DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                            INT              NULL,
    [ModifiedDate]                          DATETIME         NULL,
    [CompanyID]                             TINYINT          NOT NULL,
    [IsActive]                              BIT              DEFAULT ((1)) NOT NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardingCheckListClientMappingTxnID] PRIMARY KEY CLUSTERED ([OnboardingCheckListClientMappingTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OnboardingCheckListClientMappingTxn_ClientID] FOREIGN KEY ([ClientID]) REFERENCES [dbo].[ClientMaster] ([ClientID]),
    CONSTRAINT [FK_OnboardingCheckListClientMappingTxn_DepartmentID] FOREIGN KEY ([DepartmentID]) REFERENCES [dbo].[DepartmentMaster] ([DepartmentID]),
    CONSTRAINT [FK_OnboardingCheckListClientMappingTxn_OnboardingCheckListMasterID] FOREIGN KEY ([OnboardingCheckListMasterID]) REFERENCES [dbo].[OnboardingCheckListMaster] ([OnboardingCheckListMasterID]),
    CONSTRAINT [FK_OnboardingCheckListClientMappingTxn_ZipCodeID] FOREIGN KEY ([ZipCodeID]) REFERENCES [dbo].[ZIPCodeMaster] ([ZIPCodeID])
);


GO

