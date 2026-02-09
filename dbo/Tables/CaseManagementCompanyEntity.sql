CREATE TABLE [dbo].[CaseManagementCompanyEntity] (
    [CompanyEntityID] INT      IDENTITY (1, 1) NOT NULL,
    [CompanyID]       INT      NOT NULL,
    [EntityID]        INT      NOT NULL,
    [CreatedBy]       INT      NOT NULL,
    [CreatedOn]       DATETIME NOT NULL,
    [UpdatedBy]       INT      NULL,
    [UpdatedOn]       DATETIME NULL,
    [IsActive]        BIT      CONSTRAINT [DF__CaseManag__IsAct__320706F1] DEFAULT ((1)) NOT NULL
);


GO

