CREATE TABLE [dbo].[EmploymentHealthInsuranceCost] (
    [EHealthInsuranceCostID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentHealthInsuranceID] INT              NOT NULL,
    [CostToCompany]               NUMERIC (6, 2)   NULL,
    [OutOfPocket]                 NUMERIC (6, 2)   NULL,
    [CostToCompanyRateTypeID]     INT              NULL,
    [OutOfPocketRateTypeID]       INT              NULL,
    [CreatedBy]                   INT              NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [ModifiedBy]                  INT              NULL,
    [ModifiedDate]                DATETIME         NULL,
    [CompanyID]                   TINYINT          CONSTRAINT [DF_EmploymentHealthInsuranceCost_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentHealthInsuranceCost] PRIMARY KEY CLUSTERED ([EHealthInsuranceCostID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentHealthInsuranceCost_EmploymentHealthInsurance] FOREIGN KEY ([EmploymentHealthInsuranceID]) REFERENCES [dbo].[EmploymentHealthInsurance] ([EmploymentHealthInsuranceID]),
    CONSTRAINT [FK_EmploymentHealthInsuranceCost_PayRateTypeMaster] FOREIGN KEY ([CostToCompanyRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID]),
    CONSTRAINT [FK_EmploymentHealthInsuranceCost_PayRateTypeMaster1] FOREIGN KEY ([OutOfPocketRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID])
);


GO

