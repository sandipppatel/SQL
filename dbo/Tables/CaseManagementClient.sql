CREATE TABLE [dbo].[CaseManagementClient] (
    [ClientID]       INT            IDENTITY (1, 1) NOT NULL,
    [Name]           NVARCHAR (100) NOT NULL,
    [Code]           VARCHAR (20)   NOT NULL,
    [DatabaseName]   NVARCHAR (50)  NULL,
    [TableName]      NVARCHAR (50)  NULL,
    [ValueField]     NVARCHAR (50)  NULL,
    [TextField]      NVARCHAR (100) NULL,
    [ParentClientID] INT            NULL,
    CONSTRAINT [PK_CaseManagementCompany] PRIMARY KEY CLUSTERED ([ClientID] ASC) WITH (FILLFACTOR = 90)
);


GO

