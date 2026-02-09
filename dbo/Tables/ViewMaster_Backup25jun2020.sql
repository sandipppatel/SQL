CREATE TABLE [dbo].[ViewMaster_Backup25jun2020] (
    [ViewID]              INT              IDENTITY (1, 1) NOT NULL,
    [ViewName]            VARCHAR (100)    NOT NULL,
    [ViewPath]            VARCHAR (500)    NOT NULL,
    [ViewContent]         NVARCHAR (MAX)   NOT NULL,
    [ViewScope]           VARCHAR (50)     NOT NULL,
    [ClientAccountTypeID] INT              NULL,
    [TemplateTypeID]      INT              NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

