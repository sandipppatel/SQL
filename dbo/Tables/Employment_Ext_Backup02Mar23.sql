CREATE TABLE [dbo].[Employment_Ext_Backup02Mar23] (
    [EmploymentID]        INT              IDENTITY (1, 1) NOT NULL,
    [EmploymentOATXNID]   INT              NOT NULL,
    [EmploymentStartDate] DATETIME         NOT NULL,
    [IsEligibleForOT]     BIT              NOT NULL,
    [IsBenefitsOffered]   BIT              NOT NULL,
    [GenderID]            INT              NULL,
    [HumanRaceID]         INT              NULL,
    [PayRate]             NUMERIC (18, 2)  NOT NULL,
    [BillRate]            NUMERIC (18, 2)  NOT NULL,
    [CtoCPayRate]         NUMERIC (18, 2)  NULL,
    [PayRateTypeID]       INT              NOT NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [ShiftPreference]     INT              NULL,
    [EmploymentType]      INT              NULL,
    [IsExtensionReceived] BIT              NULL,
    [ExtensionReceivedOn] DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

