CREATE TABLE [dbo].[OnboardingCommonChecklistMappingTxn] (
    [OnboardingCommonChecklistMappingTxnID] INT              IDENTITY (1, 1) NOT NULL,
    [ClientID]                              INT              NOT NULL,
    [OnboardingCheckListMasterID]           INT              NOT NULL,
    [CreatedOrModifiedDate]                 DATETIME         NOT NULL,
    [CreatedOrModifiedBy]                   INT              NOT NULL,
    [CompanyID]                             TINYINT          NOT NULL,
    [LinkID]                                UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardingCommonChecklistMappingTxn] PRIMARY KEY CLUSTERED ([OnboardingCommonChecklistMappingTxnID] ASC) WITH (FILLFACTOR = 90)
);


GO

