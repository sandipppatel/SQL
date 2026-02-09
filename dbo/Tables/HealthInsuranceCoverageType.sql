CREATE TABLE [dbo].[HealthInsuranceCoverageType] (
    [HealthInsuranceCoverageTypeID] TINYINT          IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [TypeOfCoverage]                VARCHAR (30)     NOT NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_HealthInsuranceCoverageType_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_HealthInsuranceCoverageType_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HealthInsuranceCoverageType] PRIMARY KEY CLUSTERED ([HealthInsuranceCoverageTypeID] ASC) WITH (FILLFACTOR = 90)
);


GO

