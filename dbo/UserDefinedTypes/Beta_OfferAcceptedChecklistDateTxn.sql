CREATE TYPE [dbo].[Beta_OfferAcceptedChecklistDateTxn] AS TABLE (
    [OnboardingCheckListMasterID] INT      NULL,
    [OfferAcceptedID]             INT      NOT NULL,
    [StartDate]                   DATETIME NULL,
    [EndDate]                     DATETIME NULL,
    [CreatedBy]                   INT      NULL);


GO

