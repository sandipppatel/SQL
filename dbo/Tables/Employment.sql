CREATE TABLE [dbo].[Employment] (
    [EmploymentID]        INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [EmploymentOATXNID]   INT              NOT NULL,
    [EmploymentStartDate] DATETIME         NOT NULL,
    [IsEligibleForOT]     BIT              CONSTRAINT [DF_Employment_IsEligibleForOT] DEFAULT ((0)) NOT NULL,
    [IsBenefitsOffered]   BIT              CONSTRAINT [DF_Employment_IsBenefitsOffered] DEFAULT ((0)) NOT NULL,
    [GenderID]            INT              NULL,
    [HumanRaceID]         INT              NULL,
    [PayRate]             NUMERIC (18, 2)  NOT NULL,
    [BillRate]            NUMERIC (18, 2)  NOT NULL,
    [CtoCPayRate]         NUMERIC (18, 2)  NULL,
    [PayRateTypeID]       INT              NOT NULL,
    [CreatedBy]           INT              NULL,
    [CreatedDate]         DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]          INT              NULL,
    [ModifiedDate]        DATETIME         NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_Employment_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [ShiftPreference]     INT              NULL,
    [EmploymentType]      INT              NULL,
    [IsExtensionReceived] BIT              NULL,
    [ExtensionReceivedOn] DATETIME         NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [ShiftTimingFrom]     VARCHAR (8)      NULL,
    [ShiftTimingTo]       VARCHAR (8)      NULL,
    CONSTRAINT [PK_Employment] PRIMARY KEY CLUSTERED ([EmploymentID] DESC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_Employment_Employment] FOREIGN KEY ([EmploymentID]) REFERENCES [dbo].[Employment] ([EmploymentID]),
    CONSTRAINT [FK_Employment_EmploymentOfferAcceptedTXN] FOREIGN KEY ([EmploymentOATXNID]) REFERENCES [dbo].[EmploymentOfferAcceptedTXN] ([EmploymentOATXNID]),
    CONSTRAINT [FK_Employment_GenderMaster] FOREIGN KEY ([GenderID]) REFERENCES [dbo].[GenderMaster] ([GenderID]),
    CONSTRAINT [FK_Employment_HumanRaceMaster] FOREIGN KEY ([HumanRaceID]) REFERENCES [dbo].[HumanRaceMaster] ([HumanRaceID]),
    CONSTRAINT [FK_Employment_PayRateTypeMaster] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_Employment_EmploymentOATXNID_EmploymentStartDate]
    ON [dbo].[Employment]([EmploymentOATXNID] DESC)
    INCLUDE([EmploymentStartDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

