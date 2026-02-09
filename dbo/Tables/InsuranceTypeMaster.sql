CREATE TABLE [dbo].[InsuranceTypeMaster] (
    [InsuranceTypeID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [InsuranceName]   VARCHAR (1000)   NOT NULL,
    [CreatedBy]       INT              NULL,
    [CreatedDate]     DATETIME         CONSTRAINT [DF_InsuranceMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]      INT              NULL,
    [ModifiedDate]    DATETIME         NULL,
    [CompanyID]       TINYINT          CONSTRAINT [DF_InsuranceMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]          UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_InsuranceMaster] PRIMARY KEY CLUSTERED ([InsuranceTypeID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

