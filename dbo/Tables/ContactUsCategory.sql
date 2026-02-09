CREATE TABLE [dbo].[ContactUsCategory] (
    [ContactUsCategoryID] INT              IDENTITY (1, 1) NOT NULL,
    [CategoryText]        VARCHAR (250)    NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [CompanyID]           INT              NULL,
    CONSTRAINT [PK_ContactUsCategory] PRIMARY KEY CLUSTERED ([ContactUsCategoryID] ASC) WITH (FILLFACTOR = 90)
);


GO

