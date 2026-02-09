CREATE TABLE [dbo].[OfferAcceptedChecklistDateTxn] (
    [OfferAcceptedChecklistDateTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [OfferAcceptedID]                 INT              NOT NULL,
    [OnboardingCheckListMasterID]     INT              NOT NULL,
    [StartDate]                       DATETIME         NULL,
    [EndDate]                         DATETIME         NULL,
    [CreatedBy]                       INT              NOT NULL,
    [CreatedDate]                     DATETIME         NOT NULL,
    [ModifiedBy]                      INT              NULL,
    [ModifiedDate]                    DATETIME         NULL,
    [CompanyID]                       TINYINT          NULL,
    [LinkID]                          UNIQUEIDENTIFIER NULL,
    [CheckListMasterId]               INT              NULL,
    CONSTRAINT [PK_OfferAcceptedChecklistDateTxn] PRIMARY KEY CLUSTERED ([OfferAcceptedChecklistDateTxnID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OfferAcceptedChecklistDateTxn_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OfferAcceptedChecklistDateTxn_OnboardingCheckListMaster] FOREIGN KEY ([OnboardingCheckListMasterID]) REFERENCES [dbo].[OnboardingCheckListMaster] ([OnboardingCheckListMasterID])
);


GO

