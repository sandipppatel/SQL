CREATE TABLE [dbo].[OnboardingRequestMaster] (
    [OnboardingRequestMasterID] INT              IDENTITY (1, 1) NOT NULL,
    [Name]                      VARCHAR (100)    NOT NULL,
    [Value]                     VARCHAR (100)    NOT NULL,
    [Text]                      VARCHAR (100)    NOT NULL,
    [SPName]                    VARCHAR (100)    NOT NULL,
    [CreatedBy]                 INT              NOT NULL,
    [CreatedOn]                 DATETIME         DEFAULT (getdate()) NOT NULL,
    [ModifiedBy]                INT              NULL,
    [ModifiedOn]                DATETIME         NULL,
    [IsActive]                  BIT              DEFAULT ((1)) NULL,
    [CompanyID]                 TINYINT          NOT NULL,
    [LinkID]                    UNIQUEIDENTIFIER NULL,
    PRIMARY KEY CLUSTERED ([OnboardingRequestMasterID] ASC) WITH (FILLFACTOR = 90)
);


GO

