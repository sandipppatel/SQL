CREATE TABLE [dbo].[OnboardingCheckListMaster] (
    [OnboardingCheckListMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [OnboardingCheckListName]     VARCHAR (100)    NOT NULL,
    [IsActive]                    BIT              DEFAULT ((1)) NOT NULL,
    [CreatedDate]                 DATETIME         NOT NULL,
    [CreatedBy]                   INT              NOT NULL,
    [ModifiedDate]                DATETIME         NULL,
    [ModifiedBy]                  INT              NULL,
    [CompanyID]                   TINYINT          NOT NULL,
    [LinkID]                      UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([OnboardingCheckListMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

