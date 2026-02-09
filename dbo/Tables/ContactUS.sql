CREATE TABLE [dbo].[ContactUS] (
    [ContactUsID]         INT              IDENTITY (1, 1) NOT NULL,
    [Name]                VARCHAR (100)    NOT NULL,
    [Phone]               VARCHAR (15)     NULL,
    [Email]               VARCHAR (255)    NOT NULL,
    [CountryID]           INT              NULL,
    [Message]             VARCHAR (2000)   NULL,
    [CreatedDate]         DATETIME         CONSTRAINT [DF_ContactUS_CreatedDate] DEFAULT (getdate()) NOT NULL,
    [ContactUsCategoryID] INT              NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    [CompanyID]           INT              NULL,
    CONSTRAINT [PK_ContactUS] PRIMARY KEY CLUSTERED ([ContactUsID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

