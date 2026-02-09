CREATE TABLE [dbo].[EmploymentWorkersCompORLiabilityIns] (
    [EmploymentWCorLInsID]      INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]         INT              NOT NULL,
    [IsWCorLIChecked]           BIT              CONSTRAINT [DF_EmploymentWorkersCompORLiabilityIns_IsWCorLIChecked] DEFAULT ((0)) NOT NULL,
    [WorkersCompensationExpiry] DATETIME         NULL,
    [LiabilityInsuranceExpiry]  DATETIME         NULL,
    [CompanyID]                 TINYINT          CONSTRAINT [DF_EmploymentWorkersCompORLiabilityIns_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentWorkersCompORLiabilityIns] PRIMARY KEY CLUSTERED ([EmploymentWCorLInsID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentWorkersCompORLiabilityIns_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

