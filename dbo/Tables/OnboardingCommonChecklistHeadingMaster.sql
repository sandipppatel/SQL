CREATE TABLE [dbo].[OnboardingCommonChecklistHeadingMaster] (
    [OnboardingCommonChecklistHeadingNameMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [OnboardingCommonChecklistHeadingName]         VARCHAR (200)    NULL,
    [CompanyID]                                    TINYINT          NULL,
    [LinkID]                                       UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardingCommonChecklistHeadingMaster] PRIMARY KEY CLUSTERED ([OnboardingCommonChecklistHeadingNameMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

