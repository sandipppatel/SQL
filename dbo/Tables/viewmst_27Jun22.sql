CREATE TABLE [dbo].[viewmst_27Jun22] (
    [ViewID]              INT              NOT NULL,
    [ViewName]            VARCHAR (100)    NOT NULL,
    [ViewPath]            VARCHAR (500)    NOT NULL,
    [ViewContent]         NTEXT            NOT NULL,
    [ViewScope]           VARCHAR (50)     NOT NULL,
    [ClientAccountTypeID] INT              NULL,
    [TemplateTypeID]      INT              NULL,
    [CompanyID]           TINYINT          NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL
);


GO

