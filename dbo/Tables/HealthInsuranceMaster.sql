CREATE TABLE [dbo].[HealthInsuranceMaster] (
    [HealthInsuranceID]   INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [HealthInsuranceName] VARCHAR (1000)   NOT NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_HealthInsuranceMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_HealthInsuranceMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [InsuranceTypeID]     INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_HealthInsuranceMaster] PRIMARY KEY CLUSTERED ([HealthInsuranceID] ASC) WITH (FILLFACTOR = 90)
);


GO

