CREATE TABLE [dbo].[OnboardingCheckListFieldOptions] (
    [OnboardingCheckListAddFieldOptionID] INT              IDENTITY (1, 1) NOT NULL,
    [FieldOptionText]                     VARCHAR (100)    NOT NULL,
    [IsActive]                            BIT              NOT NULL,
    [CompanyID]                           TINYINT          NOT NULL,
    [LinkID]                              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_OnboardingCheckListFieldOptions] PRIMARY KEY CLUSTERED ([OnboardingCheckListAddFieldOptionID] ASC) WITH (FILLFACTOR = 90)
);


GO

