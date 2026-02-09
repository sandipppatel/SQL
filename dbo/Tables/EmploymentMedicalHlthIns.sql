CREATE TABLE [dbo].[EmploymentMedicalHlthIns] (
    [EmploymentMedicalHlthInsID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]          INT              NOT NULL,
    [IsHlthInsAccepted]          BIT              CONSTRAINT [DF_EmploymentMedicalHlthIns_IsHlthInsAccepted] DEFAULT ((0)) NOT NULL,
    [IsMedicalHlthIns]           BIT              CONSTRAINT [DF_EmploymentMedicalHlthIns_IsMedicalHlthIns] DEFAULT ((0)) NOT NULL,
    [HlthInsCoverage]            INT              NOT NULL,
    [MonthlyWorkingHrs]          NUMERIC (5, 2)   NULL,
    [EmployeeContribution]       NUMERIC (18, 2)  NULL,
    [EmployerContribution]       NUMERIC (18, 2)  NULL,
    [CompanyID]                  TINYINT          CONSTRAINT [DF_EmploymentMedicalHlthIns_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                     UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentMedicalHlthIns] PRIMARY KEY CLUSTERED ([EmploymentMedicalHlthInsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentMedicalHlthIns_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

