CREATE TABLE [dbo].[ViewMaster_Backup27Sep2022] (
    [ViewBackupID]        INT              IDENTITY (1, 1) NOT NULL,
    [ViewName]            VARCHAR (100)    NOT NULL,
    [ViewPath]            VARCHAR (500)    NOT NULL,
    [ViewContent]         NVARCHAR (MAX)   NOT NULL,
    [ViewScope]           VARCHAR (50)     NOT NULL,
    [ClientAccountTypeID] INT              NULL,
    [TemplateTypeID]      INT              NULL,
    [CompanyID]           TINYINT          CONSTRAINT [DF_ViewMaster_CompanyMaster_Backup] DEFAULT ((1)) NOT NULL,
    [LinkID]              UNIQUEIDENTIFIER NULL,
    CONSTRAINT [PK_ViewMaster_Backup] PRIMARY KEY CLUSTERED ([ViewBackupID] ASC) WITH (FILLFACTOR = 90, PAD_INDEX = ON)
);


GO

