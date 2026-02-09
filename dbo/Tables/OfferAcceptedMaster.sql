CREATE TABLE [dbo].[OfferAcceptedMaster] (
    [OfferAcceptedID]               INT              IDENTITY (1, 1) NOT FOR REPLICATION NOT NULL,
    [OfferAcceptedStartDate]        DATETIME         NOT NULL,
    [OfferAcceptedEndDate]          DATETIME         NULL,
    [BillRateFromClient]            NUMERIC (9, 2)   NOT NULL,
    [PayRateToCandidate]            NUMERIC (9, 2)   NOT NULL,
    [PayRateTypeID]                 INT              NOT NULL,
    [HiringStatusID]                INT              NOT NULL,
    [ContractTypeID]                INT              NOT NULL,
    [Comment]                       VARCHAR (MAX)    NULL,
    [CreatedBy]                     INT              NULL,
    [CreatedDate]                   DATETIME         CONSTRAINT [DF_OfferAcceptedMaster_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                    INT              NULL,
    [ModifiedDate]                  DATETIME         NULL,
    [CompanyID]                     TINYINT          CONSTRAINT [DF_OfferAcceptedMaster_CompanyMaster] DEFAULT ((1)) NOT NULL,
    [OverTimeBillRate]              NUMERIC (9, 2)   NULL,
    [ActualBillRate]                NUMERIC (9, 2)   NULL,
    [ReasonForNotHiredID]           INT              NULL,
    [IsWorkingOffsiteOrOnSite]      BIT              NULL,
    [IsCCTTraining]                 BIT              NULL,
    [IsCCTTrainingReminderMailSent] BIT              NULL,
    [ShiftTimingFrom]               VARCHAR (8)      NULL,
    [ShiftTimingTo]                 VARCHAR (8)      NULL,
    [Commission]                    DECIMAL (6, 2)   NULL,
    [LinkID]                        UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OfferAcceptedMaster] PRIMARY KEY CLUSTERED ([OfferAcceptedID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON),
    CONSTRAINT [FK_OfferAcceptedMaster_ContractTypeMaster] FOREIGN KEY ([ContractTypeID]) REFERENCES [dbo].[ContractTypeMaster] ([ContractTypeID]),
    CONSTRAINT [FK_OfferAcceptedMaster_HiringStatusMaster] FOREIGN KEY ([HiringStatusID]) REFERENCES [dbo].[HiringStatusMaster] ([HiringStatusID]),
    CONSTRAINT [FK_OfferAcceptedMaster_PayRateTypeMaster] FOREIGN KEY ([PayRateTypeID]) REFERENCES [dbo].[PayRateTypeMaster] ([PayRateTypeID]),
    CONSTRAINT [FK_OfferAcceptedMaster_ReasonForNotHiredMaster] FOREIGN KEY ([ReasonForNotHiredID]) REFERENCES [dbo].[ReasonForNotHiredMaster] ([ReasonForNotHiredID])
);


GO

CREATE NONCLUSTERED INDEX [Ix_HiringStatusID]
    ON [dbo].[OfferAcceptedMaster]([HiringStatusID] ASC)
    INCLUDE([OfferAcceptedID], [CreatedDate], [ModifiedDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferAcceptedMaster_HiringStatusID_OfferAcceptedID_OfferAcceptedStartDate_CreatedDate]
    ON [dbo].[OfferAcceptedMaster]([HiringStatusID] DESC)
    INCLUDE([OfferAcceptedID], [OfferAcceptedStartDate], [CreatedDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferAcceptedMaster_HiringStatusID_CreatedDate]
    ON [dbo].[OfferAcceptedMaster]([HiringStatusID] ASC, [CreatedDate] ASC)
    INCLUDE([OfferAcceptedID]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

CREATE NONCLUSTERED INDEX [Ix_OfferAcceptedMaster_OfferAcceptedID_HiringStatusID_OfferAcceptedStartDate_CreatedDate]
    ON [dbo].[OfferAcceptedMaster]([OfferAcceptedID] DESC)
    INCLUDE([HiringStatusID], [OfferAcceptedStartDate], [CreatedDate]) WITH (FILLFACTOR = 90, PAD_INDEX = ON);


GO

