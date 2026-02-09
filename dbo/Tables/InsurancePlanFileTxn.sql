CREATE TABLE [dbo].[InsurancePlanFileTxn] (
    [InsurancePlanFileTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [HealthInsuranceID]      INT              NOT NULL,
    [FileName]               NVARCHAR (50)    NULL,
    [ConsultantResourceID]   INT              NULL,
    [Year]                   INT              NULL,
    [LinkID]                 UNIQUEIDENTIFIER NULL,
    CONSTRAINT [FK_HealthInsuranceMaster_InsurancePlanFileTxn] FOREIGN KEY ([HealthInsuranceID]) REFERENCES [dbo].[HealthInsuranceMaster] ([HealthInsuranceID])
);


GO

