CREATE TABLE [dbo].[CaseManagementCompany] (
    [CompanyID]    INT            IDENTITY (1, 1) NOT NULL,
    [Name]         NVARCHAR (100) NOT NULL,
    [Code]         VARCHAR (20)   NOT NULL,
    [DatabaseName] NVARCHAR (50)  NULL,
    [TableName]    NVARCHAR (50)  NULL,
    [ValueField]   NVARCHAR (50)  NULL,
    [TextField]    NVARCHAR (100) NULL
);


GO

