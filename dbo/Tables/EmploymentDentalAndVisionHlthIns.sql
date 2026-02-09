CREATE TABLE [dbo].[EmploymentDentalAndVisionHlthIns] (
    [EmploymentDentalAndVisionHlthInsID] INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]                  INT              NOT NULL,
    [IsHlthInsAccepted]                  BIT              CONSTRAINT [DF_EmploymentDentalAndVisionHlthIns_IsHlthInsAccepted] DEFAULT ((0)) NOT NULL,
    [IsDentalAndVisionHlthIns]           BIT              CONSTRAINT [DF_EmploymentDentalAndVisionHlthIns_IsDentalAndVisionHlthIns] DEFAULT ((0)) NOT NULL,
    [HlthInsCoverage]                    INT              NOT NULL,
    [MonthlyWorkingHrs]                  NUMERIC (5, 2)   NULL,
    [EmployeeContribution]               NUMERIC (18, 2)  NULL,
    [EmployerContribution]               NUMERIC (18, 2)  NULL,
    [CompanyID]                          TINYINT          CONSTRAINT [DF_EmploymentDentalAndVisionHlthIns_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_EmploymentDentalAndVisionHlthIns] PRIMARY KEY CLUSTERED ([EmploymentDentalAndVisionHlthInsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_EmploymentDentalAndVisionHlthIns_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID])
);


GO

