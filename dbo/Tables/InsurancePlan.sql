CREATE TABLE [dbo].[InsurancePlan] (
    [InsurancePlanID]               INT              IDENTITY (1, 1) NOT NULL,
    [InsuranceTypeID]               INT              NOT NULL,
    [HealthInsuranceID]             INT              NULL,
    [HealthInsuranceCoverageTypeID] INT              NULL,
    [Price]                         NUMERIC (18, 2)  NULL,
    [PayRateTypeID]                 INT              NULL,
    [Year]                          INT              NULL,
    [Description]                   VARCHAR (500)    NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_InsurancePlan_CompanyID] DEFAULT ((1)) NOT NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_InsurancePlan_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [ConsultantType]                INT              NULL,
    [EmploymentType]                INT              NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InsurancePlan] PRIMARY KEY CLUSTERED ([InsurancePlanID] ASC) WITH (FILLFACTOR = 90)
);


GO

