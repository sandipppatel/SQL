CREATE TABLE [dbo].[EmploymentHealthInsurance] (
    [EmploymentHealthInsuranceID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]             INT              NOT NULL,
    [HealthInsuranceID]             INT              NOT NULL,
    [IsInsured]                     BIT              CONSTRAINT [DF_EmploymentHealthInsurance_IsInsured] DEFAULT ((0)) NOT NULL,
    [HealthInsuranceCoverageTypeID] TINYINT          NOT NULL,
    [StartDate]                     DATE             NOT NULL,
    [EndDate]                       DATE             NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_EmploymentHealthInsurance_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_EmploymentHealthInsurance_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InsuranceTypeID]               INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentHealthInsurance] PRIMARY KEY CLUSTERED ([EmploymentHealthInsuranceID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentHealthInsurance_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_EmploymentHealthInsurance_HealthInsuranceCoverageType] FOREIGN KEY ([HealthInsuranceCoverageTypeID]) REFERENCES [dbo].[HealthInsuranceCoverageType] ([HealthInsuranceCoverageTypeID]),
    CONSTRAINT [FK_EmploymentHealthInsurance_HealthInsuranceMaster] FOREIGN KEY ([HealthInsuranceID]) REFERENCES [dbo].[HealthInsuranceMaster] ([HealthInsuranceID]),
    CONSTRAINT [FK_EmploymentHealthInsurance_InsuranceTypeMaster] FOREIGN KEY ([InsuranceTypeID]) REFERENCES [dbo].[InsuranceTypeMaster] ([InsuranceTypeID])
);


GO

