CREATE TABLE [dbo].[OnboardingChecklistRequestDetail] (
    [OnboardingChecklistRequestDetailID] INT              IDENTITY (1, 1) NOT NULL,
    [OnboardingCheckListMasterID]        INT              NOT NULL,
    [KeyID]                              INT              NOT NULL,
    [Value]                              NVARCHAR (MAX)   NULL,
    [CreatedBy]                          INT              NOT NULL,
    [CreatedOn]                          DATETIME         NOT NULL,
    [UpdatedBy]                          INT              NULL,
    [UpdatedOn]                          DATETIME         NULL,
    [OfferAcceptedID]                    INT              NOT NULL,
    [CompanyID]                          TINYINT          NOT NULL,
    [LinkID]                             UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardingChecklistRequestDetail] PRIMARY KEY CLUSTERED ([OnboardingChecklistRequestDetailID] ASC) WITH (FILLFACTOR = 90),
    CONSTRAINT [FK_OnboardingChecklistRequestDetail_OfferAcceptedMaster] FOREIGN KEY ([OfferAcceptedID]) REFERENCES [dbo].[OfferAcceptedMaster] ([OfferAcceptedID]),
    CONSTRAINT [FK_OnboardingChecklistRequestDetail_OnboardingCheckListMaster] FOREIGN KEY ([OnboardingCheckListMasterID]) REFERENCES [dbo].[OnboardingCheckListMaster] ([OnboardingCheckListMasterID])
);


GO

